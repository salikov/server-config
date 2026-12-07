#!/bin/sh
set -eu

: "${DOMAIN:=localhost}"
: "${HTTP_AUTH_ENABLED:=false}"
: "${HTTP_AUTH_USER:=admin}"
: "${HTTP_AUTH_PASSWORD:=admin}"

# Готовим блок авторизации (или пустую строку)
AUTH_CONF=""
if [ "$HTTP_AUTH_ENABLED" = "true" ]; then
    htpasswd -bc /etc/nginx/.htpasswd "$HTTP_AUTH_USER" "$HTTP_AUTH_PASSWORD" >/dev/null
    AUTH_CONF='auth_basic "Restricted Access"; auth_basic_user_file /etc/nginx/.htpasswd;'
    echo "[init] HTTP Basic Auth: ON (user: $HTTP_AUTH_USER)"
else
    rm -f /etc/nginx/.htpasswd
    echo "[init] HTTP Basic Auth: OFF"
fi

# Подставляем только наши переменные, nginx-переменные ($uri, $document_root и т.д.) не трогаем
export DOMAIN AUTH_CONF
envsubst '$DOMAIN $AUTH_CONF' \
    < /etc/nginx/templates-src/default.conf.template \
    > /etc/nginx/conf.d/default.conf

echo "[init] nginx config generated for domain: $DOMAIN"
