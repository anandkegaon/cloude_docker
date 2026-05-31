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
