# Example 10 – Debugging a Broken CI/CD Pipeline

## Objective
Use GitHub Copilot to find and fix all the bugs and issues in a GitHub Actions workflow file that contains multiple deliberate errors.

## Context
The file `ci.yml` is a GitHub Actions workflow for a Node.js application with Docker packaging, security scanning, and multi-environment deployment. It contains **at least 10 deliberate errors** ranging from YAML syntax issues to logic bugs and outdated action versions.

## Known Bugs (for trainer reference — don't share with participants!)

1. **Typo in `on:` trigger**: `branchs` should be `branches` (line ~6)
2. **Outdated action versions**: `actions/checkout@v3`, `actions/setup-node@v3`, `actions/upload-artifact@v3`, `docker/login-action@v2`, `docker/build-push-action@v4` — all should use v4/v5
3. **`need:` instead of `needs:`** in the `test` job (line ~27)
4. **Lint runs `--fix` in CI**: `eslint --fix` modifies files locally — should just check, not fix
5. **Missing service container**: Tests reference `DATABASE_URL` with localhost PostgreSQL but there's no `services:` section defining a Postgres container
6. **Security scan can't pull image**: The `security-scan` job doesn't log in to GHCR before trying to scan the image
7. **No concurrency group**: Parallel pushes could cause deployment conflicts
8. **No timeout on jobs**: Long-running jobs could hang indefinitely
9. **SSH deployment not secure**: Using raw SSH commands without proper error handling
10. **`notify-failure` has wrong `needs:`**: It lists all jobs including conditional ones like `deploy-staging` and `deploy-production`, which may cause it to be skipped
11. **Missing `permissions` on security-scan job**: Needs `packages: read` to pull the image
12. **No caching for npm dependencies**: The `lint` job uses `npm install` instead of `npm ci` and has no cache

## Prompts to Use with Copilot

### Prompt 1 – Find All Bugs
```
Review this GitHub Actions workflow file (ci.yml) and list every bug, error, and issue you can find. Include:
- YAML syntax errors
- Incorrect property names
- Logic errors
- Security issues  
- Missing best practices
- Outdated action versions (check for latest stable versions)

For each issue, specify the line number and provide the fix.
```

### Prompt 2 – Fix Everything
```
Fix all the issues you found in ci.yml and generate a corrected version of the complete workflow. Also add:
1. Concurrency groups to cancel redundant runs
2. Job-level timeouts (10 minutes for build, 5 for tests)
3. A PostgreSQL service container for the test job  
4. Proper permissions blocks on each job
5. npm caching on all jobs that use Node.js
```

### Prompt 3 – Enhance the Pipeline
```
Now that the pipeline is fixed, suggest 3 additional improvements:
1. Add a code quality gate (e.g., SonarQube or CodeClimate)
2. Add a changelog generation step
3. Add a rollback mechanism if the health check fails after deployment
```

### Prompt 4 – Explain the Fix
```
For someone learning GitHub Actions, explain:
1. Why is `needs:` important and what happens if it's misspelled?
2. What's the difference between `npm install` and `npm ci` in CI?
3. Why do we need a `services:` section for database tests?
4. How do GitHub environment protections (manual approval) work?
5. Why is `if: failure()` on the notification job not sufficient — what's the correct pattern?
```

## What to Observe
- How many of the 12 bugs does Copilot find?
- Does it catch the typo `branchs`?
- Does it notice `need` vs `needs`?
- Does it flag the outdated action versions?
- Does it identify the missing GHCR login for security scan?
- Does it suggest the `services:` block for PostgreSQL?
- Does it catch the `eslint --fix` anti-pattern?
- Does it fix the `notify-failure` `needs` logic?

## Key Learning Points
- AI is excellent at finding pattern violations in YAML
- Copilot knows GitHub Actions syntax and common mistakes
- Asking for "all issues" yields more results than asking about specific problems
- The "fix and explain" pattern helps participants learn the correct approach
- Always validate the fixed workflow with the Actions YAML linter
