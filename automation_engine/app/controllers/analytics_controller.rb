class AnalyticsController < ApplicationController
  def revenue
    orders = OdooClient.new.sales_orders
    total = orders.sum { |o| o["amount_total"].to_f }
    
    render json: { 
      revenue: total, 
      order_count: orders.length 
    }
  rescue StandardError => e
    render json: { 
      error: "Failed to fetch analytics", 
      message: e.message 
    }, status: :internal_server_error
  end

  def workflow_stats
    total_workflows = Workflow.count
    active_workflows = Workflow.where("actions != ?", []).count
    
    render json: { 
      total_workflows: total_workflows,
      active_workflows: active_workflows
    }
  end

  def event_stats
    events = Event.group(:event_type).count
    
    render json: { 
      total_events: Event.count,
      by_type: events
    }
  end
end
