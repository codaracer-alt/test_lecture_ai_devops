# AI Workshops — GitHub Copilot for DevOps & Infrastructure

Hands-on workshop materials for learning to use **GitHub Copilot** on real-world DevOps, infrastructure, and CI/CD tasks. Designed for developers and platform engineers who want to accelerate their daily work with AI — while understanding where human judgment is still essential.

> **No cloud subscriptions required** — all scenarios run locally with Docker and Terraform.

---

## Structure

The workshop is organized into two progressive sessions:

### Training Scenarios (Generation Skills)

Guided exercises where participants generate code, transform scripts, and build automation from scratch.

| # | Scenario | Topic |
|---|----------|-------|
| 01 | Refactoring a Shell Script | Modernize a messy deploy script with error handling, logging, argument parsing |
| 02 | Converting Bash to Python | Cross-language conversion applying Python best practices (argparse, pathlib, logging) |
| 03 | Generating GitHub Actions Workflow | Build a complete CI/CD pipeline from a natural-language requirements spec |
| 04 | Terraform from Requirements | Generate Terraform configs with proper variables, outputs, and module structure |
| 05 | Kubernetes Resource Templates | Create K8s Deployments, Services, ConfigMaps, HPA, PDB from an app spec |
| 06 | Explaining Unfamiliar Code | Understand complex Terraform with dynamic blocks, for_each, and lifecycle rules |
| 07 | Generating Test Cases | Create a comprehensive pytest suite with parametrized tests and mocking |
| 08 | Comparing & Refining Approaches | Evaluate two Terraform approaches and produce a best-of-both solution |
| 09 | Dockerfile Optimization | Multi-stage builds, layer caching, security hardening, image size reduction |
| 10 | Debugging Broken CI Pipeline | Find and fix YAML syntax errors, action versions, and missing permissions |

### Production Scenarios (Review & Analysis Skills)

Simulations of real engineering work — reviewing existing code, finding bugs, documenting systems, and investigating incidents.

| # | Scenario | Topic |
|---|----------|-------|
| 01 | Reviewing IaC for Clarity & Risk | Security audits, hardcoded secrets, compliance gaps, operational readiness |
| 02 | Identifying Misconfigurations | Find 10+ subtle bugs that pass `terraform validate` but fail in production |
| 03 | Modernizing Pipeline Definitions | Audit deprecated patterns, prioritize fixes, phase modernization incrementally |
| 04 | Generating Operational Docs | Create architecture diagrams, runbooks, and onboarding guides from code |
| 05 | Legacy Logic & Root-Cause Analysis | Trace deployment scripts to understand SEV-1 incidents and map failure modes |

---

## Technologies Covered

- **Infrastructure as Code** — Terraform (HCL), Kubernetes manifests
- **Containers** — Docker, Docker Compose, multi-stage builds
- **CI/CD** — GitHub Actions workflows, pipeline debugging
- **Scripting** — Bash, Python
- **Practices** — Security auditing, performance optimization, test generation, documentation

---

## How to Use

Each scenario folder contains:

- **`PROMPT.md`** — Step-by-step prompts to guide the exercise
- **Source files** — Real code to work with (scripts, Terraform configs, Dockerfiles, YAML pipelines)

Open a scenario folder, read the `PROMPT.md`, and follow the prompts using GitHub Copilot in your editor.

---

## Key Principle

The training session teaches **generation skills** (writing from scratch), while the production session teaches **review skills** (improving what exists). Every scenario encourages critical thinking: *where does AI excel, and where does it need human verification?*
