# Training Scenarios – Guided AI Use in Common DevOps Tasks

## Session: 09:10 – 09:40 (30 minutes)

---

## Agenda Overview

| Time        | Block                                  | Duration | Examples |
|-------------|----------------------------------------|----------|----------|
| 09:10–09:13 | Introduction & Setup Check             | 3 min    | —        |
| 09:13–09:18 | Block A – Script Refactoring & Conversion | 5 min | #01, #02 |
| 09:18–09:23 | Block B – CI/CD & GitHub Actions       | 5 min    | #03, #10 |
| 09:23–09:28 | Block C – Infrastructure as Code       | 5 min    | #04, #05 |
| 09:28–09:33 | Block D – Code Understanding & Testing | 5 min    | #06, #07 |
| 09:33–09:38 | Block E – Optimization & Refinement    | 5 min    | #08, #09 |
| 09:38–09:40 | Wrap-up & Key Takeaways                | 2 min    | —        |

---

## Prerequisites

- **No repository needed** – all files provided in example folders
- **No active cloud subscriptions needed**
- **Required tools**: Terraform CLI, Docker Desktop, VS Code with GitHub Copilot
- **Optional**: Python 3.x (for Example 02)

---

## Slide Points by Block

### Slide 1: Introduction & Setup Check (09:10–09:13)

- **Purpose**: Set expectations and verify environment readiness
- Key points:
  - This session is hands-on: each example is self-contained
  - We will use GitHub Copilot Chat (inline + panel) to solve real DevOps tasks
  - Participants follow along: open example folders, read the `PROMPT.md`, and interact with Copilot
  - Quick check: "Can everyone see Copilot suggestions in VS Code?"
- Setup verification:
  - `terraform --version` → confirms Terraform available
  - `docker --version` → confirms Docker available
  - Copilot Chat panel opens without errors

---

### Slide 2: Block A – Script Refactoring & Conversion (09:13–09:18)

**Theme**: Improving existing automation code with AI assistance

- Key points:
  - Legacy scripts accumulate technical debt – AI can help modernize them
  - Copilot understands shell idioms and can suggest safer patterns
  - Cross-language conversion preserves logic while gaining structure
- **Example 01** – Refactoring a Shell Script
  - Scenario: A messy deployment script with hardcoded values, no error handling, poor variable naming
  - Task: Ask Copilot to refactor for readability, safety, and maintainability
  - What to observe: error handling (`set -euo pipefail`), parameterization, function extraction
- **Example 02** – Converting Bash to Python
  - Scenario: A Bash log-rotation script with complex string manipulation
  - Task: Ask Copilot to convert to Python with proper argument parsing
  - What to observe: `argparse` usage, `pathlib` for file operations, structured logging
- Talking point: "AI doesn't just translate – it applies language-specific best practices"

---

### Slide 3: Block B – CI/CD & GitHub Actions (09:18–09:23)

**Theme**: Generating and debugging CI/CD pipelines with AI

- Key points:
  - Writing correct YAML workflows from scratch is error-prone
  - Copilot can scaffold workflows from natural language requirements
  - AI is also effective at diagnosing broken pipelines
- **Example 03** – Generating a GitHub Actions Workflow
  - Scenario: Requirements document for a Docker-based CI pipeline
  - Task: Ask Copilot to generate a complete GitHub Actions workflow
  - What to observe: multi-stage build, caching, security scanning steps
- **Example 10** – Debugging a Broken CI Pipeline
  - Scenario: A GitHub Actions workflow with multiple subtle errors
  - Task: Ask Copilot to find and fix all issues
  - What to observe: YAML syntax issues, incorrect action versions, missing environment variables
- Talking point: "Copilot is your YAML pair programmer – it catches what linters miss"

---

### Slide 4: Block C – Infrastructure as Code (09:23–09:28)

**Theme**: Scaffolding infrastructure from requirements using AI

- Key points:
  - Terraform modules can be generated from plain English requirements
  - Copilot produces HCL with proper variable/output conventions
  - Kubernetes manifests can be generated from deployment descriptions
- **Example 04** – Terraform Scaffolding from Requirements
  - Scenario: A requirements document describing a web application infrastructure
  - Task: Ask Copilot to generate Terraform configuration
  - What to observe: module structure, variable definitions, output values, `terraform validate`
- **Example 05** – Kubernetes Resource Templates
  - Scenario: Application deployment requirements (replicas, health checks, resources)
  - Task: Ask Copilot to generate Deployment, Service, ConfigMap, and HPA manifests
  - What to observe: resource limits, liveness/readiness probes, label conventions
