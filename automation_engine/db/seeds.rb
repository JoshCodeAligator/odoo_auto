# Seed database
puts "Creating sample workflows..."

# Workflow 1: Large sales order
Workflow.find_or_create_by!(trigger: "sale_order_created") do |w|
  w.condition = { amount_gt: 5000 }
  w.actions = ["notify_manager", "create_purchase_order"]
  w.enabled = true
end

puts "Sample data created!"
