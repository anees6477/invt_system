class PaymentsController < ApplicationController
  before_action :authenticate_user!

  def new
    @carts = current_user.carts
    if @carts.empty?
      redirect_to carts_path, alert: 'Your cart is empty.'
      return
    end
    if @carts.any? { |cart| cart.product.stock < cart.quantity }
      redirect_to carts_path, alert: 'Insufficient stock for some items.'
      return
    end

    @total = @carts.sum { |cart| cart.product.price * cart.quantity }

    # Create temporary order
    @order = Order.create(
      user: current_user,
      total: @total,
      status: :pending
    )
    @carts.each do |cart|
      OrderItem.create(
        order: @order,
        product: cart.product,
        quantity: cart.quantity,
        price: cart.product.price
      )
    end

    # Create Stripe Checkout Session
    session = Stripe::Checkout::Session.create(
      payment_method_types: ['card'],
      line_items: @carts.map do |cart|
        {
          price_data: {
            currency: 'usd',
            product_data: {
              name: cart.product.name
            },
            unit_amount: (cart.product.price * 100).to_i # Cents
          },
          quantity: cart.quantity
        }
      end,
      mode: 'payment',
      success_url: payment_carts_url(session_id: '{CHECKOUT_SESSION_ID}', order_id: @order.id),
      cancel_url: carts_url,
      metadata: { order_id: @order.id }
    )

    redirect_to session.url, allow_other_host: true
  end

  def create
    session_id = params[:session_id]
    order_id = params[:order_id]
    stripe_session = Stripe::Checkout::Session.retrieve(session_id)

    @order = Order.find(order_id)

    if stripe_session.payment_status == 'paid'
      @order.update(status: :succeed, payment_intent_id: stripe_session.payment_intent)
      @order.order_items.each do |item|
        product = item.product
        product.update(stock: product.stock - item.quantity)
        InventoryLog.create(product: product, operation: 'stock_out', quantity: item.quantity)
      end
      current_user.carts.destroy_all
      redirect_to carts_path, notice: 'Payment successful! Order placed.'
    else
      @order.update(status: :failed)
      redirect_to carts_path, alert: 'Payment failed or canceled. Please try again.'
    end
  rescue Stripe::StripeError => e
    redirect_to carts_path, alert: "Payment error: #{e.message}"
  end
end