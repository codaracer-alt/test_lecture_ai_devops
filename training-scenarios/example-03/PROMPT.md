# Example 03 – Generating a GitHub Actions Workflow

## Objective
Use GitHub Copilot to generate a complete, production-quality GitHub Actions CI/CD workflow from a requirements document.

## Context
The file `requirements.md` describes a CI/CD pipeline for a Python FastAPI application packaged with Docker. There is no existing workflow — Copilot must generate it from scratch.

## Prompts to Use with Copilot

### Prompt 1 – Generate the Workflow
```
Based on the requirements in requirements.md, generate a complete GitHub Actions workflow file (.github/workflows/ci-cd.yml).

The workflow should:
- Implement all build, test, security, and deployment requirements
- Use appropriate GitHub Actions (official where possible)
- Include proper job dependencies and conditions
- Use GitHub environments for staging and production
- Store secrets references for GHCR token and Slack webhook
```

### Prompt 2 – Add Caching and Optimization
```
Optimize the generated workflow:
1. Add pip dependency caching
2. Add Docker layer caching
3. Use a matrix strategy for testing against Python 3.11 and 3.12
4. Add concurrency groups to cancel redundant runs
5. Add job-level timeouts
```

### Prompt 3 – Add Reusable Workflow
```
Extract the Docker build-and-push steps into a reusable workflow (callable workflow).
Create two files:
1. .github/workflows/docker-build.yml (reusable)
2. .github/workflows/ci-cd.yml (caller, updated to use the reusable workflow)
```

## What to Observe
- Does Copilot generate correct YAML syntax?
- Are `on:` triggers properly configured for branches?
- Does it use `needs:` for job dependencies?
- Does it include the manual approval step for production?
- Are secrets referenced correctly (`${{ secrets.XXX }}`)?
- Does it add proper `permissions:` for GHCR access?
- How does it handle the Trivy scanning step?

## Expected Workflow Structure
```
on:
  push: [main, develop]
  pull_request: [main, develop]

jobs:
  lint-and-test:
  build-and-push:
    needs: lint-and-test
  security-scan:
    needs: build-and-push
  deploy-staging:
    needs: security-scan
    if: github.ref == 'refs/heads/develop'
  deploy-production:
    needs: security-scan
    if: github.ref == 'refs/heads/main'
    environment: production  # manual approval
  notify:
    needs: [deploy-staging, deploy-production]
    if: always()
```
