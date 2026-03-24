"""
DevOps Utility Functions

A collection of utility functions commonly used in DevOps automation scripts
for file operations, log parsing, configuration management, and health checking.
"""

import os
import re
import json
import hashlib
import time
from datetime import datetime, timedelta
from typing import Optional
from pathlib import Path


def parse_log_line(line: str) -> Optional[dict]:
    """Parse a structured log line in common log format.
    
    Expected format: [TIMESTAMP] LEVEL: message (key=value, key=value)
    Example: [2024-01-15T10:30:00Z] ERROR: Connection timeout (host=db01, retries=3)
    """
    pattern = r'\[(\d{4}-\d{2}-\d{2}T[\d:]+Z?)\]\s+(DEBUG|INFO|WARN|ERROR|FATAL):\s+(.+?)(?:\s+\((.+)\))?$'
    match = re.match(pattern, line.strip())
    if not match:
        return None
    
    timestamp_str, level, message, metadata_str = match.groups()
    
    result = {
        "timestamp": timestamp_str,
        "level": level,
        "message": message,
        "metadata": {}
    }
    
    if metadata_str:
        for pair in metadata_str.split(","):
            pair = pair.strip()
            if "=" in pair:
                key, value = pair.split("=", 1)
                result["metadata"][key.strip()] = value.strip()
    
    return result


def filter_logs_by_level(log_lines: list[str], min_level: str = "WARN") -> list[dict]:
    """Filter log lines by minimum severity level."""
    level_order = {"DEBUG": 0, "INFO": 1, "WARN": 2, "ERROR": 3, "FATAL": 4}
    min_severity = level_order.get(min_level.upper(), 0)
    
    results = []
    for line in log_lines:
        parsed = parse_log_line(line)
        if parsed and level_order.get(parsed["level"], 0) >= min_severity:
            results.append(parsed)
    return results


def calculate_file_checksum(filepath: str, algorithm: str = "sha256") -> str:
    """Calculate checksum of a file using specified algorithm."""
    hash_func = hashlib.new(algorithm)
    with open(filepath, "rb") as f:
        for chunk in iter(lambda: f.read(8192), b""):
            hash_func.update(chunk)
    return hash_func.hexdigest()


def compare_directories(dir_a: str, dir_b: str) -> dict:
    """Compare two directories and return differences.
    
    Returns dict with keys: only_in_a, only_in_b, different, identical
    """
    files_a = set()
    files_b = set()
    
    for root, _, files in os.walk(dir_a):
        for f in files:
            rel_path = os.path.relpath(os.path.join(root, f), dir_a)
            files_a.add(rel_path)
    
    for root, _, files in os.walk(dir_b):
        for f in files:
            rel_path = os.path.relpath(os.path.join(root, f), dir_b)
            files_b.add(rel_path)
    
    only_in_a = files_a - files_b
    only_in_b = files_b - files_a
    common = files_a & files_b
    
    different = set()
    identical = set()
    
    for f in common:
        checksum_a = calculate_file_checksum(os.path.join(dir_a, f))
        checksum_b = calculate_file_checksum(os.path.join(dir_b, f))
        if checksum_a != checksum_b:
            different.add(f)
        else:
            identical.add(f)
    
    return {
        "only_in_a": sorted(only_in_a),
        "only_in_b": sorted(only_in_b),
        "different": sorted(different),
        "identical": sorted(identical)
    }


def parse_env_file(filepath: str) -> dict:
    """Parse a .env file into a dictionary.
    
    Supports:
    - Comments (lines starting with #)
    - Empty lines
    - Quoted values (single and double)
    - Inline comments after values
    - Multiline values are NOT supported
    """
    env_vars = {}
    with open(filepath, "r") as f:
        for line_num, line in enumerate(f, 1):
            line = line.strip()
            if not line or line.startswith("#"):
                continue
            
            if "=" not in line:
                raise ValueError(f"Invalid format at line {line_num}: {line}")
            
            key, value = line.split("=", 1)
            key = key.strip()
            value = value.strip()
            
            # Remove inline comments (not inside quotes)
            if value and value[0] not in ('"', "'"):
                value = value.split("#")[0].strip()
            
            # Remove surrounding quotes
            if len(value) >= 2 and value[0] == value[-1] and value[0] in ('"', "'"):
                value = value[1:-1]
            
            env_vars[key] = value
    
    return env_vars


