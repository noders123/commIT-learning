#!/bin/sh
# No set -e — errors are handled explicitly to avoid Docker crash-loop restarts

mkdir -p /etc/cloudflare
cat > /etc/cloudflare/cloudflare.ini <<EOF
dns_cloudflare_api_token = ${CLOUDFLARE_API_TOKEN}
EOF
chmod 600 /etc/cloudflare/cloudflare.ini

echo "[certbot] Requesting wildcard certificate for *.${DOMAIN} ..."

# Retry with backoff — failure sleeps 5 min before trying again rather than
# exiting and triggering a Docker restart loop
until certbot certonly \
  --dns-cloudflare \
  --dns-cloudflare-credentials /etc/cloudflare/cloudflare.ini \
  --dns-cloudflare-propagation-seconds 30 \
  --non-interactive \
  --agree-tos \
  --email "${ACME_EMAIL}" \
  --keep-until-expiring \
  --cert-name "${DOMAIN}" \
  -d "*.${DOMAIN}" \
  -d "${DOMAIN}"; do
    echo "[certbot] Failed — retrying in 5 minutes ..."
    sleep 300
done

echo "[certbot] Certificate ready. Entering renewal loop (checks every 12h) ..."

trap exit TERM INT
while :; do
  sleep 12h & wait $!
  certbot renew --quiet
done
