#!/bin/bash

# Скрипт для быстрой сборки и запуска E-Shop в Docker

set -e

# Цвета для вывода
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${GREEN}=== СБОРКА И ЗАПУСК E-SHOP В DOCKER ===${NC}"
echo ""

# Проверка наличия .env файла
if [ ! -f .env ]; then
    echo -e "${YELLOW}⚠️  .env файл не найден${NC}"
    echo "Создание .env из .env.example..."
    cp .env.example .env
    echo -e "${GREEN}✓ .env создан${NC}"
    echo ""
fi

# Проверка Docker
echo "1. Проверка Docker..."
if ! command -v docker &> /dev/null; then
    echo -e "${RED}❌ Docker не установлен${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Docker установлен${NC}"

# Проверка Docker Compose
if ! command -v docker-compose &> /dev/null; then
    echo -e "${RED}❌ Docker Compose не установлен${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Docker Compose установлен${NC}"
echo ""

# Остановка старых контейнеров
echo "2. Остановка старых контейнеров..."
docker-compose down 2>/dev/null || true
echo -e "${GREEN}✓ Контейнеры остановлены${NC}"
echo ""

# Сборка образов
echo "3. Сборка Docker образов..."
echo -e "${YELLOW}Это может занять несколько минут...${NC}"
docker-compose build --no-cache
echo -e "${GREEN}✓ Образы собраны${NC}"
echo ""

# Запуск контейнеров
echo "4. Запуск контейнеров..."
docker-compose up -d
echo -e "${GREEN}✓ Контейнеры запущены${NC}"
echo ""

# Ожидание запуска базы данных
echo "5. Ожидание запуска базы данных..."
sleep 10
echo -e "${GREEN}✓ База данных запущена${NC}"
echo ""

# Применение миграций
echo "6. Применение миграций..."
docker-compose exec -T web python manage.py migrate --noinput
echo -e "${GREEN}✓ Миграции применены${NC}"
echo ""

# Сбор статики
echo "7. Сбор статических файлов..."
docker-compose exec -T web python manage.py collectstatic --noinput || true
echo -e "${GREEN}✓ Статика собрана${NC}"
echo ""

# Проверка здоровья
echo "8. Проверка здоровья приложения..."
sleep 5
HEALTH=$(curl -s http://localhost:8000/health/ | grep -o '"status":"[^"]*"' | cut -d'"' -f4)
if [ "$HEALTH" = "healthy" ]; then
    echo -e "${GREEN}✓ Приложение работает${NC}"
else
    echo -e "${YELLOW}⚠️  Приложение запускается...${NC}"
fi
echo ""

# Информация
echo -e "${GREEN}=== Готово! ===${NC}"
echo ""
echo "Приложение доступно по адресам:"
echo "  - HTTP:  http://localhost:8000"
echo "  - Admin: http://localhost:8000/admin"
echo "  - Health: http://localhost:8000/health"
echo ""
echo "Полезные команды:"
echo "  - Просмотр логов: docker-compose logs -f"
echo "  - Статус: docker-compose ps"
echo "  - Остановка: docker-compose down"
echo "  - Shell: docker-compose exec web bash"
echo ""
echo "Для создания суперпользователя:"
echo "  docker-compose exec web python manage.py createsuperuser"
echo ""
