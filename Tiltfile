# Tiltfile for Vector ClickHouse Pet Project

# Load Kubernetes YAML files using Kustomize
k8s_yaml(kustomize('k8s'))

# Build FastAPI Docker image
docker_build(
    'fastapi-vector-clickhouse',
    '.',
    dockerfile='Dockerfile',
    live_update=[
        sync('./app', '/app/app'),
        run('pip install -r requirements.txt', trigger=['./requirements.txt']),
    ]
)

# Port forwards for local development
k8s_resource('clickhouse', port_forwards=['8123:8123', '9000:9000'])
k8s_resource('vector', port_forwards=['8686:8686'])
k8s_resource('fastapi', port_forwards=['8000:8000'])

# Resource dependencies
k8s_resource('vector', resource_deps=['clickhouse'])
k8s_resource('fastapi', resource_deps=['vector'])

# Local resource for running tests
local_resource(
    'run-tests',
    'python -m pytest tests/ -v',
    deps=['./tests', './app'],
    auto_init=False,
    trigger_mode=TRIGGER_MODE_MANUAL
)

# Local resource for linting
local_resource(
    'lint',
    'python -m flake8 app/ --max-line-length=100',
    deps=['./app'],
    auto_init=False,
    trigger_mode=TRIGGER_MODE_MANUAL
)

# Local resource for type checking
local_resource(
    'type-check',
    'python -m mypy app/ --ignore-missing-imports',
    deps=['./app'],
    auto_init=False,
    trigger_mode=TRIGGER_MODE_MANUAL
)

# Create logs directory if it doesn't exist
local('mkdir -p logs')

# Development helpers
print('🚀 Vector ClickHouse Pet Project')
print('📊 ClickHouse UI: http://localhost:8123/play')
print('📋 Vector Playground: http://localhost:8686/playground')
print('🚀 FastAPI App: http://localhost:8000')
print('📋 FastAPI Docs: http://localhost:8000/docs')
print('')
print('Manual Commands:')
print('  - tilt trigger run-tests')
print('  - tilt trigger lint')
print('  - tilt trigger type-check')