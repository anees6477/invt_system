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
  if current_user.carts.empty?
    redirect_to carts_path, alert: 'Your cart is empty.'
  elsif current_user.carts.any? { |cart| cart.product.stock < cart.quantity }
    redirect_to carts_path, alert: 'Insufficient stock for some items.'
  else
    # Convert your cart into Stripe line items
    line_items = current_user.carts.map do |cart|
      {
        price_data: {
          currency: 'usd',
          unit_amount: (cart.product.price * 100).to_i, # price in cents
          product_data: {
            name: cart.product.name
          }
        },
        quantity: cart.quantity
      }
    end

    # Create Stripe Checkout session
    session = Stripe::Checkout::Session.create(
      payment_method_types: ['card'],
      line_items: line_items,
      mode: 'payment',
      success_url: "#{root_url}?success=true",
      cancel_url: "#{root_url}?canceled=true"
    )

    # Redirect to Stripe's hosted checkout
    redirect_to session.url, allow_other_host: true
  end
end


  private

  def cart_params
    params.require(:cart).permit(:product_id, :quantity)
  end
end