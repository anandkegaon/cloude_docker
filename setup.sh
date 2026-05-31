#!/bin/bash

echo "🐳 Setting up Docker docs structure..."

# Create folders
mkdir -p docker
mkdir -p docker-compose
mkdir -p examples/node-mongo
mkdir -p examples/python-postgres

echo "📁 Folders created."

# ─────────────────────────────────────────
# README.md
# ─────────────────────────────────────────
cat > README.md << 'EOF'
# 🐳 Docker & Docker Compose Notes

A structured reference I keep for myself. Clear, simple, no fluff.

---

## 📂 Structure

```
docker-docs/
├── README.md                        ← you are here
│
├── docker/
│   ├── concepts.md                  ← core concepts (image, container, volume…)
│   ├── dockerfile-guide.md          ← how to write a Dockerfile
│   └── commands.md                  ← all docker CLI commands
│
├── docker-compose/
│   ├── guide.md                     ← what is Compose + YAML reference
│   └── commands.md                  ← all docker compose CLI commands
│
└── examples/
    ├── node-mongo/                  ← Node.js + MongoDB sample
    │   ├── Dockerfile
    │   └── docker-compose.yml
    └── python-postgres/             ← Python Flask + PostgreSQL sample
        ├── Dockerfile
        └── docker-compose.yml
```

---

## 🚀 Quick Start

```bash
# Build and run a single container
docker build -t my-app .
docker run -d -p 3000:3000 my-app

# Start a multi-container app with Compose
docker compose up -d

# Stop everything
docker compose down
```

---

## 📖 Contents

| File | What's inside |
|---|---|
| [docker/concepts.md](docker/concepts.md) | Image, Container, Volume, Network explained simply |
| [docker/dockerfile-guide.md](docker/dockerfile-guide.md) | Dockerfile syntax with annotated examples |
| [docker/commands.md](docker/commands.md) | Every `docker` command you'll actually use |
| [docker-compose/guide.md](docker-compose/guide.md) | What Compose is + full YAML field reference |
| [docker-compose/commands.md](docker-compose/commands.md) | Every `docker compose` command with examples |
| [examples/node-mongo/](examples/node-mongo/) | Node.js app + MongoDB starter |
| [examples/python-postgres/](examples/python-postgres/) | Flask app + PostgreSQL starter |
EOF

# ─────────────────────────────────────────
# docker/concepts.md
# ─────────────────────────────────────────
cat > docker/concepts.md << 'EOF'
# Docker — Core Concepts

> Understanding these 6 terms covers 90% of what you need to work with Docker.

---

## Image

A read-only blueprint of your application. It contains your code, runtime, libraries, and config — everything needed to run.

- Built from a `Dockerfile`
- Stored locally or on Docker Hub
- Does not change once built (immutable)

```bash
docker build -t my-app .    # creates an image named "my-app"
docker images               # list all local images
docker pull nginx           # download an image from Docker Hub
```

---

## Container

A running instance of an image. Think of an image as a class and a container as an object.

- Isolated from the host and other containers
- Can be started, stopped, restarted, removed
- Any changes inside a container are lost when it's removed (unless using volumes)

```bash
docker run nginx            # start a container from the nginx image
docker ps                   # list running containers
docker stop <name>          # stop a container
```

---

## Dockerfile

A plain text file with instructions for building an image, step by step. Docker reads it top to bottom.

```dockerfile
FROM node:20-alpine      # base image
WORKDIR /app             # working directory inside container
COPY . .                 # copy files from host into container
RUN npm install          # run a command during build
EXPOSE 3000              # document which port the app uses
CMD ["node", "server.js"] # default command when container starts
```

---

## Volume

Persistent storage that survives container restarts and removal. Without volumes, all data inside a container is lost when it stops.

Two types:

| Type | Syntax | Use when |
|---|---|---|
| Named volume | `my-data:/app/data` | databases, persistent app data |
| Bind mount | `./local:/app/data` | local development, live reload |

```bash
docker run -v my-data:/app/data my-app     # named volume
docker run -v $(pwd):/app my-app           # bind mount (current dir)
docker volume ls                           # list volumes
```

---

## Network

A virtual network that lets containers communicate with each other by name.

When you use Docker Compose, all services are automatically on the same network — so `web` can reach `db` just by using the hostname `db`.

```bash
docker network ls                          # list networks
docker network inspect bridge              # inspect default network
```

---

## Port Mapping

Connects a port on your host machine to a port inside the container. Format is `host_port:container_port`.

```bash
docker run -p 8080:80 nginx
# your machine:8080  →  container:80
# open http://localhost:8080 in browser
```

Without `-p`, the container's port is only accessible internally — not from your browser.

---

## Summary Table

| Term | One-line definition |
|---|---|
| Image | Snapshot/blueprint of your app. Read-only. |
| Container | A running instance of an image. |
| Dockerfile | Instructions to build an image. |
| Volume | Persistent storage outside the container. |
| Network | Virtual network for container communication. |
| Port mapping | Exposes a container port to your host machine. |
EOF

