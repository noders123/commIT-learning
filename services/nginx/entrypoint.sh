#!/bin/sh
set -e

CERT_PATH="/etc/letsencrypt/live/${DOMAIN}/fullchain.pem"

echo "[nginx] Waiting for certificate at ${CERT_PATH} ..."
until [ -f "${CERT_PATH}" ]; do
  sleep 5
done
echo "[nginx] Certificate found. Starting nginx ..."

# Substitute only ${DOMAIN} — leaves all nginx $variables untouched
envsubst '${DOMAIN}' \
  < /etc/nginx/templates/default.conf.template \
  > /etc/nginx/conf.d/default.conf

# Reload every 24h so nginx picks up renewed certs without a restart
nginx -g 'daemon off;' &
NGINX_PID=$!

while sleep 24h; do
  echo "[nginx] Reloading to pick up any renewed certificates ..."
  nginx -s reload
done &

wait ${NGINX_PID}
