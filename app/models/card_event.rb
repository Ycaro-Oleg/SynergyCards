class CardEvent < ApplicationRecord
  belongs_to :card
  belongs_to :from_column, class_name: "Column", optional: true
  belongs_to :to_column, class_name: "Column", optional: true

  EVENT_TYPES = %w[created moved pr_opened pr_merged pr_closed pr_review_requested commented].freeze
  validates :event_type, inclusion: { in: EVENT_TYPES }
  validates :actor, presence: true

  # append-only — never update or destroy
  after_initialize { readonly! if persisted? }
end
