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
