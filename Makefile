COMPOSE_FILE=docker-compose.yml
PG_CONTAINER=mindustry_postgres
NEO4J_CONTAINER=mindustry_neo4j

.PHONY: up down restart init-db pg-query neo-query benchmark clean help

help:
	@echo "  make up          - Запустить контейнеры (PostgreSQL и Neo4j) в фоне"
	@echo "  make down        - Остановить контейнеры"
	@echo "  make restart     - Перезапустить контейнеры с полным сбросом volumes"
	@echo "  make init-db     - Накатить схемы и наполнить базы данными (SQL + Cypher)"
	@echo "  make pg-query    - Выполнить 5 тестовых запросов в PostgreSQL"
	@echo "  make neo-query   - Выполнить 5 тестовых запросов в Neo4j (через cypher-shell)"
	@echo "  make benchmark   - Запустить генератор больших данных и сравнить скорость"
	@echo "  make clean       - Полностью очистить контейнеры и системные объемы данных"

up:
	docker compose -f $(COMPOSE_FILE) up -d
	@echo "Ожидание готовности баз данных..."
	@sleep 15

down:
	docker compose -f $(COMPOSE_FILE) down

restart: clean up init-db

init-db:
	@echo "Инициализация PostgreSQL..."
	docker exec -i $(PG_CONTAINER) psql -U mindustry -d mindustry < psql/schema.sql
	docker exec -i $(PG_CONTAINER) psql -U mindustry -d mindustry < psql/data.sql
	@echo "Инициализация Neo4j..."
	docker exec -i $(NEO4J_CONTAINER) cypher-shell -u neo4j -p mindustry < neo4j/schema.cypher
	@echo "Обе базы данных успешно заполнены!"

pg-query:
	@echo "Выполнение 5 запросов к PostgreSQL:"
	docker exec -i $(PG_CONTAINER) psql -U mindustry -d mindustry < psql/queries.sql

neo-query:
	@echo "Выполнение 5 запросов к Neo4j:"
	docker exec -i $(NEO4J_CONTAINER) cypher-shell -u neo4j -p mindustry < neo4j/queries.cypher

benchmark:
	@echo "Запуск генератора фейковых данных и замера времени..."
	python3 benchmark.py

clean:
	docker compose -f $(COMPOSE_FILE) down -v