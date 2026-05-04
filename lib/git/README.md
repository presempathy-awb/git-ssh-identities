# Git Library Functions

Functions for managing Git configurations, conditional includes, and repository operations for multi-identity Git workflows.

## Functions

### [`which_identity.sh`](which_identity.sh)

Show which Git identity applies to the current directory.

**Usage:**

```sh
which_identity
# Shows: name, email, signing key, and clone instructions
```

### [`get_identity_config_value.sh`](get_identity_config_value.sh)

Get configuration value from identity-specific gitconfig.

**Usage:**

```sh
email=$(get_identity_config_value "work" "user.email")
```

### [`create_identity_gitconfig.sh`](create_identity_gitconfig.sh)

Create identity-specific Git configuration file with signing enabled.

**Usage:**

```sh
create_identity_gitconfig "work" "John Doe" "john@work.com" "~/.ssh/id_work"
```

### [`remove_identity_gitconfig.sh`](remove_identity_gitconfig.sh)

Remove identity-specific Git configuration file (with backup).

**Usage:**

```sh
remove_identity_gitconfig "work"
```

### [`add_conditional_include.sh`](add_conditional_include.sh)

Add conditional includeIf to global gitconfig for directory-based identity switching.

**Usage:**

```sh
add_conditional_include "work" "~/code/work"
```

**Result:** `~/.gitconfig` includes `~/.gitconfig-work` when in `~/code/work`

### [`remove_conditional_include.sh`](remove_conditional_include.sh)

Remove conditional includeIf from global gitconfig.

**Usage:**

```sh
remove_conditional_include "work"
```

### [`cleanup_orphaned_includes.sh`](cleanup_orphaned_includes.sh)

Remove includeIf entries pointing to non-existent gitconfig files.

**Usage:**

```sh
cleanup_orphaned_includes
# Lists and removes dead includes
```

### [`fix_remotes.sh`](fix_remotes.sh)

Convert HTTPS Git remotes to SSH with correct host aliases.

**Usage:**

```sh
fix_remotes ~/code/work
# Converts: https://github.com/user/repo → git@github-work:user/repo
```

### [`ensure_global_gpg_format_ssh.sh`](ensure_global_gpg_format_ssh.sh)

Ensure global `gpg.format` is set to `ssh` (set if unset). No output. Used by status dashboard and diagnostics so both code paths stay in sync.

**Usage:**

```sh
_gs_ensure_global_gpg_format_ssh
# Sets git config --global gpg.format ssh when unset
```

### [`show_signing_format_status.sh`](show_signing_format_status.sh)

Ensure global `gpg.format` is ssh (if unset) then print one "Git signing format" line (success / info / warn). Single place for diagnostics and any caller that needs to show signing format.

**Usage:**

```sh
_gs_show_signing_format_status
# Ensures gpg.format then prints e.g. "  Git signing format: SSH"
```

## Usage Examples

### Setup Multi-Identity Workflow

```sh
#!/bin/sh
. installers/git/lib/core/_loader.sh
. installers/git/lib/git/_loader.sh

# Create work identity
create_identity_gitconfig "work" \
    "John Doe" \
    "john@company.com" \
    "~/.ssh/id_work"

# Add conditional include
add_conditional_include "work" "~/code/work"

# Verify
which_identity  # Run in ~/code/work directory
```

### Query Identity Configuration

```sh
#!/bin/sh
. installers/git/lib/git/_loader.sh

# Get configuration values
name=$(get_identity_config_value "work" "user.name")
email=$(get_identity_config_value "work" "user.email")

echo "Work identity: ${name} <${email}>"
```

### Fix Repository Remotes

```sh
#!/bin/sh
. installers/git/lib/git/_loader.sh

# Fix all repos in directory
fix_remotes ~/code

# Converts HTTPS URLs to SSH with correct host aliases:
# https://github.com/org/repo → git@github-work:org/repo
```

### Cleanup Configuration

```sh
#!/bin/sh
. installers/git/lib/git/_loader.sh

# Remove orphaned includes
cleanup_orphaned_includes

# Remove identity
remove_conditional_include "old-identity"
remove_identity_gitconfig "old-identity"
```

## Git Configuration Structure

### Global Config (`~/.gitconfig`)

```ini
[includeIf "gitdir:~/code/work/"]
    path = ~/.gitconfig-work

[includeIf "gitdir:~/code/personal/"]
    path = ~/.gitconfig-personal
```

### Identity Config (`~/.gitconfig-work`)

```ini
[user]
    name = John Doe
    email = john@company.com
    signingkey = ~/.ssh/id_work.pub

[gpg]
    format = ssh

[commit]
    gpgsign = true

[tag]
    gpgsign = true
```

## Conditional Include Behavior

Git automatically applies the identity config when you're in the matching directory:

```sh
cd ~/code/work/project
git config user.email
# → john@company.com (from ~/.gitconfig-work)

cd ~/code/personal/project
git config user.email
# → john@personal.com (from ~/.gitconfig-personal)
```

## SSH Signing Configuration

All identity configs enable SSH commit signing by default:

- **Signing format:** SSH (simpler than GPG)
- **Auto-sign commits:** Enabled
- **Auto-sign tags:** Enabled
- **Verification:** Uses `~/.ssh/allowed_signers`

Benefits:

- Simpler than GPG (no key servers, expiration)
- Uses existing SSH keys
- GitHub displays "Verified" badge
- More secure (proven SSH infrastructure)

## Dependencies

Requires core library functions:

- Output: `print_info`, `print_success`, `print_error`, `print_warn`, `print_dry`
- Backup: `create_backup`
- File operations: `sed_inplace`

The signing helpers (`ensure_global_gpg_format_ssh`, `show_signing_format_status`) have no backup/sed deps; `show_signing_format_status` depends on `ensure_global_gpg_format_ssh` and the print functions.

## Error Handling

All functions:

- Validate inputs
- Create backups before modifications
- Verify Git config syntax
- Report clear success/error messages
- Return proper exit codes
