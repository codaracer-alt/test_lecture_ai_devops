# Production Scenario 02 – Identifying Misconfigurations in Infrastructure as Code

## Objective

A teammate submitted a Terraform configuration for review. It provisions a microservices stack
using Docker containers. At first glance the code looks reasonable — but it contains **subtle
misconfigurations** that would cause failures, performance issues, or data loss in production.

Your job is to use AI to **find these hidden bugs** before they reach production.

---

## Context

Open the file `microservices-stack.tf` in this folder.

This Terraform configuration deploys:
- A PostgreSQL primary + read replica
- A message queue (RabbitMQ)
- Two microservices (order-service, notification-service)
- A shared network

There are **at least 8 misconfigurations** embedded in this code. Some are obvious, some are
subtle. The challenge is to find them all — and understand their production impact.

---

## Known Issues (for instructor reference only — do not share with participants)

1. Read replica connects to itself instead of the primary database
2. Order-service health check hits wrong port
3. RabbitMQ uses default guest/guest credentials exposed on external port
4. Notification-service references wrong queue name
5. Database volume path collision — both primary and replica write to same host path
6. Missing network attachment on notification-service
7. Memory limits set too low for PostgreSQL (64MB)
8. Restart policy on order-service set to "no" — won't recover from crashes
9. Missing depends_on — services may start before database is ready
10. Read replica has write-enabled environment variables (misleading)

---

## Prompt 1 – Misconfiguration Hunt

```text
Review the file microservices-stack.tf carefully. This is a Terraform configuration using
the Docker provider that deploys a microservices stack.

Act as a senior SRE performing a pre-deployment review. Find ALL misconfigurations, bugs,
and issues that would cause problems in production.

For each issue found:
1. Describe exactly what's wrong (quote the specific line/block)
2. Explain what would happen in production
3. Rate the severity: Critical / High / Medium / Low
4. Provide the corrected code

Be thorough — there are multiple subtle issues.
```

### What to observe
- How many of the 10 issues does AI find?
- Does it find issues beyond the planted ones?
- Are the severity ratings reasonable?
- Does it explain the production impact clearly?

---

## Prompt 2 – Dependency and Startup Order Analysis

```text
Analyze the startup dependencies in microservices-stack.tf:

1. Draw a dependency graph of all containers (which service needs which other service to be
   running first?)
2. Identify any race conditions or startup ordering issues
3. What happens if the database takes 30 seconds to become ready?
4. Suggest explicit depends_on declarations and health check-based readiness for all services

Show the corrected Terraform code with proper dependency management.
```

### What to observe
- Does AI correctly identify the dependency chain?
- Does it explain the difference between `depends_on` (container started) vs actual readiness?
- Does it suggest init containers or wait scripts as alternatives?

---

## Prompt 3 – Failure Scenario Simulation

```text
Using microservices-stack.tf as the deployed infrastructure, walk me through what happens
in each failure scenario:

1. The PostgreSQL primary container runs out of memory and gets OOM-killed
2. RabbitMQ queue fills up because notification-service is down
3. The host machine's disk fills up on /data
4. Someone accidentally runs `terraform destroy` followed by `terraform apply`

For each scenario:
- What breaks first?
- What's the blast radius?
- Is data lost?
- How would you recover?
- What configuration changes would prevent or mitigate this?
```

### What to observe
- Does AI correctly trace the failure cascades?
- Does it identify data loss scenarios (volume path collision)?
- Are recovery suggestions practical?
- Does it acknowledge uncertainty where appropriate?

---

## Prompt 4 – Generate a Pre-Deployment Checklist

```text
Based on all issues found in microservices-stack.tf, generate a reusable
**pre-deployment review checklist** for Docker-based Terraform configurations.

The checklist should cover:
- Security (credentials, network exposure, privileges)
- Reliability (restart policies, health checks, resource limits)
- Data safety (volume configuration, backup strategy)
- Dependencies (startup order, readiness checks)
- Observability (logging, monitoring hooks)

Format it as a markdown checklist that a team could add to their PR review process.
```

### What to observe
- Does AI produce a genuinely useful checklist vs generic boilerplate?
- Are items specific enough to be actionable?
- Would your team actually use this checklist?

---

## Key Takeaway

> Misconfigurations in IaC are often subtle — they pass `terraform validate` and even
> `terraform plan` but fail in production. AI can accelerate reviews by pattern-matching
> against known failure modes, but the engineer must understand the system to validate
> the findings.
