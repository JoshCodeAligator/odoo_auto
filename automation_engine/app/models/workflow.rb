class Workflow < ApplicationRecord
  validates :trigger, :condition, :actions, presence: true

  enum trigger: {
    sale_order_created: "sale_order_created",
    sale_order_updated: "sale_order_updated",
    invoice_created: "invoice_created",
    inventory_updated: "inventory_updated",
    crm_lead_created: "crm_lead_created"
  }

  # Condition and actions are stored as JSONB
  # condition example: { amount_gt: 5000, status: "draft" }
  # actions example: ["notify_manager", "create_purchase_order", "send_email"]
  
  def self.for_event(event)
    where(trigger: event.event_type)
  end
end
