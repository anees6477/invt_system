class DashboardController < ApplicationController
  before_action :authenticate_user!
  
  def index
    if current_user.admin?
      # Admin dashboard with statistics
      @total_products = Product.count
      @total_categories = Category.count
      @total_users = User.count
      @low_stock_products = Product.where('stock <= 10').count
      @out_of_stock_products = Product.where(stock: 0).count
      @total_inventory_value = Product.sum(:price)
      
      # Recent activity
      @recent_products = Product.order(created_at: :desc).limit(5)
      @recent_inventory_logs = InventoryLog.includes(:product).order(created_at: :desc).limit(10)
      
      # Category statistics
      @category_stats = Category.joins(:products)
                               .group('categories.id, categories.name')
                               .select('categories.name, COUNT(products.id) as product_count, SUM(products.price) as total_value')
                               .order('product_count DESC')
                               .limit(5)
      
      render 'admin_dashboard'
    else
      # Regular user dashboard - redirect to products
      redirect_to products_path
    end
  end
end 