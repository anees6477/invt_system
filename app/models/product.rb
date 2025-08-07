class Product < ApplicationRecord
  belongs_to :category
  has_many :inventory_logs, dependent: :destroy
  has_many :carts, dependent: :destroy
  validates :name, :sku, :price, :stock, presence: true
  validates :sku, uniqueness: true
  validates :stock, numericality: { greater_than_or_equal_to: 0 }
  validates :price, numericality: { greater_than: 0 }
end