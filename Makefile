# Clip Engine - Makefile

.PHONY: up down build logs shell-backend shell-worker clean

up:
	docker-compose up --build

down:
	docker-compose down

build:
	docker-compose build

logs:
	docker-compose logs -f

logs-backend:
	docker-compose logs -f backend

logs-worker:
	docker-compose logs -f worker

shell-backend:
	docker-compose exec backend bash

shell-worker:
	docker-compose exec worker bash

# Prod
up-prod:
	docker-compose -f docker-compose.prod.yml up --build -d

down-prod:
	docker-compose -f docker-compose.prod.yml down

# Dev local (sin docker)
dev-backend:
	cd backend && pip install -r requirements.txt && uvicorn main:app --reload --port 8000

dev-worker:
	cd backend && python -m workers.job_runner

dev-frontend:
	cd frontend && npm install && npm run dev

clean:
	docker-compose down -v
	rm -f storage/clip_engine.db
	rm -rf storage/source_assets/* storage/generated_outputs/*
	find . -name __pycache__ -exec rm -rf {} + 2>/dev/null || true
