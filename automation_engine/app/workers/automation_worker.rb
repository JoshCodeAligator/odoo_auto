class AutomationWorker
  include Sidekiq::Worker
  sidekiq_options retry: 5, dead: true

  def perform(event_id)
    event = Event.find(event_id)
    WorkflowEngine.process(event)
  rescue StandardError => e
    Rails.logger.error("AutomationWorker error for event #{event_id}: #{e.message}")
    raise
  end
end
