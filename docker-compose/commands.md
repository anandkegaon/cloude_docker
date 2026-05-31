# Docker Compose Commands

> All commands are run from the directory containing your `docker-compose.yml`.

---

## Start & Stop

```bash
docker compose up                      # start all services (foreground)
docker compose up -d                   # start in background
docker compose up --build              # rebuild images before starting
docker compose up --build -d           # rebuild + background

docker compose down                    # stop and remove containers + networks
docker compose down -v                 # also remove volumes (WARNING: deletes DB data!)
docker compose down --rmi all          # also remove images

docker compose stop                    # stop containers (keep them)
docker compose start                   # start stopped containers
docker compose restart                 # restart all services
docker compose restart web             # restart a single service
```

---

## Build

```bash
docker compose build                   # build/rebuild all images
docker compose build web               # rebuild only "web"
docker compose build --no-cache        # rebuild without cache
```

---

## Status & Logs

```bash
docker compose ps                      # list running services
docker compose ps -a                   # include stopped services

docker compose logs                    # logs from all services
docker compose logs -f                 # follow logs in real time
docker compose logs web                # logs from a specific service
docker compose logs -f web             # follow a specific service
docker compose logs --tail 50          # last 50 lines
```

---

## Run Commands Inside Services

```bash
docker compose exec web bash           # shell in running container
docker compose exec web sh             # use sh if bash not available
docker compose exec db psql -U admin   # open psql in running db

docker compose run --rm web npm test   # run in a fresh container, remove after
```

---

## Config & Cleanup

```bash
docker compose config                  # validate and view merged config
docker compose pull                    # pull latest images

docker compose rm                      # remove stopped containers
docker compose down --volumes --rmi all --remove-orphans   # full cleanup
```

---

## Quick Reference

```
up -d            →  start everything in background
down             →  stop + remove containers
down -v          →  stop + remove containers + volumes
logs -f          →  follow all logs
exec web bash    →  shell into web container
build --no-cache →  force full rebuild
ps               →  see service status
```
