# Production Scenario 05 – Explaining Legacy Logic and Supporting Root-Cause Analysis

## Objective

You've been paged at 2 AM because the deployment platform is behaving erratically. The only
person who understood the orchestration script has left the company. You have **a 400-line
script with no documentation, cryptic variable names, and complex conditional logic**.

Use AI to **understand what the script does, identify potential failure points, and perform
root-cause analysis** on a reported incident.

---

## Context

Open the file `orchestrate.sh` in this folder.

This Bash script is the core deployment orchestration tool for a Docker-based platform.
It handles:
- Pre-deployment health checks
- Blue-green deployment switching
- Database migration execution
- Rollback logic
- Post-deployment verification
- Cleanup of old containers

The script uses **non-obvious patterns**: signal traps, file-based locking, color-coded
output, exit code conventions, and environment variable overrides. It was written by someone
who prioritized conciseness over readability.

Also open `incident-report.md` — this describes the production incident you need to investigate.

---

## Prompt 1 – Explain the Legacy Script

```text
Analyze the file orchestrate.sh in detail.

Explain:
1. What this script does, step by step — as if explaining to someone who has never seen it
2. What each function does and how they relate to each other
3. The execution flow — what happens when the script runs with different arguments
4. All non-obvious patterns (signal traps, file locks, exit codes, color functions)
5. Hidden assumptions — what must be true about the environment for this to work
6. What the variable names actually mean (map cryptic names to descriptive ones)

Format the explanation as a technical document that could replace the missing documentation.
```

### What to observe
- Can AI correctly trace the execution flow?
- Does it identify the blue-green deployment pattern?
- Does it explain the signal traps and lock file mechanism?
- Does it catch the environment variable overrides?
- Are the explanations accurate enough to trust?

---

## Prompt 2 – Identify Failure Points and Risk Areas

```text
Based on your analysis of orchestrate.sh, identify:

1. **All possible failure points** — what can go wrong and at which line
2. **Error handling gaps** — where does the script NOT handle errors properly
3. **Race conditions** — concurrent execution risks
4. **Data loss scenarios** — situations where the rollback might fail or make things worse
5. **Silent failures** — places where errors are swallowed or masked
6. **Environment dependencies** — what happens if expected tools/services are unavailable

For each risk, rate it as:
- 🔴 Critical: Could cause data loss or extended outage
- 🟡 High: Could cause deployment failure or service degradation
- 🟢 Medium: Could cause unexpected behavior but recoverable

Provide specific line references for each issue.
```

### What to observe
- Does AI identify the lock file race condition?
- Does it notice the missing error handling in the migration function?
- Does it flag the cleanup function being too aggressive?
- Are the severity ratings reasonable?

---

## Prompt 3 – Root-Cause Analysis of the Incident

```text
Read the file incident-report.md. It describes a production incident that occurred
during a deployment.

Using your understanding of orchestrate.sh, perform a root-cause analysis:

1. **Timeline reconstruction** — map the incident timeline to specific script execution points
2. **Root cause** — what exactly went wrong and why
3. **Contributing factors** — what conditions made this failure possible
4. **Why didn't the rollback work?** — trace the rollback logic against the incident conditions
5. **Fix** — specific changes to orchestrate.sh that would prevent this
6. **Prevention** — broader changes to prevent this class of failure

Show your reasoning step by step. Reference specific lines and functions in the script.
```

### What to observe
- Does AI correctly correlate the incident timeline with script behavior?
- Does it identify the root cause (migration running against wrong database)?
- Does it explain why the rollback was incomplete?
- Is the analysis logical and traceable?
- Would this analysis hold up in a post-incident review?

---

## Prompt 4 – When to Trust vs. Question AI Analysis

```text
Reflect on the analysis you've provided for orchestrate.sh:

1. Which parts of your explanation are you most confident about? Why?
2. Which parts might be wrong, and what would you need to verify?
3. If this were a real incident investigation, what additional information would you need
   that isn't available in the script or incident report?
4. What are the limitations of AI-based code analysis for root-cause investigation?
5. At what point should an engineer stop using AI and start using actual debugging tools
   (logs, traces, runtime inspection)?

Be candid about where AI analysis is reliable vs where human expertise is essential.
```

### What to observe
- Does AI honestly acknowledge uncertainty?
- Does it correctly identify that static analysis can't replace runtime debugging?
- Does it suggest practical verification steps?
- This prompt teaches the critical skill of **knowing the boundaries of AI assistance**

---

## Key Takeaway

> AI is excellent at explaining code structure and identifying patterns, but root-cause
> analysis requires **context that code alone cannot provide** — runtime state, timing,
> environmental factors, and human decisions. Use AI to accelerate understanding, then
> switch to traditional debugging tools for verification.
