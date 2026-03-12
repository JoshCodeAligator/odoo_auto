# Architecture

## System Overview

```
┌─────────────────────────────────────────────────────────────┐
│                     Client Applications                      │
│                (Web, Mobile, External Systems)               │
└────────────────────────┬────────────────────────────────────┘
                         │
                    HTTP/HTTPS
                         │
        ┌────────────────┴────────────────┐
        │                                 │
   ┌────▼─────┐                    ┌─────▼────┐
   │   Odoo   │                    │   Rails  │
   │    ERP   │◄──────XML-RPC─────►│   API    │
   │   :8069  │                    │  :3000   │
   └────┬─────┘                    └────┬─────┘
        │                               │
        │      PostgreSQL Database      │
        │      :5432                    │
        └───────────────┬───────────────┘
                        │
                   ┌────┴────────┐
                   │  Sidekiq    │
                   │  Workers    │
                   └────┬────────┘
                        │
                   ┌────▼────┐
                   │  Redis   │
                   │ :6379    │
                   └──────────┘

        Optional ML Service (Flask)
        Port: 5000
```

## Component Details

### 1. Odoo ERP System

- **Role:** Central business system
- **Port:** 8069
- **Modules:** Sales, CRM, Inventory
- **Database:** postgres:15 (odoo_db)
- **Purpose:** Source of business events and data

### 2. Rails API Server

- **Role:** Automation engine and API gateway
- **Port:** 3000
- **Framework:** Rails 7 API
- **Runtime:** Ruby 3.2
- **Responsibilities:**
  - Event ingestion and validation
  - Workflow engine orchestration
  - Odoo integration via XML-RPC
  - Analytics calculations
  - RESTful API endpoints

### 3. Sidekiq Background Workers

- **Role:** Asynchronous job processing
- **Purpose:** Process events without blocking API
- **Queue:** Redis-backed
- **Configuration:** 5 concurrent workers
- **Retry:** 5 attempts with exponential backoff
- **Dead Letter Queue:** Failed jobs stored for analysis

### 4. PostgreSQL Database

- **Version:** 15
- **Port:** 5432
- **Shared by:** Odoo + Rails
- **Two logical databases:**
  - `odoo_db` — Odoo system data
  - `automation_engine_*` — Rails app data
- **Tables:**
  - `events` — Incoming events from Odoo
  - `workflows` — Automation rules
  - Rails internal tables (migrations, logs)

### 5. Redis Cache & Message Broker

- **Version:** 7-alpine
- **Port:** 6379
- **Uses:**
  - Sidekiq job queue
  - Session storage
  - Rate limiting
- **Persistence:** In-memory with optional RDB snapshots

### 6. Flask ML Microservice (Optional)

- **Role:** Demand prediction and ML models
- **Port:** 5000
- **Endpoint:** `/predict_demand` (POST)
- **Input:** Historical sales data
- **Output:** Demand forecast

## Data Flow Diagrams

### Event Processing Flow

```
Event Source (Odoo)
        │
        ▼
    Rails API
   POST /events
        │
        ▼
   Event Model Created
   (stored in PostgreSQL)
        │
        ▼
   AutomationWorker
   (queued in Redis)
        │
        ▼
   Sidekiq Worker
   (async processing)
        │
        ▼
   WorkflowEngine
   (apply conditions)
        │
        ▼
   ActionExecutor
   (run matched actions)
        │
        ▼
   External Systems
   (Email, Slack, Odoo)
```

### Workflow Trigger Sequence

```
1. Event arrives → /events POST
2. Event#create callbacks trigger AutomationWorker.perform_async
3. Sidekiq picks up job from Redis queue
4. WorkflowEngine checks all workflows with matching trigger
5. For each workflow:
   - Evaluate conditions against event payload
   - If conditions match, execute actions
6. Each action calls ActionExecutor
7. Actions update Odoo, send notifications, etc.
```

## API Layer

### Event Ingestion

```
POST /events
{
  "event": {
    "event_type": "sale_order_created",
    "payload": {
      "order_id": 25,
      "amount": 6200,
      "customer_id": 5
    }
  }
}

Response:
{
  "status": "processed",
  "event_id": 123
}
```

### Workflow Management

```
GET  /workflows              → List all workflows
POST /workflows              → Create new workflow
GET  /workflows/:id          → Get workflow details
PUT  /workflows/:id          → Update workflow
DEL  /workflows/:id          → Delete workflow
```

### Analytics Endpoints

```
GET /analytics/revenue        → Total sales + order count
GET /analytics/workflow_stats → Active workflows, total count
GET /analytics/event_stats    → Events by type
```

## Database Schema

### Events Table

```sql
CREATE TABLE events (
  id BIGSERIAL PRIMARY KEY,
  event_type VARCHAR NOT NULL,
  payload JSONB DEFAULT {},
  created_at TIMESTAMP,
  updated_at TIMESTAMP
);
```

### Workflows Table

```sql
CREATE TABLE workflows (
  id BIGSERIAL PRIMARY KEY,
  trigger VARCHAR NOT NULL,
  condition JSONB DEFAULT {},
  actions JSONB DEFAULT [],
  enabled BOOLEAN DEFAULT true,
  created_at TIMESTAMP,
  updated_at TIMESTAMP
);
```

## Security Considerations

1. **Database Access** — PostgreSQL runs in private Docker network
2. **API Authentication** — (To be implemented) Add JWT or OAuth2
3. **Sidekiq Web** — Mounted at `/sidekiq`, should be protected in production
4. **Environment Variables** — All credentials stored in `.env`
5. **XML-RPC** — Basic auth with Odoo credentials

## Scalability

### Current Setup (Development)

- Single Rails instance
- Single Sidekiq worker process
- Shared database

### Production Ready

- Multiple Rails instances behind load balancer
- Multiple Sidekiq workers (one per CPU core recommended)
- Database replication
- Redis cluster for message broker
- Separate read replicas for analytics

## Deployment Architecture

### Docker Compose (Development)

- Single machine, all services
- Suitable for development and testing

### Kubernetes (Production)

- Separate deployments for each service
- Horizontal pod autoscaling
- Persistent volumes for databases
- Service mesh for networking

## Integration Points

### Odoo ↔ Rails

- **Method:** XML-RPC client
- **Direction:** Bidirectional
- **Authentication:** Basic auth
- **Use Cases:**
  - Fetch sales orders, invoices, leads
  - Create purchase orders
  - Update customer data

### Rails ↔ Sidekiq

- **Method:** Redis job queue
- **Direction:** One-way (Rails enqueues, Sidekiq processes)
- **Retry Strategy:** Exponential backoff

### Rails ↔ Flask

- **Method:** HTTP POST
- **Endpoint:** `/predict_demand`
- **Use Case:** Demand forecasting for inventory planning

## Monitoring & Logging

### Available Tools

- **Sidekiq Web** — Job status, queue performance (`:3000/sidekiq`)
- **Rails Logs** — Application events (`stdout` in Docker)
- **PostgreSQL** — Database query logs
- **Redis** — Memory usage, key stats

### Metrics to Track

- Event processing time
- Workflow execution success rate
- Sidekiq queue depth
- Database query performance
- API response times
