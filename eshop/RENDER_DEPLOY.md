# Деплой на Render.com

## Подготовка к деплою

### 1. Загрузка кода в GitHub

```bash
git init
git add .
git commit -m "Initial commit"
git branch -M main
git remote add origin https://github.com/ВАШ_ЮЗЕРНЕЙМ/eshop.git
git push -u origin main
```

### 2. Создание деплоя через Render Blueprint

1. Перейдите на [render.com](https://render.com)
2. Войдите или зарегистрируйтесь через GitHub
3. Нажмите **"New +"** → **"Blueprint"**
4. Подключите репозиторий GitHub
5. Render автоматически найдет `render.yaml`
6. Нажмите **"Apply Blueprint"**

**Файлы, исключенные из деплоя:** (см. `.renderignore`)
- Локальные базы данных, логи, медиа файлы
- Docker compose файлы
- Документация и IDE файлы

### 3. Что создаст Blueprint:

- **Web Service** (eshop) - Django приложение
  - Docker-контейнер с Python 3.11
  - Gunicorn как WSGI сервер
  - Автоматические health checks
  - HTTPS по умолчанию

- **PostgreSQL Database** (eshop-db)
  - Бесплатный план (1GB)
  - Автоматическое подключение к приложению

### 4. После деплоя:

**Миграции выполняются автоматически** при первом запуске через `entrypoint.sh`

1. Дождитесь завершения первого деплоя (~3-5 минут)
2. Приложение будет доступно по URL: `https://eshshop.onrender.com`

### Создание суперпользователя (опционально):
   ```bash
   python manage.py createsuperuser
   ```

3. Приложение будет доступно по URL: `https://eshhop.onrender.com`

## Переменные окружения

Blueprint автоматически устанавливает:
- `SECRET_KEY` - генерируется автоматически
- `DEBUG` - False (продакшн)
- `DATABASE_URL` - подключение к PostgreSQL
- `ALLOWED_HOSTS` - *.onrender.com

## Мониторинг

- **Logs**: Dashboard → eshop → Logs
- **Metrics**: Dashboard → eshop → Metrics
- **Health Checks**: Автоматически проверяются каждые 30 сек

## Бесплатные ограничения

- **Web Service**: 512MB RAM, 0.1 CPU
- **Database**: 1GB хранилища, 90 дневное ограничение (спит после 15 мин неактивности)
- **Приложение засыпает** через 15 минут без запросов (пробуждается ~30 сек)

## Локальная разработка с PostgreSQL

```bash
# Создать .env файл
DEBUG=True
DATABASE_URL=postgresql://user:password@localhost:5432/eshop_db
SECRET_KEY=ваш-локальный-ключ
```

## Устранение проблем

### 500 Internal Server Error
1. Проверьте логи в Dashboard
2. Убедитесь, что выполнены миграции
3. Проверьте `ALLOWED_HOSTS`

### Database connection error
1. Убедитесь, что база данных создана
2. Проверьте переменную `DATABASE_URL`
3. Дождитесь полной инициализации базы данных (~2-3 минуты)

### Статические файлы не загружаются
1. Blueprint автоматически собирает статические файлы
2. Проверьте `STATIC_ROOT` в settings.py
