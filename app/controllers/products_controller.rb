class ProductsController < ApplicationController
  load_and_authorize_resource
  before_action :set_product, only: [:show, :edit, :update, :destroy]

  def index
    if current_user&.role == 'admin'
      @pagy, @products = pagy(Product.all.limit(5)) # Show at least 5 products
    else
      @pagy, @products = pagy(Product.all)
    end
  end

  def show
    def show
    @product = Product.find(params[:id])
    Rails.logger.info "Product loaded: #{@product.inspect}"
  rescue ActiveRecord::RecordNotFound => e
    Rails.logger.error "Product not found: #{e.message}"
    redirect_to products_path, alert: 'Product not found.'
  end
  end

  def new
    @product = Product.new
  end

  def create
    @product = Product.new(product_params)
    if @product.save
      InventoryLog.create(product: @product, operation: 'stock_in', quantity: @product.stock)
      redirect_to @product, notice: 'Product created successfully.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    old_stock = @product.stock
    if @product.update(product_params)
      if @product.stock > old_stock
        InventoryLog.create(product: @product, operation: 'stock_in', quantity: @product.stock - old_stock)
      elsif @product.stock < old_stock
        InventoryLog.create(product: @product, operation: 'stock_out', quantity: old_stock - @product.stock)
      end
      redirect_to @product, notice: 'Product updated successfully.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @product.destroy
    redirect_to products_path, notice: 'Product deleted successfully.'
  end

  private

  def set_product
    @product = Product.find(params[:id])
  end

  def product_params
    params.require(:product).permit(:name, :sku, :description, :category_id, :price, :stock)
  end
end