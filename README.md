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
