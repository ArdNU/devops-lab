#!/bin/bash
# deploy.sh — запускает всю инфраструктуру локально
set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${YELLOW}🚀 DevOps Lab — Deploy Script${NC}"
echo "================================"

# Проверяем Docker
if ! command -v docker &> /dev/null; then
    echo -e "${RED}❌ Docker не установлен. Установи: https://docs.docker.com/get-docker/${NC}"
    exit 1
fi

if ! command -v docker compose &> /dev/null 2>&1; then
    echo -e "${RED}❌ Docker Compose не найден.${NC}"
    exit 1
fi

echo -e "${GREEN}✓ Docker найден${NC}"

# Останавливаем старые контейнеры если есть
echo -e "\n${YELLOW}Останавливаем старые контейнеры...${NC}"
docker compose down --remove-orphans 2>/dev/null || true

# Собираем и запускаем
echo -e "\n${YELLOW}Собираем образы...${NC}"
docker compose build --no-cache

echo -e "\n${YELLOW}Запускаем сервисы...${NC}"
docker compose up -d

# Ждём старта
echo -e "\n${YELLOW}Ждём старта сервисов (10 сек)...${NC}"
sleep 10

# Проверяем статусы
echo -e "\n${GREEN}=== Статус контейнеров ===${NC}"
docker compose ps

# Проверяем health
echo -e "\n${YELLOW}Проверяем /health endpoint...${NC}"
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost/health 2>/dev/null || echo "000")

if [ "$HTTP_CODE" = "200" ]; then
    echo -e "${GREEN}✅ Сервис работает! HTTP $HTTP_CODE${NC}"
else
    echo -e "${RED}⚠️  Health check вернул HTTP $HTTP_CODE — проверь логи: docker compose logs${NC}"
fi

echo -e "\n${GREEN}🌐 Открой в браузере: http://localhost${NC}"
echo -e "${GREEN}🔌 API docs:          http://localhost/api/docs${NC}"
echo -e "\nЛоги: ${YELLOW}docker compose logs -f${NC}"
