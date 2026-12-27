.PHONY: check lint types test fmt install dev run image psql db-reset migrate watch

# Everything CI checks
check: lint types test

# Formatting and lint rules
lint:
	uv run ruff format --check .
	uv run ruff check .

# Types, strict
types:
	uv run mypy .

# Tests
test:
	uv run python manage.py test

# Format, and fix what lints
fmt:
	uv run ruff format .
	uv run ruff check --fix .

# Install the locked dependencies
install:
	uv sync --locked

# The whole dev stack, through process-compose
dev: install
	process-compose up

# The web app alone
run:
	uv run python manage.py runserver 127.0.0.1:8010

# Build the production image
image:
	docker build --tag watcher:local .

# A shell on the dev database, as the app's role
psql:
	docker compose exec postgres psql -U watcher

# Delete the dev database; the next `make dev` starts a new one
db-reset:
	docker compose down --volumes

# watcher

# Apply pending migrations
migrate:
	uv run python manage.py migrate

# Check every active target once
watch:
	uv run python manage.py run_watch
