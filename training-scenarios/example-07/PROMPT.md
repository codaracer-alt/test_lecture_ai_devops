# Example 07 – Generating Test Cases for Utility Functions

## Objective
Use GitHub Copilot to generate a comprehensive `pytest` test suite for a Python DevOps utility library.

## Context
The file `devops_utils.py` contains 10 utility functions commonly used in DevOps automation:
1. `parse_log_line()` – Parse structured log lines
2. `filter_logs_by_level()` – Filter by severity
3. `calculate_file_checksum()` – File hash calculation
4. `compare_directories()` – Directory diff
5. `parse_env_file()` – .env file parser
6. `merge_json_configs()` – Deep merge JSON configs
7. `wait_for_service()` – TCP health check
8. `find_stale_files()` – Find old files
9. `sanitize_container_name()` – Docker name sanitization
10. `generate_docker_compose_env()` – .env file generator

## Prompts to Use with Copilot

### Prompt 1 – Generate Basic Tests
```
Generate a comprehensive pytest test suite for all functions in devops_utils.py.

For each function, include:
- Happy path tests
- Edge cases (empty input, None values, boundary conditions)
- Error cases (invalid input, file not found, etc.)

Use pytest fixtures for common test data. Use tmp_path for file-based tests.
```

### Prompt 2 – Add Advanced Testing Patterns
```
Enhance the test suite with:
1. Parametrized tests (@pytest.mark.parametrize) for parse_log_line with multiple log formats
2. Mock the socket module for wait_for_service tests (test timeout, success, connection refused)
3. Use pytest.raises for expected exceptions in parse_env_file
4. Add property-based tests using hypothesis for sanitize_container_name
5. Add tests that verify calculate_file_checksum with known SHA256 values
```

### Prompt 3 – Test Coverage Analysis
```
Review the test suite and identify:
1. Which code paths are NOT covered?
2. What edge cases are missing?
3. Are there any race conditions or timing issues in the tests?
4. Suggest additional tests for compare_directories with symlinks, empty dirs, and permission errors
5. Generate a conftest.py with shared fixtures
```

## What to Observe
- Does Copilot generate tests for ALL 10 functions?
- Are edge cases covered (empty strings, empty lists, missing files)?
- Does it use `tmp_path` fixture for file operations?
- Does it properly mock `socket` for `wait_for_service`?
- Are parametrized tests used for functions with multiple input patterns?
- Does it generate a `conftest.py`?
- Are the assertions specific (not just `assert result is not None`)?

## Expected Test Coverage Areas
- `parse_log_line`: valid lines, malformed lines, missing metadata, different levels
- `filter_logs_by_level`: each level, empty input, invalid level
- `calculate_file_checksum`: known checksums, different algorithms, missing file
- `compare_directories`: same dirs, disjoint dirs, nested structure
- `parse_env_file`: comments, quotes, inline comments, invalid lines, missing file
- `merge_json_configs`: nested merge, override behavior, empty configs
- `wait_for_service`: immediate success, timeout, intermittent
- `find_stale_files`: old/new files, extension filtering, empty directory
- `sanitize_container_name`: special characters, empty string, already valid
- `generate_docker_compose_env`: multiple services, empty services, file creation
