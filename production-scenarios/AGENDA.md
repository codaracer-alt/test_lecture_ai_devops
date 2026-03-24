# Production-Style Scenarios – Applying AI to Real Engineering Problems

## Session: 09:40 – 10:05 (25 minutes)

---

## Agenda Overview

| Time        | Block                                          | Duration | Scenario |
|-------------|-------------------------------------------------|----------|----------|
| 09:40–09:42 | Introduction & Mindset Shift                    | 2 min    | —        |
| 09:42–09:47 | Scenario 1 – Reviewing IaC for Clarity and Risk | 5 min    | #01      |
| 09:47–09:52 | Scenario 2 – Identifying Misconfigurations      | 5 min    | #02      |
| 09:52–09:57 | Scenario 3 – Modernizing Pipeline Definitions   | 5 min    | #03      |
| 09:57–10:02 | Scenario 4 – Generating Operational Docs        | 5 min    | #04      |
| 10:02–10:05 | Scenario 5 – Legacy Logic & Root-Cause Analysis | 3 min    | #05      |

---

## Prerequisites

- **Same as training scenarios** – no additional setup needed
- **Required tools**: Terraform CLI, Docker Desktop, VS Code with GitHub Copilot (free tier)
- **No active cloud subscriptions** – all examples use Docker provider or are file-based
- **No paid AI tools** – all prompts work with free GitHub Copilot

---

## Mindset Shift: From Training to Production

In the previous session, we used AI to **generate and transform code**. Now we shift focus:

> **Production AI usage is about improving what already exists** — reviewing, explaining,
> finding bugs, writing documentation, and accelerating troubleshooting.

Key differences from training examples:
- Files are **larger and more realistic** — reflecting real team codebases
- Problems are **subtle** — not syntax errors, but architectural and operational issues
- Success means **better judgment** — not just getting code output from AI
- Critical skill: **knowing when AI is wrong** and when to apply human expertise

---

## Slide Points by Scenario

### Slide 1: Introduction & Mindset Shift (09:40–09:42)

- **Purpose**: Transition from guided exercises to production-like problem solving
- Key points:
  - "In production, you rarely write code from scratch — you review, fix, and improve"
  - AI is a **review accelerator**, not a replacement for engineering judgment
  - These scenarios simulate real tasks: incident response, code review, tech debt reduction
  - Every scenario includes a prompt about **when NOT to trust AI output**
- Constraint reminder:
  - All scenarios use Docker provider / local tooling only
  - No cloud subscriptions needed
  - Free GitHub Copilot is sufficient

---

### Slide 2: Scenario 1 – Reviewing Infrastructure Code for Clarity and Risk (09:42–09:47)

**Theme**: Using AI as a code review partner for inherited infrastructure

- Key points:
  - Real-world IaC is messy — hardcoded secrets, poor naming, missing safeguards
  - AI can surface security risks, clarity issues, and operational gaps in seconds
  - The engineer decides what to fix now vs later
- **What participants do**:
  - Open `legacy-infra.tf` — a Docker-based container stack with embedded problems
  - Use Prompt 1: Security-focused review (find hardcoded credentials, privileged containers, exposed ports)
  - Use Prompt 2: Clarity and maintainability review (naming, structure, variables)
  - Use Prompt 4: Critical question — "Which AI suggestions could break things?"
- **Key issues to find**: plaintext passwords in env/outputs, `privileged = true`, no resource limits, duplicated container config, secrets in outputs
- Talking point: "AI found 12 issues in 30 seconds. A manual review takes 30 minutes. But you still need to prioritize."

---

### Slide 3: Scenario 2 – Identifying Misconfigurations in IaC (09:47–09:52)

**Theme**: Finding subtle bugs that pass `terraform validate` but fail in production

- Key points:
  - Misconfigurations are the #1 cause of infrastructure incidents
  - AI pattern-matches against known failure modes faster than manual review
  - But severity assessment still requires human judgment
- **What participants do**:
  - Open `microservices-stack.tf` — a microservices setup with 10 planted bugs
  - Use Prompt 1: Misconfiguration hunt (find all issues, rate severity)
  - Use Prompt 3: Failure scenario simulation (trace failure cascades)
  - Use Prompt 4: Generate a reusable pre-deployment checklist
- **Key issues**: replica pointing to itself, health check on wrong port, shared volume path, missing network attachment, memory limits too low for PostgreSQL (64MB)
- Talking point: "`terraform validate` said OK. `terraform plan` said OK. Production said 502."

---

### Slide 4: Scenario 3 – Modernizing Pipeline Definitions (09:52–09:57)

**Theme**: Systematically upgrading legacy CI/CD pipelines with AI assistance

