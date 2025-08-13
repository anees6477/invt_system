Rails.application.routes.draw do
  devise_for :users
  
  # Dashboard for admins
  get 'dashboard', to: 'dashboard#index'
  
  # Root route - redirect to dashboard for admins, products for regular users
  root 'dashboard#index'
  
  resources :products
  resources :categories
  resources :inventory_logs, only: [:index]
  resources :carts, only: [:index, :create, :destroy, :update] do
    collection do
      post 'place_order'
      post 'create_checkout_session' # Added for Stripe checkout session
    end
  end
  resources :reports, only: [] do
    get 'low_stock', on: :collection
    get 'export_csv', on: :collection
  end

  # Added routes for Stripe payment success and cancel callbacks
  get '/payment/success', to: 'carts#payment_success'
  get '/payment/cancel', to: 'carts#payment_cancel'
end