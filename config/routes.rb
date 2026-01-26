Rails.application.routes.draw do
  namespace :admin do
    resources :orders
    resource :setting, only: [:show, :edit, :update]
    root "orders#index"
  end
  
  root "admin/orders#index"
end
