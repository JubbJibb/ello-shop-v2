Rails.application.routes.draw do
  namespace :admin do
    resources :orders do
      member do
        patch :update_status
      end
    end
    resources :costs
    resource :setting, only: [:show, :edit, :update]
    get 'dashboard', to: 'dashboards#index', as: 'dashboard'
    get 'margin', to: 'margins#index', as: 'margin'
    get 'downloads/orders', to: 'downloads#orders', as: 'download_orders', format: 'xlsx'
    get 'downloads/costs', to: 'downloads#costs', as: 'download_costs', format: 'xlsx'
    root "dashboards#index"
  end
  
  root "admin/dashboards#index"
end
