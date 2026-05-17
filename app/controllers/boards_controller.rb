class BoardsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_board, only: %i[show edit update destroy]
  before_action :authorize_board!, only: %i[show edit update destroy]

  def index
    @boards = current_user.boards.order(:name)
  end

  def show
    @columns = @board.columns.includes(:cards)
  end

  def new
    @board = current_user.boards.build
  end

  def create
    @board = current_user.boards.build(board_params)
    if @board.save
      @board.columns.create!([
        { name: "Backlog", position: 1 },
        { name: "In Progress", position: 2, wip_limit: 3 },
        { name: "In Review", position: 3 },
        { name: "Done", position: 4 }
      ])
      redirect_to @board, notice: "Board created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @board.update(board_params)
      redirect_to @board, notice: "Board updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @board.destroy
    redirect_to boards_path, notice: "Board deleted."
  end

  private

  def set_board
    @board = Board.find_by!(slug: params[:id])
  end

  def authorize_board!
    redirect_to boards_path, alert: "Not authorized." unless @board.user == current_user
  end

  def board_params
    params.require(:board).permit(:name, :github_repo)
  end
end
