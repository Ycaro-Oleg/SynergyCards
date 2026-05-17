class BoardChannel < ApplicationCable::Channel
  def subscribed
    board = Board.find_by!(slug: params[:board_slug])
    stream_for board
  end

  def unsubscribed
  end

  def self.broadcast_card_moved(board, card, from_column, to_column)
    broadcast_to board, {
      type: "card_moved",
      card_id: card.id,
      from_column_id: from_column.id,
      to_column_id: to_column.id
    }
  end
end
