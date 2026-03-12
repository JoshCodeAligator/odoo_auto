# Automation Engine

Rails API backend for the Odoo Automation Platform.

## Structure

```
app/
├── models/
│   ├── event.rb                 # Event model
│   ├── workflow.rb              # Workflow definition
│   └── application_record.rb    # Base model
├── controllers/
│   ├── events_controller.rb     # Event API endpoints
│   ├── workflows_controller.rb  # Workflow CRUD
│   ├── analytics_controller.rb  # Analytics endpoints
│   └── application_controller.rb
├── services/
│   ├── odoo_client.rb           # Odoo XML-RPC integration
│   ├── workflow_engine.rb       # Workflow processing logic
│   └── action_executor.rb       # Action execution
└── workers/
    └── automation_worker.rb     # Sidekiq background worker

config/
├── routes.rb        # API endpoints
├── database.yml     # Database configuration
├── sidekiq.rb       # (moved to initializers)
└── initializers/
    └── sidekiq.rb   # Sidekiq initialization

db/
├── migrate/         # ActiveRecord migrations
└── seeds.rb         # Seed data
```

## Running Locally

```bash
# Install dependencies
bundle install

# Create database
rails db:create
rails db:migrate

# Seed sample data
rails db:seed

# Start Rails server
rails s

# In another terminal, start Sidekiq
bundle exec sidekiq
```

## API Examples

```bash
# Create event
curl -X POST http://localhost:3000/events \
  -H "Content-Type: application/json" \
  -d '{"event":{"event_type":"sale_order_created","payload":{"order_id":25,"amount":6200}}}'

# Create workflow
curl -X POST http://localhost:3000/workflows \
  -H "Content-Type: application/json" \
  -d '{"workflow":{"trigger":"sale_order_created","condition":{"amount_gt":5000},"actions":["notify_manager"]}}'

# Get events
curl http://localhost:3000/events

# Get analytics
curl http://localhost:3000/analytics/revenue
```

## Testing

```bash
bundle exec rspec
```
