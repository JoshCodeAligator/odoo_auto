Rails.application.configure do
  config.cache_classes = true
  config.eager_load = true
  config.consider_all_requests_local = false
  config.action_controller.perform_caching = false

  config.share_db_client_with_AR_base_class = true

  config.log_level = :debug
  config.logger = ActiveSupport::TaggedLogging.new(Logger.new(STDOUT))
  config.log_formatter = ::Logger::Formatter.new

  config.active_record.migration_error = :page_load
end
