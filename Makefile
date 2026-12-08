-include .env 
export

.DEFAULT_GOAL := help
.PHONY: help up down restart logs ps psql run test vet fmt check migrate_up migrate-down migrate-version migrate-force

help: ## список команд
	@grep -E '^[a-zA-Z_-]+:.*## ' Makefile | awk 'BEGIN {FS = ":.*## "}; {printf "  %-18s %s\n", $$1, $$2}'

up: ## подняться мигрировать в верх
	docker compose up -d

down: ## мигрировать в низ
	docker compose down

restart: ## перезапустить докер 
	docker compose restart

logs:	## Логи докера 
	docker compose logs -f 

ps: ## Статус контейнеров
	docker compose ps

psql: ## Открыть консоль Postgres
	docker compose exec postgres psql -U $(POSTGRES_USER) -d $(POSTGRES_DB)

redis-cli: ## Открыть консоль Redis
	docker compose exec redis redis-cli

run: ## Запустить приложение
	cd back && go run ./cmd/api

test: ## Запустить тесты
	cd back && go test ./...

test_race: ## Запустить тесты с проверкой гонки
	cd back && go test -race ./...

vet: ## Статический анализ кода
	cd back && go vet ./...

fmt: ## Отформатировать код
	gofmt -w .

clean cache: 
	go clean -cache -testcache -modcache

check: fmt vet test ## Форматирование, анализ и тесты

migrate-new: ## Создать миграцию: make migrate-new name=create_campaigns
	migrate create -ext sql -dir migrations -seq $(name)

migrate-up: ## Применить миграции
	migrate -path migrations -database "$(DATABASE_URL)" up

migrate-down: ## Откатить одну миграцию
	migrate -path migrations -database "$(DATABASE_URL)" down 1

migrate-version: ## Показать версию миграций
	migrate -path migrations -database "$(DATABASE_URL)" version

migrate-force: ## Почистить миграцию 
	migrate -path migrations -database "$(DATABASE_URL)" force