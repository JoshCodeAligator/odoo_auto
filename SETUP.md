# Setup Guide

## Phase 0: Prerequisites

### Required Tools

```bash
# Check Ruby
ruby -v
# Expected: ruby 3.x.x

# Check Rails
rails -v
# Expected: Rails 7.0.0 or higher

# Check Docker
docker -v
docker compose --version
# Expected: Docker 20.x+ and Docker Compose 2.x+

# Check Git
git -v
```

### Installation (macOS)

#### Using Homebrew

```bash
# Install Homebrew (if not already installed)
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Install Ruby with rbenv
brew install rbenv
rbenv install 3.2.0
rbenv global 3.2.0

# Install Rails
gem install rails

# Install Docker
brew install --cask docker
# Launch Docker Desktop from Applications

# Install PostgreSQL CLI tools (for local development)
brew install postgresql

# Install Redis (optional, for local testing)
brew install redis
```

#### Using RVM (Alternative)

```bash
curl -sSL https://get.rvm.io | bash -s stable
rvm install 3.2.0
rvm use 3.2.0 --default
```

## Phase 1: Project Setup

### Clone/Create Project

```bash
# Clone or navigate to project
cd /path/to/odoo_auto

# Verify structure
ls -la
# Expected: docker-compose.yml, Dockerfile, README.md, automation_engine/, ml_service/
```

### Environment Configuration

```bash
# Create .env file at project root
cat > .env << EOF
RAILS_ENV=development
RAILS_MAX_THREADS=5
DATABASE_URL=postgresql://odoo:odoo@db:5432/automation_engine
REDIS_URL=redis://redis:6379/0
ODOO_URL=http://odoo:8069
ODOO_DB=odoo_db
ODOO_USERNAME=admin
ODOO_PASSWORD=admin
FLASK_ENV=development
EOF

# Verify file created
cat .env
```

## Phase 2: Rails Application Setup

### Generate Rails App Structure

The `automation_engine` folder needs a standard Rails app structure. You have two options:

#### Option A: Bootstrap from Existing Files (Current)

The Rails application files are already in place with:

- `Gemfile` with all dependencies
- Models (`app/models/`)
- Controllers (`app/controllers/`)
- Services (`app/services/`)
- Workers (`app/workers/`)
- Configuration (`config/`)
- Migrations (`db/migrate/`)

No additional scaffolding needed! The Docker build will handle gem installation.

#### Option B: Fresh Rails Generation (If Needed)

```bash
# Navigate to automation_engine directory
cd automation_engine

# Initialize Rails project (skip if using existing files)
rails new . --api -d postgresql --skip-bundle

# The existing files will be preserved
```

### Install Dependencies

Dependencies will be installed automatically during Docker build. For local development:

```bash
cd automation_engine

# Install gems locally
bundle install

# Setup database
rails db:create
rails db:migrate
```

## Phase 3: Docker Compose Setup

### Start Services

```bash
# Navigate to project root
cd /path/to/odoo_auto

# Build images
docker compose build

# Start all services
docker compose up

# Output: Services starting up
```

### Verify Services

In another terminal:

```bash
# Check running containers
docker compose ps

# Expected output:
# CONTAINER ID   IMAGE      COMMAND                 STATUS        PORTS
# xxx            postgres   "postgres"              Up 2 mins     5432/tcp
# xxx            odoo:16    "/entrypoint.sh ..."   Up 2 mins     8069/tcp
# xxx            redis      "redis-server"         Up 2 mins     6379/tcp
# xxx            rails      "bundle exec rails"    Up 1 min      3000/tcp
# xxx            sidekiq    "bundle exec sidekiq"  Up 1 min      (no public port)
```

### Service URLs

Once running, access services at:

```
Odoo:              http://localhost:8069
Rails API:         http://localhost:3000
Sidekiq Web:       http://localhost:3000/sidekiq
PostgreSQL:        localhost:5432 (db user/pass: odoo/odoo)
Redis:             localhost:6379
Flask ML Service:  http://localhost:5000
```

## Phase 4: Odoo Initial Setup

### Create Odoo Database

1. Visit http://localhost:8069
2. Click "Create database"
3. Enter:
   - **Database name:** `odoo_db`
   - **Email:** `admin@example.com`
   - **Password:** `admin`
   - **Phone number:** (optional)
4. Click "Create database"

### Install Modules

1. In Odoo, go to **Apps**
2. Search and install:
   - **Sales** (includes sales orders)
   - **CRM** (customer relationship management)
   - **Inventory** (stock management)
3. Create sample data (optional)

### Verify Odoo Running

```bash
# Test Odoo API
curl -X POST http://localhost:8069/jsonrpc \
  -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","method":"call","params":{"service":"common","method":"version"},"id":1}'

# Expected response with version info
```

## Phase 5: Test Event System

### Test Event Creation

```bash
# Create an event via API
curl -X POST http://localhost:3000/events \
  -H "Content-Type: application/json" \
  -d '{
    "event": {
      "event_type": "sale_order_created",
      "payload": {
        "order_id": 25,
        "amount": 6200,
        "customer_id": 5
      }
    }
  }'

# Expected response:
# {"status":"processed","event_id":1}
```

