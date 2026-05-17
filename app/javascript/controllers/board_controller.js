import { Controller } from "@hotwired/stimulus"
import consumer from "channels/consumer"

export default class extends Controller {
  static values = { slug: String }

  connect() {
    this.subscription = consumer.subscriptions.create(
      { channel: "BoardChannel", board_slug: this.slugValue },
      { received: this.received.bind(this) }
    )
  }

  disconnect() {
    this.subscription?.unsubscribe()
  }

  received(data) {
    if (data.type === "card_moved") {
      this.handleCardMoved(data)
    }
  }

  handleCardMoved({ card_id, from_column_id, to_column_id }) {
    const card = document.getElementById(`card-${card_id}`)
    if (!card) return

    const toList = document.getElementById(`cards-column-${to_column_id}`)
    if (!toList) return

    // Only move if not already in the right place (avoid echo from own drags)
    if (card.closest(`[id="cards-column-${to_column_id}"]`)) return

    toList.appendChild(card)

    // Update WIP limit badge counts
    this.refreshColumnCounts(from_column_id)
    this.refreshColumnCounts(to_column_id)
  }

  refreshColumnCounts(columnId) {
    const list = document.getElementById(`cards-column-${columnId}`)
    if (!list) return
    const column = document.getElementById(`column-${columnId}`)
    const badge = column?.querySelector("[data-count-badge]")
    if (badge) badge.textContent = list.children.length
  }
}
