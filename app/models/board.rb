class Board < ApplicationRecord
  belongs_to :user
  has_many :columns, -> { order(:position) }, dependent: :destroy
  has_many :cards, through: :columns
  has_many :column_mappings, dependent: :destroy
  has_many :processed_webhooks, dependent: :destroy

  validates :name, presence: true
  validates :slug, presence: true, uniqueness: true, format: { with: /\A[a-z0-9\-]+\z/ }
  validates :webhook_secret, presence: true

  before_validation :generate_slug, if: -> { slug.blank? && name.present? }
  before_validation :generate_webhook_secret, if: -> { webhook_secret.blank? }

  def to_param
    slug
  end

  private

  def generate_slug
    self.slug = name.downcase.gsub(/[^a-z0-9]+/, "-").gsub(/\A-|-\z/, "")
  end

  def generate_webhook_secret
    self.webhook_secret = SecureRandom.hex(20)
  end
end
