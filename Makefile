.PHONY: help build up down logs clean test lint type-check k8s-deploy k8s-delete tilt-up tilt-down

help: ## Show this help message
	@echo 'Usage: make [target]'
	@echo ''
	@echo 'Targets:'
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "  %-15s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

build: ## Build Docker images
	docker-compose build

up: ## Start services with Docker Compose
	docker-compose up -d

down: ## Stop services with Docker Compose
	docker-compose down

logs: ## View logs from all services
	docker-compose logs -f

clean: ## Clean up Docker resources
	docker-compose down -v
	docker system prune -f

test: ## Run tests
	python -m pytest tests/ -v

lint: ## Run linting
	python -m flake8 app/ --max-line-length=100

type-check: ## Run type checking
	python -m mypy app/ --ignore-missing-imports

k8s-deploy: ## Deploy to Kubernetes using Kustomize
	kubectl apply -k k8s/

k8s-deploy-manual: ## Deploy to Kubernetes manually (without Kustomize)
	kubectl apply -f k8s/namespace.yaml
	kubectl apply -f k8s/clickhouse-configmap.yaml -f k8s/clickhouse-pvc.yaml -f k8s/clickhouse-deployment.yaml -f k8s/clickhouse-service.yaml
	kubectl apply -f k8s/vector-configmap.yaml -f k8s/vector-pvc.yaml -f k8s/vector-serviceaccount.yaml -f k8s/vector-clusterrole.yaml -f k8s/vector-clusterrolebinding.yaml -f k8s/vector-deployment.yaml -f k8s/vector-service.yaml
	kubectl apply -f k8s/fastapi-deployment.yaml -f k8s/fastapi-service.yaml -f k8s/fastapi-ingress.yaml

k8s-delete: ## Delete from Kubernetes using Kustomize
	kubectl delete -k k8s/ --ignore-not-found=true

k8s-delete-manual: ## Delete from Kubernetes manually (without Kustomize)
	kubectl delete -f k8s/fastapi-deployment.yaml -f k8s/fastapi-service.yaml -f k8s/fastapi-ingress.yaml --ignore-not-found=true
	kubectl delete -f k8s/vector-configmap.yaml -f k8s/vector-pvc.yaml -f k8s/vector-serviceaccount.yaml -f k8s/vector-clusterrole.yaml -f k8s/vector-clusterrolebinding.yaml -f k8s/vector-deployment.yaml -f k8s/vector-service.yaml --ignore-not-found=true
	kubectl delete -f k8s/clickhouse-configmap.yaml -f k8s/clickhouse-pvc.yaml -f k8s/clickhouse-deployment.yaml -f k8s/clickhouse-service.yaml --ignore-not-found=true
	kubectl delete -f k8s/namespace.yaml --ignore-not-found=true

k8s-build: ## Build Kubernetes manifests using Kustomize (dry run)
	kubectl kustomize k8s/

k8s-diff: ## Show diff of what would be applied
	kubectl diff -k k8s/ || true

k8s-status: ## Check Kubernetes deployment status
	kubectl get pods -n vector-clickhouse

tilt-up: ## Start Tilt development environment
	tilt up

tilt-down: ## Stop Tilt development environment
	tilt down

dev: tilt-up ## Alias for tilt-up

install: ## Install Python dependencies
	pip install -r requirements.txt

install-dev: ## Install development dependencies
	pip install -r requirements.txt
	pip install pytest flake8 mypy

port-forward: ## Port forward Kubernetes services
	kubectl port-forward -n vector-clickhouse svc/fastapi 8000:8000 &
	kubectl port-forward -n vector-clickhouse svc/vector 8686:8686 &
	kubectl port-forward -n vector-clickhouse svc/clickhouse 8123:8123 &

create-user: ## Create a test user
	curl -X POST "http://localhost:8000/api/users" \
		-H "Content-Type: application/json" \
		-d '{"username": "testuser", "email": "test@example.com"}'

get-user: ## Get test user
	curl "http://localhost:8000/api/users/123"

custom-log: ## Send custom log
	curl -X POST "http://localhost:8000/api/log" \
		-H "Content-Type: application/json" \
		-d '{"level": "info", "message": "Test log from Makefile", "extra": {"source": "makefile"}}'