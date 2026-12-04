# demo-nautobot

Private demo-kopie van [nautobot/nautobot-docker-compose](https://github.com/nautobot/nautobot-docker-compose)
(Nautobot 3.2.8). Upstream-history is behouden; de aanpassingen staan in de branch `demo`.
Poetry en invoke zijn voor de demo niet nodig: alles gaat met plain `docker compose`.

## Starten

```sh
./setup.sh          # eerste keer: maakt env-bestanden met secrets en start
docker compose stop # pauzeren (data blijft)
docker compose up -d
docker compose down -v  # alles weg, incl. data
```

- https://nautobot.nautobot.orb.local (OrbStack) of http://localhost:8080
- Login: `admin` / `admin` (demo, alleen op localhost)

## Verschillen met upstream

| Bestand | Waarom |
|---|---|
| `environments/docker-compose.demo.yml` | Zie hieronder |
| `.env.example` | Laadt alle compose-lagen via `COMPOSE_FILE`, zodat `docker compose` zonder invoke werkt |
| `setup.sh` | Maakt `.env`, `local.env`, `creds.env` (interne secrets willekeurig, admin/admin), start de stack |

In `docker-compose.demo.yml`:
- **Officieel image** `ghcr.io/nautobot/nautobot:3.2.8-py3.12` i.p.v. de eigen build. De upstream-Dockerfile
  kopieert site-packages over het basisimage heen; daardoor staan `charset_normalizer` 3.4.4 en 3.5.2 door elkaar
  en crasht Nautobot. Zonder plugins voegt de eigen build niets toe (config en jobs worden gemount).
- **PostgreSQL 17** i.p.v. 13: Nautobot 3 (Django 5) vereist PostgreSQL ≥ 14.
- **Echte healthcheck** op `/health/` i.p.v. `true` (die maskeerde de crash).
- Poort alleen op localhost; installatie-telemetrie uit (`local.env`).

`.env`, `local.env` en `creds.env` staan niet in git (upstream `.gitignore`).

## Upstream bijwerken

```sh
git fetch upstream && git rebase upstream/main
```
