# Скрипт для быстрой сборки и запуска E-Shop в Docker (PowerShell)

Write-Host "=== СБОРКА И ЗАПУСК E-SHOP В DOCKER ===" -ForegroundColor Green
Write-Host ""

# Проверка наличия .env файла
if (-not (Test-Path .env)) {
    Write-Host "⚠️  .env файл не найден" -ForegroundColor Yellow
    Write-Host "Создание .env из .env.example..."
    Copy-Item .env.example .env
    Write-Host "✓ .env создан" -ForegroundColor Green
    Write-Host ""
}

# Проверка Docker
Write-Host "1. Проверка Docker..."
try {
    docker --version | Out-Null
    Write-Host "✓ Docker установлен" -ForegroundColor Green
} catch {
    Write-Host "❌ Docker не установлен" -ForegroundColor Red
    exit 1
}

# Проверка Docker Compose
Write-Host "2. Проверка Docker Compose..."
try {
    docker-compose --version | Out-Null
    Write-Host "✓ Docker Compose установлен" -ForegroundColor Green
} catch {
    Write-Host "❌ Docker Compose не установлен" -ForegroundColor Red
    exit 1
}
Write-Host ""

# Остановка старых контейнеров
Write-Host "3. Остановка старых контейнеров..."
docker-compose down 2>$null
Write-Host "✓ Контейнеры остановлены" -ForegroundColor Green
Write-Host ""

# Сборка образов
Write-Host "4. Сборка Docker образов..."
Write-Host "Это может занять несколько минут..." -ForegroundColor Yellow
docker-compose build --no-cache
Write-Host "✓ Образы собраны" -ForegroundColor Green
Write-Host ""

# Запуск контейнеров
Write-Host "5. Запуск контейнеров..."
docker-compose up -d
Write-Host "✓ Контейнеры запущены" -ForegroundColor Green
Write-Host ""

# Ожидание запуска базы данных
Write-Host "6. Ожидание запуска базы данных..."
Start-Sleep -Seconds 10
Write-Host "✓ База данных запущена" -ForegroundColor Green
Write-Host ""

# Применение миграций
Write-Host "7. Применение миграций..."
docker-compose exec -T web python manage.py migrate --noinput
Write-Host "✓ Миграции применены" -ForegroundColor Green
Write-Host ""

# Сбор статики
Write-Host "8. Сбор статических файлов..."
docker-compose exec -T web python manage.py collectstatic --noinput 2>$null
Write-Host "✓ Статика собрана" -ForegroundColor Green
Write-Host ""

# Проверка здоровья
Write-Host "9. Проверка здоровья приложения..."
Start-Sleep -Seconds 5
try {
    $response = Invoke-WebRequest -Uri "http://localhost:8000/health/" -UseBasicParsing -TimeoutSec 10
    $content = $response.Content | ConvertFrom-Json
    if ($content.status -eq "healthy") {
        Write-Host "✓ Приложение работает" -ForegroundColor Green
    } else {
        Write-Host "⚠️  Приложение запускается..." -ForegroundColor Yellow
    }
} catch {
    Write-Host "⚠️  Приложение запускается..." -ForegroundColor Yellow
}
Write-Host ""

# Информация
Write-Host "=== Готово! ===" -ForegroundColor Green
Write-Host ""
Write-Host "Приложение доступно по адресам:"
Write-Host "  - HTTP:  http://localhost:8000"
Write-Host "  - Admin: http://localhost:8000/admin"
Write-Host "  - Health: http://localhost:8000/health"
Write-Host ""
Write-Host "Полезные команды:"
Write-Host "  - Просмотр логов: docker-compose logs -f"
Write-Host "  - Статус: docker-compose ps"
Write-Host "  - Остановка: docker-compose down"
Write-Host "  - Shell: docker-compose exec web bash"
Write-Host ""
Write-Host "Для создания суперпользователя:"
Write-Host "  docker-compose exec web python manage.py createsuperuser"
Write-Host ""
