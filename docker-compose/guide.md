# Docker Compose Guide

---

## What is Docker Compose?

Docker Compose lets you define and manage **multiple containers as a single application** using one YAML file.

Instead of long `docker run` commands for each service, you describe everything in `docker-compose.yml` and bring it all up with:

```bash
docker compose up -d
```

---

## File Structure

```yaml
version: "3.9"

services:               # Define each container here
  web:
    ...
  db:
    ...

volumes:                # Declare named volumes
  my_volume:

networks:               # Declare custom networks (optional)
  my_network:
```

---

## Service Options (Full Reference)

```yaml
services:
  app:
    image: nginx:latest             # use a pre-built image
    build: .                        # OR build from Dockerfile
    build:
      context: ./app
      dockerfile: Dockerfile.prod

    container_name: my-app
    restart: always                 # always | on-failure | unless-stopped | no

    ports:
      - "3000:3000"                 # host:container
      - "8080:80"

    environment:
      - NODE_ENV=production
      - DB_HOST=db                  # use service name as hostname
    env_file:
      - .env

    volumes:
      - .:/app                      # bind mount
      - my_vol:/app/data            # named volume

    depends_on:
      - db                          # start db before app

    networks:
      - my_network

    command: npm run dev

volumes:
  my_vol:

networks:
  my_network:
```

---

## Minimal Working Example

```yaml
version: "3.9"

services:
  web:
    build: .
    ports:
      - "3000:3000"
    environment:
      - DATABASE_URL=postgres://admin:secret@db:5432/mydb
    depends_on:
      - db

  db:
    image: postgres:15
    restart: always
    environment:
      POSTGRES_USER: admin
      POSTGRES_PASSWORD: secret
      POSTGRES_DB: mydb
    volumes:
      - pg_data:/var/lib/postgresql/data

volumes:
  pg_data:
```

---

## How Containers Talk to Each Other

Every service name becomes its hostname on the shared network.

```yaml
services:
  web:
    environment:
      - REDIS_HOST=cache       # use service name, not localhost
  cache:
    image: redis
```

From `web`, Redis is reachable at `cache:6379`.

---

## Using a .env File

```
# .env  (add this to .gitignore!)
DB_USER=admin
DB_PASSWORD=supersecret
DB_NAME=myapp
```

```yaml
environment:
  - POSTGRES_USER=${DB_USER}
  - POSTGRES_PASSWORD=${DB_PASSWORD}
  - POSTGRES_DB=${DB_NAME}
```

---

## restart Policies

| Value | Behaviour |
|---|---|
| `no` | Never restart (default) |
| `always` | Always restart, even on clean exit |
| `on-failure` | Restart only if container exits with error |
| `unless-stopped` | Restart always, except if manually stopped |
