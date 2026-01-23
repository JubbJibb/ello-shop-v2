Rails.application.routes.draw do
  namespace :admin do
    resources :orders
    root "orders#index"
  end
  
  root "admin/orders#index"
end
