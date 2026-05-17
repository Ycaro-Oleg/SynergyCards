class ColumnMapping < ApplicationRecord
  belongs_to :board
  belongs_to :column

  GITHUB_EVENTS = %w[pr_opened pr_merged pr_closed pr_review_requested].freeze
  validates :github_event, inclusion: { in: GITHUB_EVENTS }, uniqueness: { scope: :board_id }
  validate :column_belongs_to_board

  private

  def column_belongs_to_board
    errors.add(:column, "must belong to this board") if column && column.board_id != board_id
  end
end
