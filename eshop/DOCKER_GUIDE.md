# Руководство по сборке E-Shop в Docker

## 📋 Требования

- Docker Engine 20.10+
- Docker Compose 2.0+

## 🚀 Быстрый старт

### 1. Подготовка окружения

```bash
# Перейдите в директорию проекта
cd eshop

# Настройте переменные окружения
cp .env.example .env
# Отредактируйте .env при необходимости
```

### 2. Сборка и запуск

```bash
# Сборка Docker образов
docker-compose build

# Запуск всех сервисов
docker-compose up -d

# Проверка статуса
docker-compose ps
```

### 3. Первичная настройка

```bash
# Применение миграций
docker-compose exec web python manage.py migrate --noinput

# Сбор статики
docker-compose exec web python manage.py collectstatic --noinput

# Создание суперпользователя
docker-compose exec web python manage.py createsuperuser

# Загрузка тестовых данных (опционально)
docker-compose exec web python manage.py loaddata products.json
```

### 4. Проверка работы

```bash
# Проверка health check
curl http://localhost:8000/health/

# Проверка логов
docker-compose logs -f web

# Открыть в браузере
# http://localhost:8000
```

## 🔧 Подробные команды

### Сборка образов

```bash
# Полная пересборка без кэша
docker-compose build --no-cache

# Пересборка только web сервиса
docker-compose build web

# Пересборка с использованием BuildKit
DOCKER_BUILDKIT=1 docker-compose build
```

### Управление контейнерами

```bash
# Запуск всех сервисов
docker-compose up -d

# Запуск в foreground с логами
docker-compose up

# Запуск конкретного сервиса
docker-compose up -d web

# Остановка всех сервисов
docker-compose stop

# Остановка и удаление контейнеров
docker-compose down

# Остановка с удалением томов (удаляет базу данных!)
docker-compose down -v

# Перезапуск сервиса
docker-compose restart web

# Перезапуск всех сервисов
docker-compose restart
```

### Просмотр логов

```bash
# Все логи в реальном времени
docker-compose logs -f

# Логи конкретного сервиса
docker-compose logs -f web
docker-compose logs -f db
docker-compose logs -f nginx

# Последние 100 строк
docker-compose logs --tail=100 web

# Логи за последние 10 минут
docker-compose logs --since=10m web
```

### Выполнение команд в контейнерах

```bash
# Вход в shell веб-контейнера
docker-compose exec web bash

# Выполнение команды manage.py
docker-compose exec web python manage.py check
docker-compose exec web python manage.py migrate
docker-compose exec web python manage.py createsuperuser

# Вход в базу данных
docker-compose exec db psql -U postgres -d eshop_db

# Redis CLI
docker-compose exec redis redis-cli
```

### Мониторинг

```bash
# Статус всех контейнеров
docker-compose ps

# Использование ресурсов
docker stats

# Информация о контейнере
docker inspect eshop_web

# Размер образов
docker images
```

### Очистка

```bash
# Удаление остановленных контейнеров
docker container prune

# Удаление неиспользуемых образов
docker image prune -a

# Удаление неиспользуемых томов
docker volume prune

# Полная очистка (осторожно!)
docker system prune -a --volumes
```

## 🌍 Режимы работы

### Режим разработки (Development)

```bash
# Использование docker-compose.dev.yml
docker-compose -f docker-compose.yml -f docker-compose.dev.yml up -d

# Или установка переменной окружения
export DJANGO_ENV=development
docker-compose up -d
```

### Режим продакшн (Production)

```bash
# Использование docker-compose.prod.yml
docker-compose -f docker-compose.yml -f docker-compose.prod.yml up -d

# Или установка переменной окружения
export DJANGO_ENV=production
docker-compose up -d
```

## 📦 Оптимизация сборки

### 1. Использование BuildKit

```bash
# Включение BuildKit
export DOCKER_BUILDKIT=1

# Сборка с BuildKit
docker-compose build
```

### 2. Кэширование слоев

```bash
# Сборка с кэшем (по умолчанию)
docker-compose build

# Без кэша (для отладки)
docker-compose build --no-cache
```

### 3. Многоэтапная сборка

Dockerfile уже использует многоэтапную сборку для уменьшения размера образа:

```dockerfile
# Stage 1: Builder (с зависимостями)
FROM python:3.11-slim as builder
...

# Stage 2: Runtime (только runtime зависимости)
FROM python:3.11-slim
COPY --from=builder /root/.local /root/.local
...
```

## 🔐 Настройка для продакшн

### 1. Настройка .env

```env
# Django
DEBUG=False
SECRET_KEY=ваш-секретный-ключ
ALLOWED_HOSTS=yourdomain.com,www.yourdomain.com
DJANGO_ENV=production

# Database
POSTGRES_DB=eshop_db
POSTGRES_USER=postgres
POSTGRES_PASSWORD=сложный-пароль

# Email
EMAIL_HOST=smtp.gmail.com
EMAIL_PORT=587
EMAIL_USE_TLS=True
EMAIL_HOST_USER=noreply@yourdomain.com
EMAIL_HOST_PASSWORD=app-пароль
```

