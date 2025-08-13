Rails.logger.info "Setting Stripe API key: #{Rails.application.credentials.dig(:stripe, :secret_key)}"
Stripe.api_key = Rails.application.credentials.dig(:stripe, :secret_key) || ENV['STRIPE_SECRET_KEY']
Rails.logger.info "Stripe API key set: #{Stripe.api_key}"