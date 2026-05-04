# File Operations Library

POSIX-compliant file and system utility functions for network checking, temp file management, and cross-platform file operations.

## Functions

### [`check_network.sh`](check_network.sh)

Check if network connectivity is available by testing multiple endpoints.

**Usage:**

```sh
if check_network; then
    echo "Network available"
fi
```

**Tests:** github.com, api.github.com, 1.1.1.1 (with 5s timeout)

### [`cleanup_temp_files.sh`](cleanup_temp_files.sh)

Clean up all tracked temporary files and directories on script exit.

**Usage:**

```sh
trap cleanup_temp_files EXIT INT TERM
```

**Cleanup:** Removes files tracked in `_GS_TEMP_FILES` variable

### [`ensure_directories.sh`](ensure_directories.sh)

Ensure required directories exist with proper permissions.

**Usage:**

```sh
ensure_directories  # Creates ~/.ssh, ~/.ssh/.backups, ~/logs/andzsh
```

**Permissions:** 700 for SSH, 755 for logs

### [`get_file_mtime_human.sh`](get_file_mtime_human.sh)

Get file modification time in human-readable format.

**Usage:**

```sh
timestamp=$(get_file_mtime_human "/path/to/file")
# Output: 2026-01-30 03:00:00
```

**Platform:** Works on both GNU and BSD systems

### [`get_file_mtime.sh`](get_file_mtime.sh)

Get file modification time as Unix timestamp.

**Usage:**

```sh
timestamp=$(get_file_mtime "/path/to/file")
# Output: 1738206000
```

### [`get_file_perms.sh`](get_file_perms.sh)

Get file permissions as octal number.

**Usage:**

```sh
perms=$(get_file_perms "/path/to/file")
# Output: 600, 644, 700, etc.
```

### [`has_gnu_stat.sh`](has_gnu_stat.sh)

Detect if GNU stat is available (vs BSD stat).

**Usage:**

```sh
if has_gnu_stat; then
    stat -c %Y file
else
    stat -f %m file
fi
```

### [`mktemp_tracked.sh`](mktemp_tracked.sh)

Create temporary file/directory and track for automatic cleanup.

**Usage:**

```sh
temp_file=$(mktemp_tracked)
echo "data" > "${temp_file}"
# Automatically cleaned up on exit
```

### [`require_network.sh`](require_network.sh)

Require network connectivity or exit with error.

**Usage:**

```sh
require_network "GitHub API operations"
# Exits if network unavailable
```

### [`timeout.sh`](timeout.sh)

Execute command with timeout (uses timeout or gtimeout if available).

**Usage:**

```sh
timeout 10 command arg1 arg2
# Kills command after 10 seconds
```

## Usage Examples

### Network Operations

```sh
#!/bin/sh
. installers/git/lib/file/_loader.sh

if check_network; then
    curl https://api.github.com/user
else
    echo "Network unavailable"
    exit 1
fi
```

### Temp File Management

```sh
#!/bin/sh
. installers/git/lib/file/_loader.sh

trap cleanup_temp_files EXIT

temp_dir=$(mktemp_tracked -d)
temp_file=$(mktemp_tracked)

echo "data" > "${temp_file}"
# Automatically cleaned up on exit
```

### Cross-Platform File Stats

```sh
#!/bin/sh
. installers/git/lib/file/_loader.sh

file="/etc/hosts"

perms=$(get_file_perms "${file}")
mtime=$(get_file_mtime "${file}")
mtime_human=$(get_file_mtime_human "${file}")

echo "Permissions: ${perms}"
echo "Modified: ${mtime_human} (${mtime})"
```

## Dependencies

Minimal external dependencies:

- `curl` for network checking
- `stat` for file operations
- `mktemp` for temporary files
- `timeout` or `gtimeout` (optional) for command timeout

## Platform Compatibility

All functions detect and adapt to platform differences:

- **GNU vs BSD stat**: Auto-detected, correct flags used
- **timeout availability**: Falls back to no timeout if unavailable
- **Network endpoints**: Tests multiple hosts for reliability
