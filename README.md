# SynergyCards

A real-time Kanban board where cards automatically move when GitHub Pull Requests are opened, merged, or closed — powered by webhooks.

Built to showcase production-level Rails architecture: service objects, append-only event logs, fractional indexing, optimistic locking, HMAC signature verification, and real-time broadcasting via ActionCable.

---

## Architecture

```
GitHub Webhook ──► WebhooksController (HMAC verified)
                         │
                         ▼
                   WebhookJob (Solid Queue)     ← decoupled ingestion
                         │
                    ┌────┴────────┐
                    ▼             ▼
             WebhookProcessor   ProcessedWebhook  ← idempotency guard
                    │
                    ▼
              CardMover (service)                 ← fractional index + optimistic lock
                    │
                    ▼
             ActionCable broadcast               ← Turbo Stream to all board viewers
```

---

## Key Technical Highlights

**Fractional Indexing for card ordering**
Cards use a `float` position field. Dragging between two cards sets `position = (above + below) / 2` — no column-wide re-numbering on every move.

**Optimistic Locking**
Cards carry a `lock_version`. Concurrent moves by two users raise `StaleObjectError`, handled gracefully with a conflict notice and state re-broadcast.

**Append-only Event Timeline**
`CardEvent` records are immutable after creation — enforced at the model level. Every card move, PR event, and creation is permanently logged for full audit history.

**Idempotent Webhook Processing**
Each GitHub delivery carries a unique `X-GitHub-Delivery` UUID. `ProcessedWebhook` stores seen IDs to safely deduplicate retries and race conditions.

**HMAC-SHA256 Signature Verification**
All webhook payloads are verified against a per-board secret using `ActiveSupport::SecurityUtils.secure_compare` to prevent timing attacks.

**WIP Limits**
Columns enforce work-in-progress limits at the service layer. Dragging a card into a full column reverts the move and shows an inline error — no page reload.

---

## Tech Stack

| Layer | Choice |
|---|---|
| Framework | Rails 8.1 |
| Frontend | Hotwire (Turbo + Stimulus) |
| Real-time | ActionCable + Turbo Streams |
| Background Jobs | Solid Queue (Rails 8 native) |
| Drag & Drop | SortableJS + Stimulus |
| CSS | Tailwind CSS v4 |
| Database | PostgreSQL (JSONB for event payloads) |
| Auth | Devise |
| Markdown | Redcarpet |
| Testing | RSpec + FactoryBot + WebMock |

---

## Setup

```bash
git clone https://github.com/Ycaro-Oleg/SynergyCards.git
cd SynergyCards

bundle install
rails db:create db:migrate db:seed

bin/dev
```

Seed credentials: `dev@synergycards.local` / `password123`

---

## Simulating a Webhook Locally

No ngrok required. Use the included script to fire a fake GitHub PR event:

```bash
# Open a PR — card moves to "In Review"
WEBHOOK_SECRET=your_secret ./script/simulate_webhook.sh opened 42 "Add login page"

# Merge a PR — card moves to "Done"
WEBHOOK_SECRET=your_secret ./script/simulate_webhook.sh merged 42 "Add login page"

# Close without merging — card moves back to "Backlog"
WEBHOOK_SECRET=your_secret ./script/simulate_webhook.sh closed 42 "Add login page"
```

Find your board's webhook secret at `/boards/:slug/edit`.

---

## Models

```
User
 └── Board (slug-based URLs, webhook_secret)
      ├── Column (position, wip_limit)
      │    └── Card (position: float, lock_version, github_pr_number)
      │         └── CardEvent (append-only: created/moved/pr_opened/pr_merged/...)
      └── ColumnMapping (github_event → target Column)
```

---

## GitHub Webhook Setup

1. Go to your repo → **Settings → Webhooks → Add webhook**
2. Payload URL: `https://your-domain.com/webhooks/your-board-slug`
3. Content type: `application/json`
4. Secret: copy from board settings page
5. Events: select **Pull requests**

Cards will auto-move based on the column mappings configured per board.