### List Events

```bash
curl http://localhost:3000/events

# Response: Array of events
```

### Create a Workflow

```bash
curl -X POST http://localhost:3000/workflows \
  -H "Content-Type: application/json" \
  -d '{
    "workflow": {
      "trigger": "sale_order_created",
      "condition": {"amount_gt": 5000},
      "actions": ["notify_manager", "send_email"]
    }
  }'

# Expected response: Workflow created with ID
```

### Monitor Background Jobs

Visit http://localhost:3000/sidekiq to:

- View job queue
- Monitor worker status
- Track retry attempts
- View dead letter queue

## Phase 6: Development Workflow

### Local Development (Optional)

If developing locally without Docker:

```bash
# Terminal 1: PostgreSQL
brew services start postgresql

# Terminal 2: Redis
redis-server

# Terminal 3: Rails Server
cd automation_engine
rails s -p 3000

# Terminal 4: Sidekiq
cd automation_engine
bundle exec sidekiq

# Terminal 5: Optional ML Service
cd ml_service
python -m flask run --port 5000
```

### Database Migrations

```bash
# Create migration
cd automation_engine
rails g migration CreateEvent event_type:string payload:jsonb

# Run migrations inside container
docker compose exec rails rails db:migrate

# Or locally
rails db:migrate
```

### Testing

```bash
cd automation_engine

# Run tests (RSpec)
bundle exec rspec

# With coverage
COVERAGE=true bundle exec rspec
```

## Phase 7: API Testing

### Postman Collection

Import this environment into Postman:

```json
{
  "name": "Odoo Automation Platform",
  "values": [
    {
      "key": "base_url",
      "value": "http://localhost:3000",
      "enabled": true
    },
    {
      "key": "odoo_url",
      "value": "http://localhost:8069",
      "enabled": true
    }
  ]
}
```

### Sample Requests

```bash
# Create Event
POST /events
Body: {
  "event": {
    "event_type": "sale_order_created",
    "payload": {"order_id": 25, "amount": 6200}
  }
}

# Get Events
GET /events

# Create Workflow
POST /workflows
Body: {
  "workflow": {
    "trigger": "sale_order_created",
    "condition": {"amount_gt": 5000},
    "actions": ["notify_manager"]
  }
}

# Get Workflows
GET /workflows

# Get Revenue Analytics
GET /analytics/revenue

# Get Event Stats
GET /analytics/event_stats
```

## Phase 8: Troubleshooting

### Service Won't Start

```bash
# View logs
docker compose logs -f

# Check specific service
docker compose logs rails
docker compose logs odoo
docker compose logs sidekiq

# Rebuild images
docker compose down
docker compose build --no-cache
docker compose up
```

### Database Issues

```bash
# Reset database
docker compose down -v
docker compose up

# Or inside container
docker compose exec rails rails db:drop db:create db:migrate
```

### Redis Connection Error

```bash
# Check Redis is running
docker compose logs redis

# Verify Redis connectivity
docker compose exec rails redis-cli -h redis ping
# Expected: PONG
```

### Odoo Database Already Exists Error

```bash
# Odoo uses a different database name, ensure correct setup
# In Odoo UI, use different name or drop from psql:
docker compose exec db psql -U odoo -c "DROP DATABASE odoo_db;"
```

## Phase 9: Production Deployment

### Docker Hub Push

```bash
# Build for production
docker compose -f docker-compose.yml build

# Tag images
docker tag odoo_auto-rails:latest yourusername/automation-engine:latest
docker tag odoo_auto-sidekiq:latest yourusername/automation-sidekiq:latest

# Push to registry
docker push yourusername/automation-engine:latest
docker push yourusername/automation-sidekiq:latest
```

### Environment Variables for Production

```bash
# Create .env.production
cat > .env.production << EOF
RAILS_ENV=production
RAILS_LOG_TO_STDOUT=true
RAILS_MAX_THREADS=10
DATABASE_URL=postgresql://user:password@prod-db:5432/automation_engine
REDIS_URL=redis://prod-redis:6379/0
ODOO_URL=https://odoo.yourdomain.com
ODOO_DB=production_odoo
ODOO_USERNAME=api_user
ODOO_PASSWORD=$(openssl rand -base64 32)
EOF
```

## Next Steps

1. **Add Frontend** (Optional) — React/Next.js dashboard for workflow builder
2. **Add Authentication** — JWT or OAuth2 for API security
3. **Setup CI/CD** — GitHub Actions, GitLab CI, or Jenkins
4. **Add Monitoring** — Prometheus, Grafana, Datadog
5. **Scale Workers** — Multiple Sidekiq instances for high-volume events

## Resources

- [Rails Guide](https://guides.rubyonrails.org/)
- [Sidekiq Documentation](https://sidekiq.org/)
- [Odoo API](https://www.odoo.com/documentation/16.0/developer/reference/external_api.html)
- [Docker Compose](https://docs.docker.com/compose/)
- [PostgreSQL Docs](https://www.postgresql.org/docs/)
