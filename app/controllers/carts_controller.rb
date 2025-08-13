class CartsController < ApplicationController
       before_action :authenticate_user!, only: [:index, :create, :destroy, :update, :place_order, :create_checkout_session]

       def index
         @cart = Cart.find_or_create_by(user: current_user)
         @cart_items = @cart.cart_items.includes(:product)
         Rails.logger.info "Cart items loaded: #{@cart_items.inspect}"
       end

       def create
        Rails.logger.info "CartsController#create started with params: #{params.inspect}"

        unless current_user
          Rails.logger.error "No current_user found"
          return redirect_to new_user_session_path, alert: 'Please sign in to add items to your cart.'
        end

        @cart = Cart.find_or_create_by(user: current_user)
        Rails.logger.info "Cart found/created: #{@cart.inspect}"

        product_id = cart_params[:product_id]
        quantity   = cart_params[:quantity].to_i

        Rails.logger.info "Received product_id: #{product_id}, quantity: #{quantity}"
        

        if product_id.blank?
          Rails.logger.error "product_id is blank or nil"
          return redirect_to products_path, alert: 'No product selected.'
        end

        begin
          product = Product.find(product_id)
          Rails.logger.info "Attempting to add product_id: #{product.id}, quantity: #{quantity}"

          if quantity <= 0
            Rails.logger.error "Invalid quantity: #{quantity}"
            return redirect_to products_path, alert: 'Quantity must be greater than 0.'
          end

          if quantity > product.stock
            Rails.logger.error "Requested quantity #{quantity} exceeds stock #{product.stock}"
            return redirect_to products_path, alert: "Cannot add #{quantity} items. Only #{product.stock} in stock."
          end

          @cart_item = @cart.cart_items.find_or_initialize_by(product: product)
          @cart_item.quantity = quantity
          if @cart_item.save
            Rails.logger.info "Cart item saved: #{@cart_item.inspect}"
            redirect_to carts_path, notice: 'Item added to cart.'
          else
            Rails.logger.error "Failed to save cart item: #{@cart_item.errors.full_messages}"
            redirect_to products_path, alert: "Failed to add item to cart: #{@cart_item.errors.full_messages.join(', ')}"
          end
        rescue ActiveRecord::RecordNotFound => e
          Rails.logger.error "Product not found: #{e.message}"
          redirect_to products_path, alert: "Product not found: #{e.message}"
        rescue StandardError => e
          Rails.logger.error "Unexpected error: #{e.message}"
          redirect_to products_path, alert: "An unexpected error occurred: #{e.message}"
        end
      end

       def update
         @cart = Cart.find_or_create_by(user: current_user)
         @cart_item = @cart.cart_items.find_by(id: params[:id])
         if @cart_item.update(quantity: params[:quantity])
           redirect_to carts_path, notice: 'Cart updated.'
         else
           redirect_to carts_path, alert: "Failed to update cart: #{@cart_item.errors.full_messages.join(', ')}"
         end
       end

       def destroy
         @cart = Cart.find_or_create_by(user: current_user)
         @cart_item = @cart.cart_items.find_by(id: params[:id])
         if @cart_item.destroy
           redirect_to carts_path, notice: 'Item removed from cart.'
         else
           redirect_to carts_path, alert: 'Failed to remove item from cart.'
         end
       end

       def place_order
         @cart = Cart.find_or_create_by(user: current_user)
         redirect_to carts_path, alert: 'Cart is empty.' if @cart.cart_items.empty?
       end

       def create_checkout_session
         @cart = Cart.find_or_create_by(user: current_user)
         Rails.logger.info "Creating checkout session for cart: #{@cart.id}, items: #{@cart.cart_items.count}"
         return redirect_to carts_path, alert: 'Cart is empty.' if @cart.cart_items.empty?

         service = StripeCheckoutService.new(
           @cart,
           payment_success_url,
           payment_cancel_url
         )
         Rails.logger.info "Calling StripeCheckoutService.create_session"
         session = service.create_session
         Rails.logger.info "Stripe session created: #{session.id}, redirecting to: #{session.url}"
         redirect_to session.url, allow_other_host: true
       rescue Stripe::StripeError => e
         Rails.logger.error "Stripe error: #{e.message}"
         flash[:alert] = e.message
         redirect_to carts_path
       rescue StandardError => e
         Rails.logger.error "Unexpected error: #{e.message}"
         flash[:alert] = "An unexpected error occurred: #{e.message}"
         redirect_to carts_path
       end

       def payment_success
         @cart = Cart.find_or_create_by(user: current_user)
         @cart.cart_items.destroy_all
         flash[:notice] = 'Payment successful!'
         redirect_to root_path
       end

       def payment_cancel
         flash[:alert] = 'Payment cancelled.'
         redirect_to carts_path
       end

       private

       def cart_params
        params.require(:cart).permit(:product_id, :quantity)
      end
     end