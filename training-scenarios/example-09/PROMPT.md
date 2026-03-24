# Example 09 – Dockerfile Optimization

## Objective
Use GitHub Copilot to analyze and optimize a poorly written Dockerfile that has multiple anti-patterns, security issues, and efficiency problems.

## Context
The `Dockerfile` in this example packages a Python application with Nginx in a single container. It has numerous issues:

- Uses `ubuntu:22.04` instead of a slim/alpine base
- Installs unnecessary packages (vim, htop, git, build tools)
- Runs as root
- Hardcoded secrets in ENV directives (AWS keys, database passwords, secret key)
- All services in one container (violates single-process principle)
- No multi-stage build
- No `.dockerignore`
- Dev dependencies included in production image
- All ports exposed unnecessarily
- No health check defined
- COPY . before pip install (breaks layer caching)

## Prompts to Use with Copilot

### Prompt 1 – Security Audit
```
Review this Dockerfile for security vulnerabilities. List every security issue you find, rated by severity (CRITICAL, HIGH, MEDIUM, LOW). For each issue, explain the risk and provide the fix.
```

### Prompt 2 – Optimization for Size and Speed
```
Optimize this Dockerfile for:
1. Smaller image size (current approach produces a ~1.5GB image)
2. Faster builds (better layer caching)
3. Faster rebuilds when only Python code changes

Specific optimizations to apply:
- Use multi-stage build
- Switch to python:3.11-slim as base
- Separate the Nginx into its own container (generate a docker-compose.yml)
- Copy requirements.txt before copying application code
- Remove dev dependencies from production image
- Generate a .dockerignore file
```

### Prompt 3 – Split into Microservices
```
Refactor this single Dockerfile into a proper multi-container setup:
1. Dockerfile.api - for the Flask/Gunicorn API
2. Dockerfile.worker - for the Celery worker
3. nginx/Dockerfile - for Nginx reverse proxy
4. docker-compose.yml - to orchestrate all services

Each Dockerfile should:
- Use multi-stage builds
- Run as non-root user
- Have a HEALTHCHECK instruction
- Use minimal base images
- Not contain any secrets
```

### Prompt 4 – Build and Verify
```
After optimization, help me verify the improvements:
1. What commands should I run to compare image sizes?
2. How can I scan the new image for vulnerabilities?
3. How can I verify no secrets are leaked in the image layers?
4. Generate a build script that builds all images and reports sizes.
```

## Hands-On Validation
Participants can actually build and compare:
```bash
# Build the original (bad) image
docker build -t myapp:original -f Dockerfile .

# Check size
docker images myapp:original

# After optimization, build and compare
docker build -t myapp:optimized -f Dockerfile.api .
docker images | grep myapp
```

## What to Observe
- Does Copilot catch ALL the security issues, especially the hardcoded AWS keys?
- Does it recommend multi-stage builds?
- Does it suggest separating into multiple containers?
- Does it create a `.dockerignore`?
- Does the optimized version actually build with `docker build`?
- How much smaller is the optimized image?
- Does it add a non-root USER instruction?
- Does it add HEALTHCHECK?

## Expected Size Comparison
| Image | Estimated Size |
|-------|---------------|
| Original (ubuntu + everything) | ~1.5 GB |
| Optimized API (python:3.11-slim) | ~200-300 MB |
| Optimized Worker | ~200-300 MB |
| Nginx | ~30 MB |
