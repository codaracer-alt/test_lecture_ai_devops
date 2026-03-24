# Example 02 – Converting Bash Automation to Python

## Objective
Use GitHub Copilot to convert a Bash log-rotation script into a well-structured Python script with proper argument parsing, logging, and error handling.

## Context
The file `rotate-logs.sh` handles log rotation:
- Compresses logs older than 7 days
- Deletes compressed logs older than 30 days
- Has special handling for access logs (size-based)
- Generates a summary report

The script works but is hard to test, extend, and maintain in Bash.

## Prompts to Use with Copilot

### Prompt 1 – Direct Conversion
```
Convert this rotate-logs.sh Bash script to Python 3. Requirements:
- Use argparse for command-line arguments (log directory, max age, compress age)
- Use pathlib for all file operations
- Use the logging module instead of echo
- Use gzip module for compression
- Maintain all the same functionality including the access log handling and report generation
```

### Prompt 2 – Add Structure
```
Refactor the converted Python script to:
1. Use a class-based design with a LogRotator class
2. Add type hints to all functions
3. Add a --dry-run flag that shows what would happen without making changes
4. Add a --config flag that reads settings from a YAML file
5. Return a dataclass with rotation statistics instead of printing directly
```

### Prompt 3 – Error Handling & Testing Hook
```
Add proper exception handling:
- FileNotFoundError for missing log directories
- PermissionError for files that can't be compressed/deleted
- Generate a structured JSON report alongside the text report
What would a pytest test suite look like for this script?
```

## What to Observe
- Does Copilot use `pathlib.Path` instead of `os.path`?
- Does it use `argparse` with proper help text?
- How does it handle the Bash `stat` and `find` equivalents?
- Does the Python version have better error handling?
- Is the code more testable than the Bash version?
- Does it preserve the size-based logic for access logs?

## Expected Python Features
- `import argparse, pathlib, gzip, logging, shutil`
- `pathlib.Path.glob()` or `Path.rglob()` instead of `find`
- `Path.stat().st_mtime` for age checking
- `gzip.open()` for compression
- Structured `RotationReport` dataclass
- `if __name__ == "__main__":` entry point
