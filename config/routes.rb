Rails.application.routes.draw do
  namespace :admin do
    resources :orders do
      member do
        patch :update_status
      end
      collection do
        patch :bulk_update_status
      end
    end
    resources :costs
    resources :cost_categories
    resource :setting, only: [:show, :edit, :update], controller: 'setting'
    get 'dashboard', to: 'dashboard#index', as: 'dashboard'
    get 'margin', to: 'margin#index', as: 'margin'
    get 'downloads/orders', to: 'downloads#orders', as: 'download_orders', format: 'xlsx'
    get 'downloads/costs', to: 'downloads#costs', as: 'download_costs', format: 'xlsx'
    root "dashboard#index"
  end
  
  root "admin/dashboard#index"
end
