Rails.application.routes.draw do
  namespace :admin do
    resources :orders
    resources :costs
    resource :setting, only: [:show, :edit, :update]
    get 'dashboard', to: 'dashboards#index', as: 'dashboard'
    get 'margin', to: 'margins#index', as: 'margin'
    root "dashboards#index"
  end
  
  root "admin/dashboards#index"
end