- Talking point: "Start with AI-generated IaC, then validate with `terraform validate` and `kubectl --dry-run`"

---

### Slide 5: Block D – Code Understanding & Testing (09:28–09:33)

**Theme**: Using AI to learn and verify code

- Key points:
  - AI excels at explaining complex or unfamiliar configurations
  - Test generation ensures automation scripts work as expected
  - Copilot can generate tests in multiple frameworks
- **Example 06** – Explaining Unfamiliar Code
  - Scenario: A complex Terraform module with advanced features (dynamic blocks, `for_each`, provisioners)
  - Task: Ask Copilot to explain each section, identify risks, suggest improvements
  - What to observe: section-by-section breakdown, risk identification, improvement suggestions
- **Example 07** – Generating Test Cases
  - Scenario: A Python utility library for DevOps file/string operations
  - Task: Ask Copilot to generate comprehensive `pytest` test cases
  - What to observe: edge cases covered, parametrized tests, mock usage for file I/O
- Talking point: "If you can't explain it, ask Copilot – then verify the explanation"

---

### Slide 6: Block E – Optimization & Refinement (09:33–09:38)

**Theme**: Iterating on generated outputs to improve quality

- Key points:
  - First AI output is rarely production-ready – refinement is key
  - Comparing multiple approaches helps select the best solution
  - Dockerfiles are a great canvas for optimization conversations
- **Example 08** – Comparing & Refining Generated Outputs
  - Scenario: Two different Terraform approaches for the same infrastructure
  - Task: Ask Copilot to compare, critique, and produce a best-of-both version
  - What to observe: trade-off analysis, security considerations, DRY principles
- **Example 09** – Dockerfile Optimization
  - Scenario: A working but inefficient multi-service Dockerfile
  - Task: Ask Copilot to optimize for image size, build time, and security
  - What to observe: multi-stage builds, layer ordering, non-root user, `.dockerignore` suggestions
- Talking point: "Treat AI output as a first draft – the real skill is knowing what to ask next"

---

### Slide 7: Wrap-up & Key Takeaways (09:38–09:40)

- Summary of techniques demonstrated:
  1. **Refactor** – Improve existing code with AI guidance
  2. **Convert** – Transform scripts across languages
  3. **Generate** – Scaffold CI/CD, IaC, and K8s from requirements
  4. **Explain** – Understand unfamiliar code and configurations
  5. **Test** – Generate test suites for automation scripts
  6. **Compare** – Evaluate and merge multiple AI-generated solutions
  7. **Optimize** – Iteratively improve Dockerfiles, pipelines, and IaC
- Key principles:
  - Always validate AI output (`terraform validate`, `docker build`, lint, test)
  - Use specific prompts – context is king
  - Iterate: first draft → review → refine → finalize
  - Copilot is a force multiplier, not a replacement for understanding
- Next steps: Participants can re-run any example at their own pace

---

## Example Index

| #  | Folder          | Topic                              | Files                    |
|----|-----------------|-------------------------------------|--------------------------|
| 01 | `example-01/`   | Refactor a shell script             | `deploy.sh`, `PROMPT.md` |
| 02 | `example-02/`   | Bash to Python conversion           | `rotate-logs.sh`, `PROMPT.md` |
| 03 | `example-03/`   | Generate GitHub Actions workflow    | `requirements.md`, `PROMPT.md` |
| 04 | `example-04/`   | Terraform from requirements         | `requirements.md`, `PROMPT.md` |
| 05 | `example-05/`   | Kubernetes resource templates       | `app-spec.md`, `PROMPT.md` |
| 06 | `example-06/`   | Explain unfamiliar Terraform        | `main.tf`, `PROMPT.md` |
| 07 | `example-07/`   | Generate test cases                 | `devops_utils.py`, `PROMPT.md` |
| 08 | `example-08/`   | Compare & refine Terraform          | `approach-a.tf`, `approach-b.tf`, `PROMPT.md` |
| 09 | `example-09/`   | Dockerfile optimization             | `Dockerfile`, `PROMPT.md` |
| 10 | `example-10/`   | Debug a broken CI pipeline          | `ci.yml`, `PROMPT.md` |

---

## How to Use Each Example

1. Open the example folder in VS Code
2. Read the `PROMPT.md` file – it contains the exact prompt(s) to use with Copilot
3. Open the source file(s) alongside the Copilot Chat panel
4. Paste or type the prompt into Copilot Chat
5. Review the output, ask follow-up questions, and iterate
6. Compare your result with the expected outcomes noted in `PROMPT.md`
