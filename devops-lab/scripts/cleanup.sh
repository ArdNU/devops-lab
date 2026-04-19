#!/bin/bash
# cleanup.sh — полная очистка окружения
set -e

echo "🧹 Останавливаем и удаляем контейнеры..."
docker compose down --volumes --remove-orphans

echo "🗑️  Удаляем образы проекта..."
docker rmi $(docker images 'devops-lab*' -q) 2>/dev/null || echo "Образов не найдено"

echo "✅ Очистка завершена"
