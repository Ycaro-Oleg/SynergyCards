class CardsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_board
  before_action :set_card, only: %i[show edit update destroy]

  def show
    @events = @card.card_events.includes(:from_column, :to_column)
    render partial: "cards/detail", locals: { card: @card, events: @events } if turbo_frame_request?
  end

  def new
    @column = @board.columns.find(params[:column_id])
    @card = @column.cards.build
  end

  def create
    @column = @board.columns.find(card_params[:column_id])
    @card = @column.cards.build(card_params.except(:column_id))
    @card.position = (@column.cards.maximum(:position) || 0.0) + 1000.0

    if @card.save
      @card.card_events.create!(event_type: "created", actor: current_user.email, payload: {})
      redirect_to @board
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @card.update(card_params.except(:column_id))
      redirect_to @board
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @card.destroy
    redirect_to @board
  end

  private

  def set_board
    @board = Board.find_by!(slug: params[:board_id])
    redirect_to boards_path, alert: "Not authorized." unless @board.user == current_user
  end

  def set_card
    @card = @board.cards.find(params[:id])
  end

  def card_params
    params.require(:card).permit(:title, :body, :column_id)
  end
end
