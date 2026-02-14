#!/bin/bash

# Ждем доступности базы данных (максимум 60 секунд)
echo "Waiting for database to be ready..."
for i in {1..30}; do
    python manage.py check --database default > /dev/null 2>&1
    if [ $? -eq 0 ]; then
        echo "Database is ready!"
        break
    fi
    echo "Database not ready yet... ($i/30)"
    sleep 2
done

# Выполняем миграции
echo "Running migrations..."
python manage.py migrate --noinput || {
    echo "Migration failed!"
    exit 1
}

echo "Migrations completed successfully!"

# Собираем статические файлы (если их нет)
if [ ! -d "staticfiles" ] || [ -z "$(ls -A staticfiles)" ]; then
    echo "Collecting static files..."
    python manage.py collectstatic --noinput --clear || echo "Static files collection failed (non-critical)"
fi

# Запускаем основное приложение
echo "Starting application..."
exec "$@"
