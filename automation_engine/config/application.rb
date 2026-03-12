require_relative "boot"
require "rails/all"

Bundler.require(*Rails.groups)

module AutomationEngine
  class Application < Rails::Application
    config.api_only = true
    config.load_defaults 7.0

    # Configure ActiveRecord
    config.active_record.belongs_to_required_by_default = true

    # Configure Sidekiq
    config.active_job.queue_adapter = :sidekiq

    # Timezone
    config.time_zone = "UTC"
    config.active_record.default_timezone = :utc

    # CORS (if needed for frontend)
    # config.middleware.insert_before 0, Rack::Cors do
    #   allow do
    #     origins 'localhost', '127.0.0.1'
    #     resource '*', headers: :any, methods: [:get, :post, :put, :patch, :delete]
    #   end
    # end
  end
end
