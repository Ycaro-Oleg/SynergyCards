class Card < ApplicationRecord
  belongs_to :column
  has_many :card_events, -> { order(:created_at) }, dependent: :destroy

  validates :title, presence: true
  validates :position, presence: true, numericality: true

  PR_STATES = %w[open merged closed].freeze
  validates :github_pr_state, inclusion: { in: PR_STATES }, allow_nil: true

  delegate :board, to: :column

  def linked_to_pr?
    github_pr_number.present?
  end
end
