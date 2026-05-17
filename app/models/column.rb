class Column < ApplicationRecord
  belongs_to :board
  has_many :cards, -> { order(:position) }, dependent: :destroy
  has_many :column_mappings, dependent: :destroy

  validates :name, presence: true
  validates :position, presence: true, numericality: { only_integer: true }
  validates :wip_limit, numericality: { greater_than: 0 }, allow_nil: true

  validate :wip_limit_not_exceeded, on: :card_added

  def at_wip_limit?
    wip_limit.present? && cards.count >= wip_limit
  end

  private

  def wip_limit_not_exceeded
    errors.add(:base, "WIP limit of #{wip_limit} reached for #{name}") if at_wip_limit?
  end
end