# ─────────────────────────────────────────
# docker/dockerfile-guide.md
# ─────────────────────────────────────────
cat > docker/dockerfile-guide.md << 'EOF'
# Dockerfile Guide

---

## Basic Structure

Every Dockerfile is a list of instructions. Docker runs them top to bottom, and each instruction creates a **layer** (which gets cached).

```dockerfile
# 1. Start from a base image
FROM node:20-alpine

# 2. Set the working directory inside the container
WORKDIR /app

# 3. Copy dependency files FIRST (for better caching)
COPY package*.json ./

# 4. Install dependencies
RUN npm install

# 5. Copy the rest of the source code
COPY . .

# 6. Document which port the app listens on
EXPOSE 3000

# 7. Default command when the container starts
CMD ["node", "server.js"]
```

---

## Common Instructions

| Instruction | What it does | Example |
|---|---|---|
| `FROM` | Sets the base image | `FROM python:3.12-slim` |
| `WORKDIR` | Sets working directory (creates it if missing) | `WORKDIR /app` |
| `COPY` | Copies files from host into image | `COPY . .` |
| `ADD` | Like COPY but can also unzip tarballs and fetch URLs | `ADD app.tar.gz /app` |
| `RUN` | Runs a command during build (becomes a layer) | `RUN npm install` |
| `CMD` | Default command when container starts (overridable) | `CMD ["node", "app.js"]` |
| `ENTRYPOINT` | Fixed command (CMD becomes arguments to it) | `ENTRYPOINT ["python"]` |
| `EXPOSE` | Documents the port (does NOT publish it) | `EXPOSE 8080` |
| `ENV` | Sets environment variables | `ENV NODE_ENV=production` |
| `ARG` | Build-time variable (not available at runtime) | `ARG VERSION=1.0` |
| `VOLUME` | Declares a mount point for persistent data | `VOLUME /data` |

---

## CMD vs ENTRYPOINT

```dockerfile
# CMD only — easy to override at runtime
CMD ["node", "server.js"]
docker run my-app node other.js   # overrides CMD

# ENTRYPOINT + CMD — ENTRYPOINT is fixed, CMD is the default argument
ENTRYPOINT ["node"]
CMD ["server.js"]
docker run my-app other.js        # runs: node other.js
```

Use `ENTRYPOINT` when the container IS the command (e.g. a CLI tool). Use `CMD` for flexible app servers.

---

## Build and Run

```bash
# Build
docker build -t my-app .             # build, tag as "my-app"
docker build -t my-app:v1.0 .        # with version tag
docker build -f Dockerfile.prod .    # use a different Dockerfile

# Run
docker run my-app                    # foreground
docker run -d my-app                 # detached (background)
docker run -d -p 3000:3000 my-app    # with port mapping
docker run -d --name web my-app      # with a custom name
docker run -d -e PORT=4000 my-app    # pass environment variable
```

---

## .dockerignore

Always create this file alongside your Dockerfile. It tells Docker what NOT to copy into the image.

```
# .dockerignore
node_modules
.git
.env
*.log
dist
coverage
.DS_Store
```

---

## Tips

**Copy package.json before source code** — Docker caches each layer. Separating dependency install from source copy means installs only re-run when dependencies actually change.

```dockerfile
# Good — npm install is cached unless package.json changes
COPY package*.json ./
RUN npm install
COPY . .
```

**Use slim/alpine base images to keep image size down.**
```dockerfile
FROM node:20-alpine      # ~50MB vs node:20 at ~1GB
```

**Combine RUN commands to reduce layers.**
```dockerfile
RUN apt-get update && apt-get install -y curl && rm -rf /var/lib/apt/lists/*
```

**Never store secrets in the Dockerfile.** Use environment variables or a `.env` file with Compose.
EOF

# ─────────────────────────────────────────
# docker/commands.md
# ─────────────────────────────────────────
cat > docker/commands.md << 'EOF'
# Docker Commands

---

## Images

```bash
docker build -t my-app .               # build image from Dockerfile in current dir
docker build -t my-app:v1.0 .          # build with version tag
docker images                          # list all local images
docker pull nginx                      # download image from Docker Hub
docker rmi my-app                      # remove an image
docker image prune                     # remove all dangling (untagged) images
```

---

## Containers

```bash
# Run
docker run nginx                              # run in foreground
docker run -d nginx                           # run in background (detached)
docker run -d -p 8080:80 nginx                # map host:container port
docker run -d --name my-nginx nginx           # give it a custom name
docker run -d -e KEY=value nginx              # set environment variable
docker run -d -v my-vol:/data nginx           # mount a named volume
docker run -d -v $(pwd):/app nginx            # bind mount current directory
docker run --rm nginx                         # auto-remove when it stops

# List
docker ps                                     # running containers
docker ps -a                                  # all containers (including stopped)

# Control
docker stop my-nginx                          # gracefully stop
docker start my-nginx                         # start a stopped container
docker restart my-nginx                       # restart
docker rm my-nginx                            # remove stopped container
docker rm -f my-nginx                         # force remove (even if running)
docker container prune                        # remove ALL stopped containers
```

