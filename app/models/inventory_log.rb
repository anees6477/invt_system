class InventoryLog < ApplicationRecord
  belongs_to :product
  validates :operation, inclusion: { in: %w[stock_in stock_out] }
  validates :quantity, numericality: { greater_than: 0 }
end