def merge_json_configs(*config_files: str) -> dict:
    """Merge multiple JSON configuration files with deep merge.
    
    Later files override earlier ones. Nested dicts are merged recursively.
    Lists are replaced, not appended.
    """
    def deep_merge(base: dict, override: dict) -> dict:
        result = base.copy()
        for key, value in override.items():
            if key in result and isinstance(result[key], dict) and isinstance(value, dict):
                result[key] = deep_merge(result[key], value)
            else:
                result[key] = value
        return result
    
    merged = {}
    for config_file in config_files:
        with open(config_file, "r") as f:
            config = json.load(f)
        merged = deep_merge(merged, config)
    
    return merged


def wait_for_service(host: str, port: int, timeout: int = 30, interval: int = 2) -> bool:
    """Wait for a TCP service to become available.
    
    Returns True if the service responds within the timeout, False otherwise.
    """
    import socket
    
    deadline = time.time() + timeout
    while time.time() < deadline:
        try:
            sock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
            sock.settimeout(interval)
            sock.connect((host, port))
            sock.close()
            return True
        except (socket.timeout, ConnectionRefusedError, OSError):
            time.sleep(interval)
    
    return False


def find_stale_files(directory: str, max_age_days: int = 30, 
                     extensions: Optional[list[str]] = None) -> list[dict]:
    """Find files older than max_age_days in a directory.
    
    Returns list of dicts with path, size_bytes, age_days, last_modified.
    """
    cutoff = datetime.now() - timedelta(days=max_age_days)
    stale = []
    
    for root, _, files in os.walk(directory):
        for filename in files:
            if extensions:
                if not any(filename.endswith(ext) for ext in extensions):
                    continue
            
            filepath = os.path.join(root, filename)
            stat = os.stat(filepath)
            modified = datetime.fromtimestamp(stat.st_mtime)
            
            if modified < cutoff:
                age = (datetime.now() - modified).days
                stale.append({
                    "path": filepath,
                    "size_bytes": stat.st_size,
                    "age_days": age,
                    "last_modified": modified.isoformat()
                })
    
    return sorted(stale, key=lambda x: x["age_days"], reverse=True)


def sanitize_container_name(name: str) -> str:
    """Sanitize a string to be a valid Docker container name.
    
    Docker container names must match [a-zA-Z0-9][a-zA-Z0-9_.-]
    """
    # Replace invalid characters with hyphens
    sanitized = re.sub(r'[^a-zA-Z0-9_.-]', '-', name)
    # Remove leading non-alphanumeric characters
    sanitized = re.sub(r'^[^a-zA-Z0-9]+', '', sanitized)
    # Remove trailing hyphens/dots
    sanitized = sanitized.rstrip('-.')
    # Collapse multiple hyphens
    sanitized = re.sub(r'-+', '-', sanitized)
    
    return sanitized or "container"


def generate_docker_compose_env(services: dict, output_file: str = ".env") -> str:
    """Generate a .env file for Docker Compose from service definitions.
    
    services: dict mapping service names to their env var dicts
    Returns the content written to the file.
    """
    lines = [f"# Auto-generated environment file", f"# Generated at: {datetime.now().isoformat()}", ""]
    
    for service_name, env_vars in sorted(services.items()):
        lines.append(f"# --- {service_name} ---")
        for key, value in sorted(env_vars.items()):
            prefix = service_name.upper().replace("-", "_")
            lines.append(f"{prefix}_{key}={value}")
        lines.append("")
    
    content = "\n".join(lines)
    Path(output_file).write_text(content)
    return content
