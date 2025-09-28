# Vector ClickHouse Pet Project

This is a pet project demonstrating the integration between Vector and ClickHouse using a FastAPI application for log collection and analysis.

## Architecture

- **FastAPI**: REST API that generates structured logs
- **Vector**: Log collection and transformation pipeline
- **ClickHouse**: Analytics database for log storage and querying
- **Kubernetes**: Container orchestration
- **Tilt**: Development workflow automation

## Features

- Structured logging with JSON format
- Request/response logging middleware
- User activity tracking
- Error monitoring
- Real-time log processing through Vector
- ClickHouse materialized views for analytics
- Kubernetes deployment manifests
- Tilt integration for development workflow

## Quick Start

### Development with Docker Compose

```bash
# Build and start all services
docker-compose up --build

# View logs
docker-compose logs -f

# Stop services
docker-compose down
```

### Development with Kubernetes + Tilt

```bash
# Start development environment
tilt up

# Access services
# - FastAPI: http://localhost:8000
# - FastAPI Docs: http://localhost:8000/docs
# - Vector Playground: http://localhost:8686/playground
# - ClickHouse UI: http://localhost:8123/play

# Stop development environment
tilt down
```

### Kubernetes Deployment

#### Using Kustomize (Recommended)

```bash
# Apply all manifests using Kustomize
make k8s-deploy
# OR
kubectl apply -k k8s/

# Check what would be applied (dry run)
make k8s-build
# OR
kubectl kustomize k8s/

# Show diff of changes
make k8s-diff

# Delete all resources
make k8s-delete
# OR
kubectl delete -k k8s/
```

#### Manual Deployment

```bash
# Apply manifests manually step by step
make k8s-deploy-manual

# Or apply manually with kubectl
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/clickhouse-*.yaml
kubectl apply -f k8s/vector-*.yaml
kubectl apply -f k8s/fastapi-*.yaml
```

#### Monitoring Deployment

```bash
# Check deployment status
kubectl get pods -n vector-clickhouse

# Port forward services
kubectl port-forward -n vector-clickhouse svc/fastapi 8000:8000
kubectl port-forward -n vector-clickhouse svc/vector 8686:8686
kubectl port-forward -n vector-clickhouse svc/clickhouse 8123:8123
```

## API Endpoints

- `GET /` - Health check
- `GET /health` - Detailed health status
- `POST /api/users` - Create user (generates logs)
- `GET /api/users/{user_id}` - Get user (generates logs)
- `POST /api/log` - Manual log entry

## Testing the Integration

1. Start the services using your preferred method
2. Make API calls to generate logs:

```bash
# Create a user
curl -X POST "http://localhost:8000/api/users" \
  -H "Content-Type: application/json" \
  -d '{"username": "testuser", "email": "test@example.com"}'

# Get a user
curl "http://localhost:8000/api/users/123"

# Create custom log
curl -X POST "http://localhost:8000/api/log" \
  -H "Content-Type: application/json" \
  -d '{"level": "info", "message": "Custom log message", "extra": {"key": "value"}}'
```

3. Query logs in ClickHouse:

```sql
-- View recent logs
SELECT * FROM logs_db.application_logs ORDER BY timestamp DESC LIMIT 10;

-- View error logs
SELECT * FROM logs_db.error_logs ORDER BY timestamp DESC LIMIT 10;

-- View request metrics
SELECT * FROM logs_db.request_metrics ORDER BY timestamp DESC LIMIT 10;

-- View user activity
SELECT * FROM logs_db.user_activity ORDER BY timestamp DESC LIMIT 10;
```

## Development Commands

```bash
# Run tests
tilt trigger run-tests

# Run linting
tilt trigger lint

# Run type checking
tilt trigger type-check
```

## Project Structure

```
.
├── app/                          # FastAPI application
│   ├── __init__.py
│   ├── main.py                  # Main application
│   └── logger.py                # Logging configuration
├── clickhouse/                  # ClickHouse configuration
│   └── init.sql                 # Database schema
├── vector/                      # Vector configuration
│   └── vector.toml              # Vector config
├── k8s/                         # Kubernetes manifests
│   ├── kustomization.yaml      # Kustomize configuration
│   ├── namespace.yaml           # Namespace
│   ├── clickhouse-configmap.yaml
│   ├── clickhouse-pvc.yaml
│   ├── clickhouse-deployment.yaml
│   ├── clickhouse-service.yaml
│   ├── vector-configmap.yaml
│   ├── vector-pvc.yaml
│   ├── vector-serviceaccount.yaml
│   ├── vector-clusterrole.yaml
│   ├── vector-clusterrolebinding.yaml
│   ├── vector-deployment.yaml
│   ├── vector-service.yaml
│   ├── fastapi-deployment.yaml
│   ├── fastapi-service.yaml
│   └── fastapi-ingress.yaml
├── logs/                        # Log directory
│   └── .gitkeep
├── Dockerfile                   # FastAPI container
├── docker-compose.yml           # Docker Compose setup
├── Tiltfile                     # Tilt configuration
├── Makefile                     # Build automation
├── requirements.txt             # Python dependencies
└── README.md                   # This file
```

## Monitoring and Observability

- **Vector Playground**: Real-time log processing visualization
- **ClickHouse Play UI**: Query interface for log analysis
- **FastAPI Docs**: Interactive API documentation
- **Kubernetes Dashboard**: Container and resource monitoring

## Configuration

Environment variables:
- `ENVIRONMENT`: Deployment environment (development/kubernetes)
- `APP_VERSION`: Application version for tracking
- `PYTHONPATH`: Python module path
- `PYTHONUNBUFFERED`: Python output buffering

## Kustomize Benefits

The project uses Kustomize for Kubernetes deployment automation:

- **Simplified Deployment**: Single command deploys all resources in correct order
- **Resource Management**: Automatic labeling and organization of resources
- **Environment Flexibility**: Easy to customize for different environments
- **Dependency Handling**: Ensures resources are applied in the right sequence
- **Dry Run Support**: Preview changes before applying them

## Performance Considerations

- ClickHouse tables use compression and partitioning
- Vector buffers logs for batch processing
- TTL policies automatically clean old logs
- Materialized views provide fast analytics queries