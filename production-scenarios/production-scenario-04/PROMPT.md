# Production Scenario 04 – Generating Operational Documentation and Onboarding Material

## Objective

Your team runs a containerized platform stack defined entirely in Terraform. There are **zero
documents** — no runbook, no onboarding guide, no architecture diagram, no troubleshooting
guide. A new team member joins next week, and an ops team needs a runbook by Friday.

Use AI to **generate production-quality documentation from existing infrastructure code**.

---

## Context

Open the files `platform.tf` and `docker-compose.override.yml` in this folder.

This infrastructure runs:
- A reverse proxy (Traefik) with dynamic service discovery
- A Python API with two worker processes
- PostgreSQL with automated backups via a sidecar container
- Redis for caching and session storage
- A log aggregation stack (Loki + Grafana)
- A cron-based cleanup job

The code is well-structured but completely undocumented. There are locals, dynamic blocks,
templatefile usage, and non-obvious operational patterns embedded in the configuration.

---

## Prompt 1 – Generate Architecture Overview

```text
Analyze the files platform.tf and docker-compose.override.yml.

Generate a comprehensive **Architecture Overview Document** in Markdown that includes:

1. **System overview** — what this platform does, described for a non-expert
2. **Component inventory** — every service, its role, its image, its ports
3. **Network topology** — how services communicate, which networks they're on
4. **Data flow** — how a request flows from user to database and back
5. **Persistent storage** — what data is stored where, what survives restarts
6. **External dependencies** — what this system expects from the host environment

Format this as a README.md that could live in the repository root.
Include a text-based architecture diagram (using ASCII art or Mermaid syntax).
```

### What to observe
- Does AI correctly infer the architecture from code?
- Is the diagram accurate?
- Does it identify non-obvious relationships (e.g., Traefik service discovery via labels)?
- Is the language accessible to a new team member?

---

## Prompt 2 – Generate Operations Runbook

```text
Based on platform.tf and docker-compose.override.yml, generate an **Operations Runbook**
covering:

1. **Startup procedure** — correct order to bring up the stack
2. **Shutdown procedure** — graceful shutdown steps
3. **Health verification** — how to check each service is healthy
4. **Common failure scenarios and recovery steps:**
   - Database container won't start
   - API returns 502 errors
   - Disk space running low
   - Backup job failed
   - Grafana shows no data
5. **Log locations** — where to find logs for each service
6. **Backup and restore** — how backups work, how to restore
7. **Scaling** — how to scale the API workers
8. **Emergency contacts** — placeholder section

For each procedure, provide exact commands (docker and terraform).
Format as a runbook that an on-call engineer could follow at 3 AM.
```

### What to observe
- Are the procedures accurate based on the actual configuration?
- Are commands correct and copy-pasteable?
- Does AI infer the backup mechanism from the sidecar pattern?
- Is the runbook structured for emergency use (clear, numbered steps)?

---

## Prompt 3 – Generate New Team Member Onboarding Guide

```text
Create a **Developer Onboarding Guide** for a new team member who will work on this platform.

The guide should cover:
1. **Prerequisites** — what tools they need installed (terraform, docker)
2. **Repository walkthrough** — what each file does
3. **Local development setup** — how to get the stack running locally
4. **Making changes** — workflow for modifying infrastructure
5. **Testing changes** — how to validate before applying
6. **Common tasks** — adding a new service, changing environment variables, updating an image
7. **Gotchas and tribal knowledge** — non-obvious things embedded in the code that a newcomer
   would miss (extract these from the actual configuration)
8. **Glossary** — explain Terraform and Docker terms used in the code

Target audience: a developer with basic Docker knowledge but limited Terraform experience.
```

### What to observe
- Does AI extract "tribal knowledge" from the code (e.g., specific volume mounts, label conventions)?
- Is the onboarding guide actually useful or just generic?
- Does it correctly explain the local development workflow?
- Would this save real onboarding time?

---

## Prompt 4 – Generate Troubleshooting Decision Tree

```text
Based on the platform defined in platform.tf, create a **Troubleshooting Decision Tree**
for the most common symptoms:

Symptom 1: "The website is down"
Symptom 2: "The API is slow"
Symptom 3: "Data appears to be missing or stale"
Symptom 4: "Monitoring dashboards show no data"
Symptom 5: "Terraform apply fails"

For each symptom, create a decision tree:
- Start with the symptom
- Ask diagnostic questions (with exact commands to check)
- Branch based on results
- End with resolution steps

Format using a clear indented structure or flowchart notation.
Include specific docker and terraform commands for each diagnostic step.
```

### What to observe
- Are diagnostic commands correct for the specific infrastructure?
- Does the decision tree follow logical troubleshooting flow?
- Are the resolution steps actionable?
- Does AI handle the "it depends" nature of troubleshooting well?

---

## Key Takeaway

> Documentation is one of AI's strongest use cases — it can extract structure and meaning
> from code that would take a human hours to document. But the output needs **validation by
> someone who knows the system**. AI-generated docs are a first draft, not a final product.
> The value is in going from zero to 80% in minutes instead of days.
