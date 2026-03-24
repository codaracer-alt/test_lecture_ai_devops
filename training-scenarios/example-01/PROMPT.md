# Example 01 – Refactoring a Shell Script

## Objective
Use GitHub Copilot to refactor a messy deployment script into a clean, maintainable, and safe implementation.

## Context
The file `deploy.sh` is a quick-and-dirty deployment script with several problems:
- Hardcoded server IPs and application name
- No error handling (except one basic check)
- Code duplication (same operation repeated for each server)
- No logging
- Hardcoded Slack webhook URL
- No `set -euo pipefail` safety net
- No usage/help message
- Cleanup not guaranteed on failure

## Prompts to Use with Copilot

### Prompt 1 – Initial Analysis
```
Review this deploy.sh script. List all the issues you find related to:
- Security
- Maintainability
- Error handling
- Code duplication
- Best practices for shell scripting
```

### Prompt 2 – Full Refactor
```
Refactor this deploy.sh script with the following improvements:
1. Add set -euo pipefail
2. Replace hardcoded values with variables or command-line arguments
3. Use arrays and loops instead of repeating commands for each server
4. Add proper error handling with a cleanup trap
5. Add logging with timestamps
6. Add a usage/help function
7. Make the Slack webhook URL an environment variable
8. Add a --dry-run option
```

### Prompt 3 – Follow-up Refinement
```
Add input validation to ensure all required arguments are provided.
Also add a rollback function that restores the previous version if the health check fails.
```

## What to Observe
- Does Copilot identify all the issues?
- Does the refactored script use `set -euo pipefail`?
- Are loops used instead of repetition?
- Is there a `trap` for cleanup?
- How does it handle the `--dry-run` option?
- Does it suggest using environment variables for secrets?

## Expected Improvements
- `set -euo pipefail` at the top
- Functions: `usage()`, `log()`, `deploy_to_server()`, `cleanup()`, `rollback()`
- A `SERVERS` array with a loop
- `trap cleanup EXIT`
- Arguments parsed with `getopts` or `while/case`
- Slack webhook read from `$SLACK_WEBHOOK_URL`
- Exit codes and error messages
