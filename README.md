# Odoo Automation Platform

A comprehensive backend solution for automating business processes in Odoo. This platform connects Odoo ERP with a Rails API, background job processing with Sidekiq, and optional ML predictions.

## 🏗️ Architecture

The system consists of multiple microservices running in Docker:

- **Odoo 16** — ERP system with Sales, CRM, and Inventory modules
- **PostgreSQL** — Shared database for Odoo and Rails
- **Rails 7** — Automation engine API with event handling and workflow processing
- **Sidekiq** — Background job processor for asynchronous automation
- **Redis** — In-memory cache and message broker for Sidekiq
- **Python Flask** (optional) — ML microservice for demand predictions

## ✨ Features

- **Event-driven automation** — Trigger workflows based on Odoo events
- **Workflow engine** — Define rules and automate actions
- **API first** — RESTful endpoints for all operations
- **Background jobs** — Process automation asynchronously
- **Analytics** — Track revenue and automation metrics
- **ML integration** — Demand forecasting and predictions

## 🚀 Quick Start

```bash
# Clone and setup
git clone <repo-url>
cd odoo_auto

# Start all services
docker compose up

# Services will be available at:
# - Odoo:         http://localhost:8069
# - Rails API:    http://localhost:3000
# - Sidekiq Web:  http://localhost:3000/sidekiq
# - ML Service:   http://localhost:5000 (optional)
```

## 📚 Documentation

- [SETUP.md](./SETUP.md) — Detailed setup and installation guide
- [ARCHITECTURE.md](./ARCHITECTURE.md) — System design and component overview

## 🔌 API Endpoints

### Events

```
POST   /events              Create event and trigger automation
GET    /events              List all events
GET    /events/:id          Get event details
```

### Workflows

```
POST   /workflows           Create workflow rule
GET    /workflows           List all workflows
GET    /workflows/:id       Get workflow details
PUT    /workflows/:id       Update workflow
DELETE /workflows/:id       Delete workflow
```

### Analytics

```
GET    /analytics/revenue       Total sales revenue
GET    /analytics/workflow_stats Workflow statistics
GET    /analytics/event_stats    Event statistics
```

## 📋 Example Workflow

1. **Event Created** — Large sales order placed in Odoo
2. **Worker Triggered** — Sidekiq processes the event
3. **Conditions Checked** — Amount > $5000? Status = draft?
4. **Actions Executed** — Notify manager, create purchase order, send email
5. **Analytics Updated** — Record automation metrics

## 🛠️ Tech Stack

- **Backend:** Rails 7, Ruby 3.2
- **Database:** PostgreSQL 15
- **Jobs:** Sidekiq 7, Redis 7
- **ERP:** Odoo 16
- **ML:** Python Flask 3.11
- **Containerization:** Docker & Docker Compose

## 📝 Example Event Payload

```json
{
  "event": {
    "event_type": "sale_order_created",
    "payload": {
      "order_id": 25,
      "customer_id": 5,
      "amount": 6200,
      "status": "draft"
    }
  }
}
```

## 🔐 Environment Setup

Create a `.env` file in the project root:

```
RAILS_ENV=development
DATABASE_URL=postgresql://odoo:odoo@db:5432/automation_engine
REDIS_URL=redis://redis:6379/0
ODOO_URL=http://odoo:8069
ODOO_DB=odoo_db
ODOO_USERNAME=admin
ODOO_PASSWORD=admin
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push and open a Pull Request

## 📄 License

MIT License — See LICENSE file for details
