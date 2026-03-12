Rails.application.routes.draw do
  # Events API
  resources :events, only: [:create, :index, :show]

  # Workflows API
  resources :workflows

  # Analytics API
  namespace :analytics do
    get :revenue
    get :workflow_stats
    get :event_stats
  end

  # Sidekiq Web UI
  require "sidekiq/web"
  mount Sidekiq::Web => "/sidekiq"
end
