class WebhookProcessor
  GITHUB_EVENT_MAP = {
    "opened"              => "pr_opened",
    "reopened"            => "pr_opened",
    "closed"              => "pr_closed",   # refined below if merged
    "review_requested"    => "pr_review_requested"
  }.freeze

  def initialize(board, event_name, payload)
    @board = board
    @event_name = event_name
    @payload = payload
  end

  def call
    return unless @event_name == "pull_request"

    pr = @payload["pull_request"]
    action = @payload["action"]
    github_event = resolve_github_event(action, pr)
    return if github_event.nil?

    mapping = @board.column_mappings.find_by(github_event: github_event)
    return if mapping.nil?

    card = find_or_create_card(pr)
    move_card(card, mapping.column, github_event, pr)
  end

  private

  def resolve_github_event(action, pr)
    if action == "closed" && pr["merged"]
      "pr_merged"
    else
      GITHUB_EVENT_MAP[action]
    end
  end

  def find_or_create_card(pr)
    @board.cards.find_or_initialize_by(github_pr_number: pr["number"]).tap do |card|
      card.title ||= pr["title"]
      card.github_pr_url = pr["html_url"]
      card.github_pr_state = current_pr_state(pr)
      card.column ||= @board.columns.first
      card.position ||= (card.column.cards.maximum(:position) || 0.0) + 1000.0
      card.save!
    end
  end

  def move_card(card, target_column, github_event, pr)
    CardMover.new(card).call(
      target_column: target_column,
      actor: pr.dig("user", "login") || "github",
      event_payload: { github_event: github_event, pr: pr.slice("number", "title", "html_url") }
    )

    card.card_events.create!(
      event_type: github_event,
      actor: pr.dig("user", "login") || "github",
      payload: { pr: pr.slice("number", "title", "html_url", "state", "merged") }
    )
  end

  def current_pr_state(pr)
    if pr["merged"]
      "merged"
    elsif pr["state"] == "closed"
      "closed"
    else
      "open"
    end
  end
end
