# Backup Library Functions

Automated backup and restore functions for SSH and Git configuration files with timestamped backups and rollback capabilities.

## Overview

The backup library provides comprehensive backup and restore functionality for:

- SSH configuration files (`~/.ssh/config`)
- Git configuration files (`~/.gitconfig` and `~/.gitconfig-*`)
- Timestamped backup files for easy rollback
- Automatic old backup cleanup

## Functions

### Layer 1: Simple Lookups

#### [`get_latest_backup.sh`](get_latest_backup.sh)

Get the most recent backup file path for a given backup type.

**Usage:**

```sh
latest=$(get_latest_backup "ssh_config")
```

**Parameters:**

- `backup_type` - Type of backup (e.g., "ssh_config", "gitconfig")

**Returns:** Path to most recent backup file, or empty if none found

### Layer 2: Display Functions

#### [`list_backups.sh`](list_backups.sh)

List all available backups with timestamps and file sizes.

**Usage:**

```sh
list_backups
```

**Output:** Table showing backup type, timestamp, and file size

### Layer 3: Backup Creation

#### [`create_backup.sh`](create_backup.sh)

Create a timestamped backup of a file.

**Usage:**

```sh
create_backup "/path/to/file" "backup_type"
```

**Parameters:**

- `source_file` - File to backup
- `backup_type` - Identifier for backup (used in filename)

**Creates:** `~/.ssh/.backups/{backup_type}_{timestamp}`

### Layer 4: Cleanup

#### [`cleanup_old_backups.sh`](cleanup_old_backups.sh)

Remove backups older than specified days, keeping minimum number.

**Usage:**

```sh
cleanup_old_backups 30 5  # Keep backups < 30 days, minimum 5 backups
```

**Parameters:**

- `days` - Delete backups older than this many days
- `min_keep` - Minimum number of backups to keep regardless of age

### Layer 5: Restore Functions

#### [`restore_ssh_config.sh`](restore_ssh_config.sh)

Restore SSH configuration from most recent backup.

**Usage:**

```sh
restore_ssh_config
```

**Interactive:** Prompts for confirmation before restoring

#### [`restore_git_config.sh`](restore_git_config.sh)

Restore Git configuration from most recent backup.

**Usage:**

```sh
restore_git_config
```

**Interactive:** Prompts for confirmation before restoring

### Layer 6: High-Level Workflow

#### [`restore_latest_backup.sh`](restore_latest_backup.sh)

Interactive restore workflow with backup listing and selection.

**Usage:**

```sh
restore_latest_backup
```

**Features:**

- Lists all available backups
- Prompts for confirmation
- Restores both SSH and Git configs
- Reports success/failure

## Usage Examples

### Create a Backup

```sh
#!/bin/sh
. installers/git/lib/core/_loader.sh
. installers/git/lib/backup/_loader.sh

# Backup SSH config
create_backup ~/.ssh/config "ssh_config"

# Backup Git config
create_backup ~/.gitconfig "gitconfig"
```

### Restore from Backup

```sh
#!/bin/sh
. installers/git/lib/core/_loader.sh
. installers/git/lib/backup/_loader.sh

# Interactive restore (recommended)
restore_latest_backup

# Or restore specific files
restore_ssh_config
restore_git_config
```

### List and Clean Backups

```sh
#!/bin/sh
. installers/git/lib/core/_loader.sh
. installers/git/lib/backup/_loader.sh

# List all backups
list_backups

# Clean old backups (keep last 30 days, minimum 5 backups)
cleanup_old_backups 30 5
```

### Get Latest Backup Programmatically

```sh
#!/bin/sh
. installers/git/lib/core/_loader.sh
. installers/git/lib/backup/_loader.sh

# Get latest SSH config backup
latest=$(get_latest_backup "ssh_config")
if [ -n "${latest}" ]; then
    echo "Latest backup: ${latest}"
    echo "Created: $(get_file_mtime_human "${latest}")"
fi
```

## Backup Storage

Backups are stored in: `~/.ssh/.backups/`

### Filename Format

```bash
{backup_type}_{timestamp}
```

Examples:

- `ssh_config_20260130_030145`
- `gitconfig_20260130_030145`
- `gitconfig-work_20260130_030145`

### Directory Structure

```bash
~/.ssh/.backups/
├── ssh_config_20260129_120000
├── ssh_config_20260130_030145
├── gitconfig_20260129_120000
├── gitconfig_20260130_030145
├── gitconfig-work_20260129_120000
└── gitconfig-personal_20260129_120000
```

## Dependencies

Requires core library functions:

- Output: `print_info`, `print_success`, `print_error`, `print_warn`, `print_dry`, `print_debug`, `print_header`
- Input: `prompt_yn`
- File operations: `get_file_mtime_human`, `create_backup`

## Error Handling

All functions follow consistent error handling:

1. **Validation:** Check for required files and permissions
2. **Confirmation:** Prompt before destructive operations
3. **Reporting:** Clear success/error messages
4. **Return codes:** 0 for success, non-zero for failure

## Best Practices

### 1. Always Backup Before Changes

```sh
# Create backup before modifying config
create_backup ~/.ssh/config "ssh_config"
# ... make changes ...
```

### 2. Regular Cleanup

```sh
# Run weekly to keep backup directory clean
cleanup_old_backups 30 5
```

### 3. Test Restore in Dry-Run Mode

```sh
GIT_SETUP_DRY_RUN=true restore_latest_backup
```

### 4. Verify Backups

```sh
# List backups to verify they exist
list_backups

# Check latest backup
latest=$(get_latest_backup "ssh_config")
[ -n "${latest}" ] && echo "Backup exists"
```

## Integration with Main Script

The git-setup.sh script automatically:

- Creates backups before any config modifications
- Offers restore option via `--restore` flag
- Cleans old backups during maintenance operations

## Security Notes

- Backup files preserve original permissions
- Backups stored in hidden directory (`.backups`)
- Sensitive data (private keys) should be backed up separately
- Restore operations require user confirmation

## Troubleshooting

### No Backups Found

```txt
Error: No backups found for type: ssh_config
```

**Solutions:**

1. Check backup directory exists: `ls -la ~/.ssh/.backups`
2. Verify backup type name matches created backups
3. Create initial backup: `create_backup ~/.ssh/config "ssh_config"`

### Permission Denied

```txt
Error: Permission denied writing backup
```

**Solutions:**

1. Check directory permissions: `ls -ld ~/.ssh/.backups`
2. Fix permissions: `chmod 700 ~/.ssh/.backups`
3. Verify disk space: `df -h ~`

### Old Backups Not Cleaned

**Possible causes:**

1. `min_keep` parameter prevents deletion
2. Backups within retention period
3. Run with explicit parameters: `cleanup_old_backups 0 1`
