require "xmlrpc/client"

class OdooClient
  def initialize
    @url = ENV["ODOO_URL"] || "http://localhost:8069"
    @db = ENV["ODOO_DB"] || "odoo_db"
    @username = ENV["ODOO_USERNAME"] || "admin"
    @password = ENV["ODOO_PASSWORD"] || "admin"
  end

  def uid
    @uid ||= authenticate
  end

  def authenticate
    common = XMLRPC::Client.new2("#{@url}/xmlrpc/2/common")
    common.call("authenticate", @db, @username, @password, {})
  end

  def sales_orders
    models = XMLRPC::Client.new2("#{@url}/xmlrpc/2/object")
    models.call(
      "execute_kw",
      @db,
      uid,
      @username,
      "sale.order",
      "search_read",
      [[]]
    )
  rescue StandardError => e
    Rails.logger.error("Odoo API Error: #{e.message}")
    []
  end

  def invoices
    models = XMLRPC::Client.new2("#{@url}/xmlrpc/2/object")
    models.call(
      "execute_kw",
      @db,
      uid,
      @username,
      "account.invoice",
      "search_read",
      [[]]
    )
  rescue StandardError => e
    Rails.logger.error("Odoo API Error: #{e.message}")
    []
  end

  def crm_leads
    models = XMLRPC::Client.new2("#{@url}/xmlrpc/2/object")
    models.call(
      "execute_kw",
      @db,
      uid,
      @username,
      "crm.lead",
      "search_read",
      [[]]
    )
  rescue StandardError => e
    Rails.logger.error("Odoo API Error: #{e.message}")
    []
  end

  def create_purchase_order(order_data)
    models = XMLRPC::Client.new2("#{@url}/xmlrpc/2/object")
    models.call(
      "execute_kw",
      @db,
      uid,
      @username,
      "purchase.order",
      "create",
      [order_data]
    )
  rescue StandardError => e
    Rails.logger.error("Odoo Create PO Error: #{e.message}")
    nil
  end
end
