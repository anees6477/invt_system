class CartsController < ApplicationController
  load_and_authorize_resource

  def index
    @pagy, @carts = pagy(current_user.carts)
  end

  def create
    @cart = current_user.carts.new(cart_params)
    product = Product.find(cart_params[:product_id])
    if product.stock >= cart_params[:quantity].to_i
      if @cart.save
        product.update(stock: product.stock - cart_params[:quantity].to_i)
        InventoryLog.create(product: product, operation: 'stock_out', quantity: cart_params[:quantity].to_i)
        redirect_to carts_path, notice: 'Product added to cart.'
      else
        redirect_to products_path, alert: 'Failed to add product to cart.'
      end
    else
      redirect_to products_path, alert: "Not enough stock for #{product.name}."
    end
  end

  def destroy
    product = @cart.product
    product.update(stock: product.stock + @cart.quantity)
    InventoryLog.create(product: product, operation: 'stock_in', quantity: @cart.quantity)
    @cart.destroy
    redirect_to carts_path, notice: 'Product removed from cart.'
  end

  def place_order
    current_user.carts.each do |cart|
      product = cart.product
      if product.stock >= cart.quantity
        product.update(stock: product.stock - cart.quantity)
        InventoryLog.create(product: product, operation: 'stock_out', quantity: cart.quantity)
        cart.destroy
      else
        flash[:alert] = "Not enough stock for #{product.name}."
      end
    end
    redirect_to carts_path, notice: 'Order placed successfully.'
  end

  private

  def cart_params
    params.require(:cart).permit(:product_id, :quantity)
  end
end