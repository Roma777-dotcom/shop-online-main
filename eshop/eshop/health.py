"""
Health check endpoint для мониторинга состояния сервиса
"""
from django.http import JsonResponse
from django.db import connection
from django.core.cache import cache


def health_check(request):
    """
    Проверяет здоровье приложения:
    - База данных доступна
    - Кэш доступен
    """
    checks = {
        'status': 'healthy',
        'checks': {}
    }

    # Проверка базы данных
    try:
        with connection.cursor() as cursor:
            cursor.execute('SELECT 1')
            checks['checks']['database'] = 'ok'
    except Exception as e:
        checks['status'] = 'unhealthy'
        checks['checks']['database'] = f'error: {str(e)}'

    # Проверка кэша (если настроен)
    try:
        cache.set('health_check', 'ok', 10)
        cache.get('health_check')
        checks['checks']['cache'] = 'ok'
    except Exception as e:
        checks['checks']['cache'] = f'error: {str(e)}'

    status_code = 200 if checks['status'] == 'healthy' else 503
    return JsonResponse(checks, status=status_code)
