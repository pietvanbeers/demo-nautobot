#!/usr/bin/env bash
# Demo-setup: maakt .env + environments/{local,creds}.env (eenmalig, interne secrets willekeurig),
# start de stack. Nautobot maakt zelf user admin/admin aan (NAUTOBOT_CREATE_SUPERUSER).
set -euo pipefail
cd "$(dirname "$0")"
rnd() { openssl rand -hex "${1:-16}"; }

[[ -f .env ]] || { cp .env.example .env; echo ".env aangemaakt"; }

if [[ ! -f environments/local.env ]]; then
  { cat environments/local.example.env
    echo; echo "# demo: geen installatie-telemetrie"
    echo "NAUTOBOT_INSTALLATION_METRICS_ENABLED=False"; } > environments/local.env
  echo "environments/local.env aangemaakt"
fi

if [[ ! -f environments/creds.env ]]; then
  sed -e "s/^NAUTOBOT_CREATE_SUPERUSER=.*/NAUTOBOT_CREATE_SUPERUSER=true/" \
      -e "s/^NAUTOBOT_DB_PASSWORD=.*/NAUTOBOT_DB_PASSWORD=$(rnd)/" \
      -e "s/^NAUTOBOT_REDIS_PASSWORD=.*/NAUTOBOT_REDIS_PASSWORD=$(rnd)/" \
      -e "s/^NAUTOBOT_SECRET_KEY=.*/NAUTOBOT_SECRET_KEY=$(rnd 32)/" \
      -e "s/^NAUTOBOT_SUPERUSER_EMAIL=.*/NAUTOBOT_SUPERUSER_EMAIL=admin@example.invalid/" \
      -e "s/^NAUTOBOT_SUPERUSER_PASSWORD=.*/NAUTOBOT_SUPERUSER_PASSWORD=admin/" \
      -e "s/^NAUTOBOT_SUPERUSER_API_TOKEN=.*/NAUTOBOT_SUPERUSER_API_TOKEN=$(rnd 20)/" \
      environments/creds.example.env > environments/creds.env
  echo "environments/creds.env aangemaakt"
fi
chmod 600 .env environments/local.env environments/creds.env

docker compose up -d --wait --wait-timeout 600
echo "Nautobot: https://nautobot.nautobot.orb.local  of  http://localhost:8080  (admin / admin)"
echo "API-token: zie NAUTOBOT_SUPERUSER_API_TOKEN in environments/creds.env"
