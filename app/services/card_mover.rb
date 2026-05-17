class CardMover
  class WipLimitExceeded < StandardError; end
  class StaleCard < StandardError; end

  def initialize(card)
    @card = card
  end

  # Moves card to target_column, inserting at a specific position using fractional indexing.
  # above_card / below_card are optional neighboring cards (nil = move to top or bottom).
  def call(target_column:, above_card: nil, below_card: nil, actor: "system", event_payload: {})
    raise WipLimitExceeded, target_column.name if target_column.at_wip_limit? && @card.column_id != target_column.id

    from_column = @card.column
    new_position = compute_position(target_column, above_card, below_card)

    ActiveRecord::Base.transaction do
      @card.update!(column: target_column, position: new_position)

      CardEvent.create!(
        card: @card,
        event_type: "moved",
        actor: actor,
        from_column: from_column,
        to_column: target_column,
        payload: event_payload
      )
    end

    broadcast_move(from_column, target_column)
    @card
  rescue ActiveRecord::StaleObjectError
    raise StaleCard, "Card was modified by another user. Please refresh."
  end

  private

  def compute_position(column, above_card, below_card)
    if above_card.nil? && below_card.nil?
      # Append to bottom
      last = column.cards.maximum(:position) || 0.0
      last + 1000.0
    elsif above_card.nil?
      # Insert before the first card
      below_card.position / 2.0
    elsif below_card.nil?
      # Insert after the last card
      above_card.position + 1000.0
    else
      (above_card.position + below_card.position) / 2.0
    end
  end

  def broadcast_move(from_column, to_column)
    board = @card.board
    BoardChannel.broadcast_card_moved(board, @card, from_column, to_column)
  end
end
