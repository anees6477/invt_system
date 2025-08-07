class ReportsController < ApplicationController
  load_and_authorize_resource class: Product

  def low_stock
    @pagy, @products = pagy(Product.where('stock < ?', 10))
  end

  def export_csv
    @products = Product.all
    send_data generate_csv, filename: "products-#{Date.today}.csv", type: 'text/csv'
  end

  private

  def generate_csv
    CSV.generate do |csv|
      csv << ['Name', 'SKU', 'Description', 'Category', 'Price', 'Stock']
      @products.each do |product|
        csv << [product.name, product.sku, product.description, product.category.name, product.price, product.stock]
      end
    end
  end
end