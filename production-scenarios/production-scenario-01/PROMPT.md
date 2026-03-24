# Production Scenario 01 – Reviewing Infrastructure Code for Clarity and Risk

## Objective

You've inherited a Terraform configuration from a colleague who left the team. It provisions a
containerized application stack using the Docker provider. Before this goes through the next
change cycle, you need to **assess its quality, identify risks, and propose improvements** — using
AI as your review partner.

This reflects real engineering work: you rarely write infrastructure from scratch. More often,
you review, assess, and improve what already exists.

---

## Context

Open the file `legacy-infra.tf` in this folder.

This Terraform configuration deploys a multi-container application using Docker:
- A PostgreSQL database
- A Redis cache
- A Python API backend
- An Nginx reverse proxy

The code "works" — but it has **clarity issues, security risks, operational gaps, and poor
maintainability patterns** that a senior engineer would flag in review.

---

## Prompt 1 – Security and Risk Review

```text
Review the file legacy-infra.tf as if you are a senior infrastructure engineer performing
a security-focused code review.

Identify:
1. Hardcoded secrets or credentials
2. Overly permissive configurations
3. Missing security best practices (network isolation, least privilege, resource constraints)
4. Any patterns that would be flagged in a production audit

For each finding, explain the risk severity (critical/high/medium/low) and why it matters.
```

### What to observe
- Does AI catch the plaintext passwords?
- Does it flag the missing resource limits?
- Does it identify network exposure issues?
- Does it miss anything you'd catch manually?

---

## Prompt 2 – Clarity and Maintainability Improvements

```text
Now review legacy-infra.tf for code clarity and maintainability:

1. Identify poor naming conventions
2. Find hardcoded values that should be variables
3. Spot missing or misleading comments
4. Highlight code duplication or inconsistent patterns
5. Suggest a better file/module structure

Provide a refactored version that follows Terraform best practices for readability
and team collaboration. Use the Docker provider only — no cloud providers.
```

### What to observe
- Does AI extract variables properly?
- Does it improve resource naming to be self-documenting?
- Does it suggest splitting into modules or separate files?
- Are the suggested changes actually better, or just different?

---

## Prompt 3 – Operational Readiness Assessment

```text
Assess legacy-infra.tf for operational readiness:

1. What happens if the database container crashes? Is there automatic recovery?
2. Are health checks configured for all services?
3. Is there any logging or monitoring configuration?
4. What's the backup strategy for persistent data?
5. How would you perform a zero-downtime deployment with this setup?

For each gap, provide specific Terraform code additions using the Docker provider.
```

### What to observe
- Does AI provide realistic health check configurations?
- Are the restart policies appropriate?
- Does it acknowledge limitations of Docker-only setups vs orchestrators?

---

## Prompt 4 – Critical Thinking: When to Question AI Suggestions

```text
Look at the improvements you suggested in the previous prompts. For each major recommendation:

1. Which suggestions are safe to apply immediately?
2. Which ones require testing or validation before applying?
3. Which ones might introduce new risks or break existing behavior?
4. Are there any suggestions where the AI might be wrong or where you'd want a human expert
   to weigh in?

Be honest about the limitations of AI-generated infrastructure advice.
```

### What to observe
- Does AI acknowledge its own limitations?
- Does it correctly identify which changes are breaking vs non-breaking?
- Does it recommend validation steps (terraform plan, testing)?
- This prompt teaches participants to **critically evaluate AI output** — a key production skill

---

## Key Takeaway

> In production, AI is most valuable as a **review accelerator** — not a replacement for
> engineering judgment. Use it to surface issues faster, but always validate suggestions
> against your specific context, compliance requirements, and operational constraints.
