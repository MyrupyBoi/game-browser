Rails.application.routes.draw do
  root "games#index"

  resources :games do
    collection do
      get :random
    end
    resources :ratings, only: [:create, :destroy]
  end

  get "up" => "rails/health#show", as: :rails_health_check
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
end