- Key points:
  - Most teams have pipeline tech debt — old action versions, missing security, no caching
  - AI is excellent at identifying outdated patterns and suggesting modern alternatives
  - Modernization should be phased, not big-bang
- **What participants do**:
  - Open `legacy-ci.yml` — a 2-year-old GitHub Actions pipeline with numerous issues
  - Use Prompt 1: Full pipeline audit (categorized by security, performance, reliability)
  - Use Prompt 2: Phased modernization plan (critical → quick wins → structural)
  - Use Prompt 4: Trade-off discussion — "What's the cost of modernizing?"
- **Key issues**: `actions/checkout@v2` (should be v4), deprecated `set-output`, `ubuntu-20.04`, missing `permissions` block, no caching, inline secrets handling, no concurrency control
- Talking point: "Never modernize everything at once. AI helps you prioritize what to fix first."

---

### Slide 5: Scenario 4 – Generating Operational Documentation from Code (09:57–10:02)

**Theme**: Going from zero documentation to production-ready runbooks using AI

- Key points:
  - Undocumented infrastructure is a liability — the bus factor matters
  - AI can generate 80% of documentation from code in minutes
  - The remaining 20% requires human knowledge (edge cases, tribal knowledge)
- **What participants do**:
  - Open `platform.tf` + `docker-compose.override.yml` — a full platform with zero docs
  - Use Prompt 1: Architecture overview with diagram (Mermaid or ASCII)
  - Use Prompt 2: Operations runbook (startup, shutdown, recovery procedures)
  - Use Prompt 3: New team member onboarding guide
- **What to observe**: Does AI extract the Traefik service discovery pattern from labels? Does it identify the backup sidecar? Are commands copy-pasteable?
- Talking point: "Your new team member starts Monday. AI just saved you 2 days of writing."

---

### Slide 6: Scenario 5 – Legacy Logic & Root-Cause Analysis (10:02–10:05)

**Theme**: Using AI to understand complex scripts and investigate incidents

- Key points:
  - Legacy code is AI's sweet spot — it excels at explaining patterns and tracing logic
  - Root-cause analysis requires code understanding + runtime context — AI helps with the first
  - Critical skill: knowing when to stop asking AI and start reading logs
- **What participants do**:
  - Open `orchestrate.sh` — a 400-line deployment script with cryptic variable names
  - Open `incident-report.md` — a SEV-1 production incident report
  - Use Prompt 1: Explain the script (execution flow, blue-green pattern, signal traps)
  - Use Prompt 3: Root-cause analysis (map incident to script behavior)
  - Use Prompt 4: "Where might your analysis be wrong?"
- **Root cause**: Migration runs on shared DB, breaks active slot; rollback doesn't restart stopped containers
- Talking point: "AI explained the script in 2 minutes. The RCA needed both AI analysis AND the incident timeline. Neither alone was enough."

---

## Key Takeaways (integrated into each scenario)

Each scenario ends with a reflective prompt about AI limitations. The overarching lessons:

1. **AI accelerates review** — it finds issues in seconds that take humans minutes
2. **AI generates documentation** — from zero to 80% in minutes, not days
3. **AI explains legacy code** — comprehension is its strongest capability
4. **AI has blind spots** — runtime behavior, business context, timing issues
5. **The critical skill** is knowing when to trust AI vs when to verify manually

---

## Scenario Index

| #  | Folder                       | Topic                                    | Files                                          |
|----|------------------------------|------------------------------------------|-------------------------------------------------|
| 01 | `production-scenario-01/`    | Reviewing IaC for clarity and risk       | `legacy-infra.tf`, `PROMPT.md`                  |
| 02 | `production-scenario-02/`    | Identifying misconfigurations in IaC     | `microservices-stack.tf`, `PROMPT.md`           |
| 03 | `production-scenario-03/`    | Modernizing pipeline definitions         | `legacy-ci.yml`, `PROMPT.md`                    |
| 04 | `production-scenario-04/`    | Generating operational docs from code    | `platform.tf`, `docker-compose.override.yml`, `PROMPT.md` |
| 05 | `production-scenario-05/`    | Legacy logic & root-cause exploration    | `orchestrate.sh`, `incident-report.md`, `PROMPT.md` |

---

## How to Use Each Scenario

1. Open the scenario folder in VS Code
2. Read the `PROMPT.md` — it provides context, all prompts, and observation notes
3. Open the source file(s) alongside the Copilot Chat panel
4. Start with the code file open and referenced in your prompt (use `@workspace` or paste the filename)
5. Work through prompts sequentially — each builds on the previous
6. Pay special attention to **Prompt 4** in each scenario — it develops critical thinking about AI output
7. Discuss findings with your neighbor: "What did AI miss? What did it get wrong?"
