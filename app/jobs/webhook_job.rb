class WebhookJob < ApplicationJob
  queue_as :default

  def perform(board_id, event_name, payload, delivery_id)
    # Idempotency guard — skip if already processed
    return if ProcessedWebhook.exists?(delivery_id: delivery_id)

    board = Board.find(board_id)
    WebhookProcessor.new(board, event_name, payload).call

    ProcessedWebhook.create!(delivery_id: delivery_id)
  rescue ActiveRecord::RecordNotUnique
    # Race condition: another worker processed the same delivery_id first — safe to ignore
  end
end