### 2. Настройка SSL сертификатов

```bash
# Создание директории для сертификатов
mkdir -p certs

# Использование Let's Encrypt (на сервере)
certbot certonly --nginx -d yourdomain.com

# Копирование сертификатов
cp /etc/letsencrypt/live/yourdomain.com/fullchain.pem certs/
cp /etc/letsencrypt/live/yourdomain.com/privkey.pem certs/
```

### 3. Настройка Nginx

Файл `nginx.conf` уже настроен для продакшн. Проверьте:

```nginx
# Включите HTTPS (раскомментируйте)
server {
    listen 443 ssl http2;
    ssl_certificate /etc/nginx/certs/fullchain.pem;
    ssl_certificate_key /etc/nginx/certs/privkey.pem;
    ...
}
```

## 🐛 Устранение проблем

### Проблема: Контейнер не запускается

```bash
# Проверка логов
docker-compose logs web

# Проверка статуса
docker-compose ps

# Пересборка
docker-compose down
docker-compose build --no-cache
docker-compose up -d
```

### Проблема: База данных не доступна

```bash
# Проверка подключения
docker-compose exec web python manage.py dbshell

# Перезапуск базы данных
docker-compose restart db

# Проверка health check
docker-compose exec db pg_isready -U postgres
```

### Проблема: Нет доступа к файлам

```bash
# Проверка прав
docker-compose exec web ls -la /app

# Исправление прав
docker-compose exec web chown -R appuser:appuser /app
```

### Проблема: Слишком большие логи

```bash
# Очистка логов
docker-compose exec web truncate -s 0 /app/logs/django.log

# Настройка ротации в settings.py
```

## 📊 Мониторинг

### Health checks

```bash
# Проверка health check веб-сервиса
curl http://localhost:8000/health/

# Проверка статуса health check
docker inspect eshop_web | grep -A 10 Health
```

### Метрики

```bash
# Использование ресурсов
docker stats

# Размер контейнеров
docker ps -s

# Размер образов
docker images
```

## 🔄 CI/CD

### GitHub Actions

CI/CD настроен в `.github/workflows/ci-cd.yml`:

- Автоматическое тестирование
- Сборка Docker образов
- Деплой на сервер

### Локальный деплой

```bash
# Скрипт обновления
chmod +x scripts/update.sh
./scripts/update.sh

# Или вручную
git pull origin main
docker-compose pull
docker-compose up -d
docker-compose exec web python manage.py migrate --noinput
docker-compose exec web python manage.py collectstatic --noinput
docker-compose restart web
```

## 📝 Дополнительные команды

### Бэкапы

```bash
# Бэкап базы данных
docker-compose exec db pg_dump -U postgres eshop_db > backup.sql

# Восстановление базы данных
cat backup.sql | docker-compose exec -T db psql -U postgres eshop_db

# Бэкап томов
docker run --rm -v eshop_postgres_data:/data -v $(pwd):/backup ubuntu tar czf /backup/postgres_backup.tar.gz /data
```

### Миграции

```bash
# Создание миграций
docker-compose exec web python manage.py makemigrations

# Применение миграций
docker-compose exec web python manage.py migrate

# Проверка миграций
docker-compose exec web python manage.py showmigrations

# Откат миграции
docker-compose exec web python manage.py migrate app_name migration_name
```

### Статические файлы

```bash
# Сбор статики
docker-compose exec web python manage.py collectstatic --noinput

# Очистка статики
docker-compose exec web python manage.py collectstatic --clear --noinput

# Поиск статических файлов
docker-compose exec web python manage.py findstatic css/style.css
```

## 🔗 Полезные ссылки

- [Docker Documentation](https://docs.docker.com/)
- [Docker Compose Documentation](https://docs.docker.com/compose/)
- [Django Docker Best Practices](https://docs.djangoproject.com/en/4.2/howto/deployment/wsgi/gunicorn/)

## 💡 Советы

1. **Используйте .env файл** для хранения секретов
2. **Не коммитьте .env** в git
3. **Используйте отдельные volumes** для данных
4. **Настройте логирование** для продакшн
5. **Используйте health checks** для мониторинга
6. **Регулярно делайте бэкапы**
7. **Ограничивайте ресурсы** контейнеров
8. **Используйте multi-stage builds** для уменьшения размера

## 🎯 Чек-лист перед продакшн

- [ ] Настроен `.env` для продакшн
- [ ] `DEBUG=False`
- [ ] Настроены `ALLOWED_HOSTS`
- [ ] Настроены SSL сертификаты
- [ ] Применены все миграции
- [ ] Собрана статика
- [ ] Создан суперпользователь
- [ ] Настроены бэкапы
- [ ] Настроен мониторинг
- [ ] Проверены health checks
- [ ] Настроены алерты
- [ ] Протестирован rollback план
