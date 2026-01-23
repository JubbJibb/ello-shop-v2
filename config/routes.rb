Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Health check route
  get "up" => "rails/health#show", as: :rails_health_check

  # Set root path to admin orders
  root "admin/orders#index"
  
  # Public order tracking routes
  resources :orders, only: [:show] do
    collection do
      get 'track'
      post 'search'
    end
  end
  
  # Admin panel routes
  namespace :admin do
    resources :orders
    resources :tracking_histories, only: [:create, :destroy]
  end
end
