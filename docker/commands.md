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
