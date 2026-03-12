class Event < ApplicationRecord
  validates :event_type, presence: true
  
  enum event_type: {
    sale_order_created: "sale_order_created",
    sale_order_updated: "sale_order_updated",
    invoice_created: "invoice_created",
    inventory_updated: "inventory_updated",
    crm_lead_created: "crm_lead_created"
  }

  after_create :trigger_automation

  def trigger_automation
    AutomationWorker.perform_async(id)
  end
end
