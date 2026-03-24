# Example 06 – Using AI to Explain Unfamiliar Code

## Objective
Use GitHub Copilot to explain a complex Terraform configuration that uses advanced features (dynamic blocks, `for_each`/`count`, `templatefile`, provisioners, lifecycle rules, etc.).

## Context
The file `main.tf` is a Terraform configuration for a Docker-based application stack. It uses many advanced Terraform features that may be unfamiliar to someone new to Terraform or inheriting this codebase. The goal is to use Copilot to understand it thoroughly.

## Prompts to Use with Copilot

### Prompt 1 – High-Level Overview
```
Explain this Terraform configuration at a high level:
1. What infrastructure does it create?
2. What is the overall architecture?
3. How do the components relate to each other?
Draw an ASCII diagram of the architecture.
```

### Prompt 2 – Deep Dive into Advanced Features
```
Explain each of these advanced Terraform features used in this file:
1. The dynamic "labels" blocks - what are they doing and why?
2. The templatefile() function in the nginx container - how does it work?
3. The count parameter on the app container - what does count.index do?
4. The lifecycle { prevent_destroy = true } on the database volume
5. The depends_on chains and why they matter
6. terraform.workspace usage in locals
7. The merge() function in the app container labels
```

### Prompt 3 – Security and Risk Assessment
```
Review this Terraform configuration for:
1. Security concerns (exposed passwords, missing encryption, etc.)
2. Reliability risks (single points of failure, missing health checks)
3. Operational concerns (how would I debug issues? what's missing for production?)
4. What would you change before using this in production?
```

### Prompt 4 – Line-by-Line for a Specific Block
```
Explain the Redis container configuration line by line:
- What does each command flag do?
- Why is maxmemory-policy set to allkeys-lru?
- What does appendonly yes mean?
- Is the password handling secure?
```

## What to Observe
- Does Copilot correctly identify all the Terraform features?
- Is the architecture explanation accurate?
- Does it catch the security issues (passwords in env vars, provisioner usage)?
- Can it explain `dynamic` blocks clearly?
- Does it identify the `templatefile` pattern?
- Are the improvement suggestions reasonable?

## Key Learning Points
- Copilot can serve as an "explain this codebase" tool for onboarding
- It identifies security concerns you might miss in a code review
- The quality of explanation improves with specific, targeted questions
- Asking for an architecture diagram helps validate understanding
- Follow-up questions ("why is this risky?") deepen understanding
