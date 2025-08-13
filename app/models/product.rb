class Product < ApplicationRecord
  validates :name, :sku, :price, :stock, presence: true
  validates :price, numericality: { greater_than_or_equal_to: 0 }
  validates :stock, numericality: { greater_than_or_equal_to: 0 }
  has_many :cart_items, dependent: :destroy
  has_many :carts, through: :cart_items
  belongs_to :category, optional: true
  has_many :inventory_logs, dependent: :destroy
end