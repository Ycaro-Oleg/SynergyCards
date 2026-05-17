module Cards
  class MovesController < ApplicationController
    before_action :authenticate_user!
    before_action :set_card

    def create
      target_column = Column.find(move_params[:column_id])
      above_card = move_params[:above_card_id].present? ? Card.find(move_params[:above_card_id]) : nil
      below_card = move_params[:below_card_id].present? ? Card.find(move_params[:below_card_id]) : nil

      CardMover.new(@card).call(
        target_column: target_column,
        above_card: above_card,
        below_card: below_card,
        actor: current_user.email
      )

      head :ok
    rescue CardMover::WipLimitExceeded => e
      render json: { error: e.message }, status: :unprocessable_entity
    rescue CardMover::StaleCard => e
      render json: { error: e.message }, status: :conflict
    end

    private

    def set_card
      @card = Card.find(params[:card_id])
      board = @card.board
      redirect_to boards_path, alert: "Not authorized." unless board.user == current_user
    end

    def move_params
      params.require(:move).permit(:column_id, :above_card_id, :below_card_id)
    end
  end
end