---

## Debug & Inspect

```bash
docker logs my-nginx                          # print container logs
docker logs -f my-nginx                       # follow logs in real time
docker logs --tail 100 my-nginx               # last 100 lines

docker exec -it my-nginx bash                 # open bash shell in container
docker exec -it my-nginx sh                   # use sh if bash not available
docker exec my-nginx ls /app                  # run a single command

docker inspect my-nginx                       # full JSON details
docker stats                                  # live CPU/memory for all containers
docker top my-nginx                           # processes running inside container
docker port my-nginx                          # show port mappings
```

---

## Volumes

```bash
docker volume create my-vol                   # create a named volume
docker volume ls                              # list volumes
docker volume inspect my-vol                  # details about a volume
docker volume rm my-vol                       # remove a volume
docker volume prune                           # remove all unused volumes
```

---

## Cleanup

```bash
docker system prune                           # remove stopped containers, unused images & networks
docker system prune -a                        # also remove all unused images
docker system prune --volumes                 # also remove unused volumes
docker system df                              # show disk usage
```

---

## Quick Reference

```
build     →  docker build -t name .
run       →  docker run -d -p host:cont name
list      →  docker ps / docker ps -a
logs      →  docker logs -f name
shell     →  docker exec -it name bash
stop      →  docker stop name
remove    →  docker rm name
cleanup   →  docker system prune -a
```
EOF

# ─────────────────────────────────────────
# docker-compose/guide.md
# ─────────────────────────────────────────
cat > docker-compose/guide.md << 'EOF'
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
EOF

# ─────────────────────────────────────────
# docker-compose/commands.md
# ─────────────────────────────────────────
cat > docker-compose/commands.md << 'EOF'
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
EOF

# ─────────────────────────────────────────
# examples/node-mongo/Dockerfile
# ─────────────────────────────────────────
cat > examples/node-mongo/Dockerfile << 'EOF'
FROM node:20-alpine

WORKDIR /app

# Install dependencies first (better layer caching)
COPY package*.json ./
RUN npm install

# Copy source code
COPY . .

EXPOSE 4000

CMD ["node", "server.js"]
EOF

# ─────────────────────────────────────────
# examples/node-mongo/docker-compose.yml
# ─────────────────────────────────────────
cat > examples/node-mongo/docker-compose.yml << 'EOF'
version: "3.9"

services:

  app:
    build: .
    container_name: node-app
    ports:
      - "4000:4000"
    environment:
      - MONGO_URI=mongodb://mongo:27017/mydb
      - NODE_ENV=development
    depends_on:
      - mongo
    volumes:
      - .:/app
    restart: on-failure

  mongo:
    image: mongo:7
    container_name: mongo-db
    restart: always
    ports:
      - "27017:27017"
    volumes:
      - mongo_data:/data/db

volumes:
  mongo_data:

# Usage:
#   docker compose up --build -d        → start app + MongoDB
#   docker compose logs -f app          → watch app logs
#   docker compose exec mongo mongosh   → open MongoDB shell
#   docker compose down                 → stop everything
#   docker compose down -v              → stop + delete DB data
EOF

# ─────────────────────────────────────────
# examples/python-postgres/Dockerfile
# ─────────────────────────────────────────
cat > examples/python-postgres/Dockerfile << 'EOF'
FROM python:3.12-slim

WORKDIR /app

# Install dependencies first (better layer caching)
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy source code
COPY . .

EXPOSE 5000

CMD ["python", "app.py"]
EOF

# ─────────────────────────────────────────
# examples/python-postgres/docker-compose.yml
# ─────────────────────────────────────────
cat > examples/python-postgres/docker-compose.yml << 'EOF'
version: "3.9"

services:

  web:
    build: .
    container_name: flask-app
    ports:
      - "5000:5000"
    environment:
      - DATABASE_URL=postgresql://admin:secret@db:5432/mydb
      - FLASK_ENV=development
    depends_on:
      - db
    volumes:
      - .:/app
    restart: on-failure

  db:
    image: postgres:15
    container_name: postgres-db
    restart: always
    environment:
      POSTGRES_USER: admin
      POSTGRES_PASSWORD: secret
      POSTGRES_DB: mydb
    ports:
      - "5432:5432"
    volumes:
      - pg_data:/var/lib/postgresql/data

volumes:
  pg_data:

# Usage:
#   docker compose up --build -d                    → start Flask + PostgreSQL
#   docker compose logs -f web                      → watch app logs
#   docker compose exec db psql -U admin -d mydb    → open psql shell
#   docker compose down                             → stop everything
#   docker compose down -v                          → stop + delete DB data
EOF

echo ""
echo "✅ Done! Here's what was created:"
echo ""
find . -not -path './.git/*' | sort | sed 's|[^/]*/|  |g'
echo ""
echo "👉 Next steps:"
echo "   git add ."
echo "   git commit -m 'Add Docker and Docker Compose documentation'"
echo "   git push"
