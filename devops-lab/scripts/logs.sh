#!/bin/bash
# logs.sh — просмотр логов конкретного сервиса
SERVICE=${1:-""}

if [ -z "$SERVICE" ]; then
    echo "Использование: ./logs.sh [nginx|api|web]"
    echo "Без аргумента — все сервисы:"
    docker compose logs -f --tail=50
else
    docker compose logs -f --tail=100 "$SERVICE"
fi
