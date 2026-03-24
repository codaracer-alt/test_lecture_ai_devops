# CI/CD Pipeline Requirements

## Project: "inventory-api"

A REST API service built with Python (FastAPI), packaged as a Docker container.

### Build Requirements
- Python 3.11 base image
- Install dependencies from `requirements.txt`
- Run linting with `ruff`
- Run unit tests with `pytest` and generate coverage report
- Minimum test coverage: 80%

### Docker Requirements
- Build Docker image with tag based on git SHA and `latest`
- Image name: `inventory-api`
- Push to GitHub Container Registry (ghcr.io)

### Security Requirements
- Scan Docker image for vulnerabilities using Trivy
- Fail the pipeline if any CRITICAL vulnerabilities found
- Run SAST scan on the Python code

### Deployment Requirements
- Deploy to staging on push to `develop` branch
- Deploy to production on push to `main` branch (requires manual approval)
- Use Docker Compose for deployment (files already exist on target servers)

### Notifications
- Send Slack notification on pipeline failure
- Send Slack notification on successful production deployment

### Branch Rules
- Run linting and tests on all pull requests
- Block merge if tests fail
- Run full pipeline (build + push + deploy) only on `main` and `develop`
