# Task 1 - Docker 🐳

A small Python Flask API + PostgreSQL + Redis stack, packaged with a multi-stage Dockerfile and Docker Compose.

## What I did
- **Multi-stage build**: stage 1 installs packages, stage 2 copies only what is needed. Build tools stay behind, so the image is much smaller.
- **Alpine Linux** as the base image (tiny).
- **Non-root user**: the app runs as user `app`, not `root`.
- **`.dockerignore`**: keeps secrets and junk out of the image.
- **Layer caching**: `requirements.txt` is copied first, so rebuilds are fast.
- **Health checks** on the API, PostgreSQL and Redis.
- **Docker Compose** with a private network, saved volumes and passwords from `.env`.

## Run it (from inside `task1-docker/`)
```bash
cp .env.example .env            # then open .env and change the password
docker compose -f docker-compose.prod.yml up -d --build
docker compose -f docker-compose.prod.yml ps     # all should say "healthy"
curl localhost:8000/visit        # run it a few times and watch the numbers go up
```

## Check the size saving and security
```bash
./scripts/compare-size.sh   # normal build vs my multi-stage build
./scripts/scan.sh           # Trivy scan for HIGH/CRITICAL problems
```

## Stop it
```bash
docker compose -f docker-compose.prod.yml down      # keeps your data
docker compose -f docker-compose.prod.yml down -v   # also deletes saved data
```

## My results
| Check | Result |
|-------|--------|
| Normal image size | 1582 MB |
| My optimized image size | 106 MB |
| Size saved | 93 % (goal: more than 70%) |
| Trivy HIGH/CRITICAL issues | 0 HIGH/CRITICAL (checked by GitHub Actions) |

## Run the tests without Docker
```bash
cd app
pip install -r requirements-dev.txt
python -m pytest -q
```
