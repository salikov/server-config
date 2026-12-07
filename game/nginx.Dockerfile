FROM nginx:alpine

# apache2-utils даёт утилиту htpasswd для генерации файла HTTP Basic Auth
RUN apk add --no-cache apache2-utils

# Шаблон конфига (подставляем только DOMAIN и AUTH_CONF, nginx-переменные не трогаем)
COPY nginx/default.conf.template /etc/nginx/templates-src/default.conf.template

# Скрипт инициализации: запускается базовым entrypoint'ом nginx ДО старта сервера
COPY nginx/40-http-auth.sh /docker-entrypoint.d/40-http-auth.sh
RUN chmod +x /docker-entrypoint.d/40-http-auth.sh
