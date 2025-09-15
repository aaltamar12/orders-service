class Order < ApplicationRecord
  belongs_to :workspace
  has_many :line_items, dependent: :destroy

  validates :payment_status, inclusion: { in: %w[pending authorized captured failed] }

  monetize :total_cents

  scope :authorized, -> { where(payment_status: "authorized") }
  scope :for_workspace, ->(ws) { where(workspace: ws) }
end
