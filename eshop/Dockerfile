# Multi-stage Dockerfile для E-Shop

# Stage 1: Builder
FROM python:3.11-slim as builder

# Установка системных зависимостей
RUN apt-get update && apt-get install -y \
    gcc \
    postgresql-client \
    libpq-dev \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Копирование и установка зависимостей
COPY requirements.txt .
RUN pip install --no-cache-dir --user -r requirements.txt

# Stage 2: Runtime
FROM python:3.11-slim

# Установка runtime зависимостей
RUN apt-get update && apt-get install -y \
    postgresql-client \
    libpq5 \
    && rm -rf /var/lib/apt/lists/*

# Создание пользователя без прав root
RUN useradd -m -u 1000 appuser

WORKDIR /app

# Копирование зависимостей из builder stage
COPY --from=builder /root/.local /root/.local
COPY --from=builder /app/requirements.txt .

# Установка переменной окружения для Python PATH
ENV PATH=/root/.local/bin:$PATH

# Копирование проекта
COPY . .

# Создание необходимых директорий
RUN mkdir -p logs media staticfiles && \
    chown -R appuser:appuser /app

# Переключение на пользователя без прав root
USER appuser

# Копирование entrypoint скрипта
COPY --chown=appuser:appuser entrypoint.sh /app/
RUN chmod +x /app/entrypoint.sh

# Открытие порта
EXPOSE 8000

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=40s --retries=3 \
    CMD python manage.py check || exit 1

# Команда запуска для продакшн с entrypoint
ENTRYPOINT ["/app/entrypoint.sh"]
CMD ["gunicorn", "--bind", "0.0.0.0:8000", "--workers", "4", "--threads", "2", "--timeout", "120", "--access-logfile", "-", "--error-logfile", "-", "eshop.wsgi:application"]