Rails.application.configure do
  config.cache_classes = true
  config.eager_load = true
  config.consider_all_requests_local = false
  config.action_controller.perform_caching = true

  config.cache_store = :memory_store, { size: 64.megabytes }

  config.log_level = :info
  config.logger = ActiveSupport::TaggedLogging.new(Logger.new(STDOUT))
  config.log_formatter = ::Logger::Formatter.new

  config.active_record.dump_schema_after_migration = false
end
