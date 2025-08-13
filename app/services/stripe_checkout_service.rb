class StripeCheckoutService
       def initialize(cart, success_url, cancel_url)
         @cart = cart
         @success_url = success_url
         @cancel_url = cancel_url
       end

       def create_session
         Rails.logger.info "Creating Stripe session for cart: #{@cart.id}"
         Stripe::Checkout::Session.create({
           payment_method_types: ['card'],
           line_items: @cart.cart_items.map do |item|
             Rails.logger.info "Processing item: #{item.product.name}, price: #{item.product.price}, quantity: #{item.quantity}"
             {
               price_data: {
                 currency: 'usd',
                 product_data: {
                   name: item.product.name
                 },
                 unit_amount: (item.product.price * 100).to_i
               },
               quantity: item.quantity
             }
           end,
           mode: 'payment',
           success_url: @success_url,
           cancel_url: @cancel_url
         })
       end
     end