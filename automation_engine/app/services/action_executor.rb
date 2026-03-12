class ActionExecutor
  def self.run(action, event)
    case action
    when "notify_manager"
      NotificationService.notify(event)
    when "create_purchase_order"
      create_purchase_order(event)
    when "send_email"
      send_email(event)
    when "update_analytics"
      update_analytics(event)
    else
      Rails.logger.warn("Unknown action: #{action}")
    end
  end

  private

  def self.create_purchase_order(event)
    odoo = OdooClient.new
    order_data = {
      partner_id: event.payload["supplier_id"],
      order_line: [
        [0, 0, {
          product_id: event.payload["product_id"],
          product_qty: event.payload["quantity"],
          price_unit: event.payload["unit_price"]
        }]
      ]
    }
    odoo.create_purchase_order(order_data)
  rescue StandardError => e
    Rails.logger.error("Failed to create PO: #{e.message}")
  end

  def self.send_email(event)
    Rails.logger.info("Sending email for event: #{event.event_type}")
    # Integration with ActionMailer can go here
  end

  def self.update_analytics(event)
    Rails.logger.info("Updating analytics for event: #{event.event_type}")
    # Analytics processing logic here
  end
end

class NotificationService
  def self.notify(event)
    Rails.logger.info("Large order detected: #{event.payload}")
    # Slack, email, or other notification integration here
  end
end
