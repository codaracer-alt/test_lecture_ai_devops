# Production Scenario 03 – Modernizing Pipeline Definitions

## Objective

Your team inherited a CI/CD pipeline from a project that hasn't been maintained in two years.
It still runs, but uses **outdated patterns, deprecated features, missing security practices,
and inefficient workflows**. Your task is to modernize it using AI assistance.

This is a common real-world scenario: you can't rewrite everything from scratch, but you need
to bring the pipeline up to current standards incrementally.

---

## Context

Open the file `legacy-ci.yml` in this folder.

This GitHub Actions workflow handles:
- Linting and testing a Python application
- Building a Docker image
- Running basic integration tests
- A manual deployment step

The pipeline works but has numerous problems typical of pipelines written years ago and never
updated. It represents real technical debt that AI can help you tackle systematically.

---

## Prompt 1 – Pipeline Audit

```text
Audit the file legacy-ci.yml as a DevOps engineer responsible for CI/CD modernization.

Categorize all issues into:
1. **Security risks** — exposed secrets, missing permissions, insecure practices
2. **Deprecated/outdated patterns** — old action versions, deprecated syntax, obsolete approaches
3. **Performance problems** — missing caching, unnecessary steps, sequential where parallel is possible
4. **Reliability issues** — no retries, no timeouts, fragile commands
5. **Missing best practices** — no concurrency control, no artifact management, no status checks

For each issue, quote the problematic section and explain the modern alternative.
```

### What to observe
- Does AI identify the use of deprecated `set-output` commands?
- Does it flag the missing `permissions` block?
- Does it catch the `actions/checkout@v2` that should be v4?
- Does it notice the inline secret handling issues?

---

## Prompt 2 – Incremental Modernization Plan

```text
Based on the audit of legacy-ci.yml, create a phased modernization plan:

**Phase 1 — Critical fixes (do today):**
Changes that address security risks and breaking deprecations. Minimal disruption.

**Phase 2 — Quick wins (this sprint):**
Performance improvements and easy best-practice additions.

**Phase 3 — Structural improvements (next sprint):**
Workflow restructuring, job parallelization, reusable workflows.

For each phase, provide the specific YAML changes. Show a complete modernized workflow
for Phase 1 so we can apply it immediately.
```

### What to observe
- Does AI prioritize correctly (security first)?
- Is Phase 1 truly minimal and safe to apply?
- Are the phases logically ordered by risk and effort?
- Does it resist the urge to rewrite everything at once?

---

## Prompt 3 – Add Missing CI Quality Gates

```text
The legacy-ci.yml has no quality gates. Enhance it by adding:

1. A Dockerfile linting step using hadolint (run via Docker)
2. A Terraform validation step (terraform fmt -check and terraform validate)
3. A YAML linting step for the pipeline itself
4. A step that checks for secrets accidentally committed in code
5. Concurrency control so only one deployment runs at a time

Important constraints:
- Use only free/open-source tools
- All tools must run via Docker or be available as GitHub Actions
- No paid services or external SaaS integrations

Show the complete updated workflow.
```

### What to observe
- Does AI respect the "free tools only" constraint?
- Are the quality gates correctly positioned in the pipeline?
- Does it use Docker-based tools appropriately?
- Is the concurrency configuration correct?

---

## Prompt 4 – Explain the Trade-offs

```text
Compare the original legacy-ci.yml with the modernized version:

1. What are the trade-offs of the modernization?
   - Increased complexity vs improved security
   - Longer pipeline runtime vs better caching
   - More configuration to maintain vs fewer production incidents

2. What's the risk of modernizing too aggressively?

3. What parts of the modernized pipeline should a human review most carefully
   before merging?

4. Where might the AI suggestions be wrong or suboptimal for a team that
   doesn't have cloud provider access and uses only Docker locally?
```

### What to observe
- Does AI give balanced trade-off analysis?
- Does it acknowledge the constraint of no cloud access?
- Does it warn about suggestions that assume cloud-native tooling?
- Does it correctly identify what requires human judgment?

---

## Key Takeaway

> Pipeline modernization is not about rewriting from scratch — it's about **systematic,
> prioritized improvement**. AI excels at identifying outdated patterns and suggesting
> modern alternatives, but the engineer must decide the order and pace of changes based
> on team capacity and risk tolerance.
