# SSH Library Functions

This directory contains modular POSIX-compliant shell functions for SSH key and configuration management. Each function is organized as single-function-per-file with documented dependencies.

## Architecture

- **15 function files** organized into 6 dependency layers
- **Single-function-per-file** design for modularity
- **POSIX-compliant** for maximum portability
- **Comprehensive error handling** with input validation and propagation
- **Depends on core library** for utilities (logging, prompts, file operations)

## Using the Loader

The [`_loader.sh`](_loader.sh) script provides three modes of operation:

### 1. Load All Functions

Source the loader to load all 15 functions in correct dependency order:

```sh
# Load core library first (required)
. /path/to/installers/git/lib/core/_loader.sh
load_all_core_functions

# Then load SSH library
. /path/to/installers/git/lib/ssh/_loader.sh
load_all_ssh_functions
```

This is the fastest approach when you need multiple SSH functions.

### 2. List Available Functions

Display all available functions organized by dependency layer:

```sh
. /path/to/installers/git/lib/ssh/_loader.sh
list_ssh_functions
```

Output shows 6 layers from foundational (globals) to high-level (config management, signing).

### 3. Selective Loading with Auto-Dependencies

Load only specific functions you need - dependencies are automatically resolved:

```sh
# Load core library first
. /path/to/installers/git/lib/core/_loader.sh
load_all_core_functions

# Load SSH library
. /path/to/installers/git/lib/ssh/_loader.sh

# Load a single function (+ its dependencies)
load_ssh_function "generate_ssh_key"
# Automatically loads: ssh_globals

# Load another function
load_ssh_function "add_ssh_host_entry"
# Automatically loads: extract_non_andzsh_config, validate_ssh_config
```

Each function file declares its dependencies in a header comment:

```sh
# Dependencies: ssh_globals.sh, extract_non_andzsh_config.sh
```

## Function Categories

### Layer 1: Global Variables

- [`ssh_globals.sh`](ssh_globals.sh) - SSH-related constants and paths

### Layer 2: Key Discovery

- [`discover_existing_keys.sh`](discover_existing_keys.sh) - Scan `~/.ssh` for existing keys
- [`get_key_count.sh`](get_key_count.sh) - Count discovered keys
- [`get_key_at_index.sh`](get_key_at_index.sh) - Retrieve key path by index

### Layer 3: Key Selection

- [`select_key.sh`](select_key.sh) - Interactive key selection interface

### Layer 4: Key Generation

- [`generate_ssh_key.sh`](generate_ssh_key.sh) - Generate Ed25519 SSH keys

### Layer 5: Config Management

- [`extract_non_andzsh_config.sh`](extract_non_andzsh_config.sh) - Preserve non-andzsh config sections
- [`validate_ssh_config.sh`](validate_ssh_config.sh) - Validate SSH config syntax
- [`init_ssh_config.sh`](init_ssh_config.sh) - Initialize SSH config with andzsh markers
- [`add_ssh_host_entry.sh`](add_ssh_host_entry.sh) - Add host entry to config
- [`remove_ssh_host_entry.sh`](remove_ssh_host_entry.sh) - Remove host entry from config

### Layer 6: Security & Signing

- [`setup_known_hosts.sh`](setup_known_hosts.sh) - Configure GitHub known hosts
- [`fix_permissions.sh`](fix_permissions.sh) - Fix SSH directory and file permissions
- [`setup_allowed_signers.sh`](setup_allowed_signers.sh) - Configure Git commit signing
- [`remove_from_allowed_signers.sh`](remove_from_allowed_signers.sh) - Remove signing keys

## Core Library Dependency

**Important**: Most SSH functions depend on core library functions. You must load the core library before using SSH functions:

```sh
# Required sequence
. /path/to/installers/git/lib/core/_loader.sh
load_all_core_functions  # or load_core_function as needed

. /path/to/installers/git/lib/ssh/_loader.sh
load_ssh_function "generate_ssh_key"
```

Common core dependencies:

- **Logging**: `log`, `log_info`, `log_warn`, `log_error`
- **Output**: `print_success`, `print_error`, `print_info`
- **Input**: `prompt`, `prompt_yn`, `prompt_choice`
- **Files**: `sed_inplace`, `sed_delete`, `sed_delete_block`
- **Platform**: `is_macos`, `is_linux`

## Usage Examples

### Generate a New SSH Key

```sh
#!/bin/sh

# Load libraries
. "$(dirname "$0")/lib/core/_loader.sh"
load_all_core_functions

. "$(dirname "$0")/lib/ssh/_loader.sh"
load_ssh_function "generate_ssh_key"

# Generate key
email="user@example.com"
context="work"
key_path="${HOME}/.ssh/id_ed25519_work"

if generate_ssh_key "${email}" "${context}" "${key_path}"; then
    print_success "SSH key generated successfully"
else
    print_error "Failed to generate SSH key"
    exit 1
fi
```

### Select Existing SSH Key

```sh
#!/bin/sh

# Load libraries
. "$(dirname "$0")/lib/core/_loader.sh"
load_all_core_functions

. "$(dirname "$0")/lib/ssh/_loader.sh"
load_ssh_function "select_key"

# Discover and select
discover_existing_keys

if select_key; then
    selected_key="${SSH_SELECTED_KEY}"
    print_success "Selected key: ${selected_key}"
else
    print_error "No key selected"
    exit 1
fi
```

### Manage SSH Config

```sh
#!/bin/sh

# Load libraries
. "$(dirname "$0")/lib/core/_loader.sh"
load_all_core_functions

. "$(dirname "$0")/lib/ssh/_loader.sh"
load_ssh_function "add_ssh_host_entry"

# Initialize config
config_file="${HOME}/.ssh/config"
init_ssh_config "${config_file}"

# Add host entry
add_ssh_host_entry "github-work" "github.com" "${HOME}/.ssh/id_ed25519_work" "work"
print_success "SSH config updated"
```

### Fix SSH Permissions

```sh
#!/bin/sh

# Load libraries
. "$(dirname "$0")/lib/core/_loader.sh"
load_all_core_functions

. "$(dirname "$0")/lib/ssh/_loader.sh"
load_ssh_function "fix_permissions"

# Fix all SSH permissions
if fix_permissions; then
    print_success "SSH permissions fixed"
else
    print_error "Failed to fix permissions"
    exit 1
fi
```

## Error Handling

All functions follow consistent error handling patterns:

1. **Input Validation**: Check for required parameters

   ```sh
   [ -z "${email}" ] && { log_error "Email required"; return 1; }
   ```

2. **Command Validation**: Verify required commands exist

   ```sh
   command -v ssh-keygen >/dev/null 2>&1 || { log_error "ssh-keygen not found"; return 1; }
   ```

3. **Error Propagation**: Chain commands with `||`

   ```sh
   ssh-keygen -t ed25519 -C "${email}" -f "${key_path}" -N "" || return 1
   ```

4. **Return Codes**: 0 for success, non-zero for failure

## SSH Configuration Format

The library manages SSH config with markers to separate git-identities-managed sections from user sections:

```ssh-config
# BEGIN ANDZSH MANAGED SSH CONFIG
# This section is automatically managed by andzsh
# Manual changes will be overwritten

Host github-personal
    HostName github.com
    User git
    IdentityFile ~/.ssh/id_ed25519_personal
    IdentitiesOnly yes
    # Context: personal

Host github-work
    HostName github.com
    User git
    IdentityFile ~/.ssh/id_ed25519_work
    IdentitiesOnly yes
    # Context: work
# END ANDZSH MANAGED SSH CONFIG

# User's custom SSH config below this line
Host example
    HostName example.com
```

The markers ensure that:

- andzsh can update its managed section without affecting user configs
- User configs are preserved during updates
- Config validation prevents syntax errors

## Allowed Signers Format

For Git commit signing, the library manages `~/.ssh/allowed_signers`:

```txt
user@example.com namespaces="git" ssh-ed25519 AAAA... # Context: work
another@example.com namespaces="git" ssh-ed25519 BBBB... # Context: personal
```

Format: `email namespaces="git" <public-key-content> # Context: <context-name>`

## Development Guidelines

When adding new SSH functions:

1. **One function per file** named `function_name.sh`
2. **Document dependencies** including core library deps
3. **Add error handling** with validation and propagation
4. **Update loader** to include in appropriate dependency layer
5. **Test with core library** to ensure compatibility
6. **Handle permissions** - SSH is strict about file permissions

Example function template:

```sh
#!/bin/sh
# Description: Brief description of what this function does
# Dependencies: ssh_globals.sh, <core_lib_functions>
# Usage: function_name arg1 arg2

function_name() {
    _arg1="$1"
    _arg2="$2"
    
    # Input validation
    [ -z "${_arg1}" ] && { log_error "Argument 1 required"; return 1; }
    [ -z "${_arg2}" ] && { log_error "Argument 2 required"; return 1; }
    
    # Command availability check
    command -v required_cmd >/dev/null 2>&1 || {
        log_error "required_cmd not found"
        return 1
    }
    
    # Function logic with error handling
    command "${_arg1}" || return 1
    another_command "${_arg2}" || return 1
    
    log_info "Operation completed successfully"
    return 0
}
```

## Security Considerations

1. **Permissions**: SSH requires strict permissions (700 for ~/.ssh, 600 for keys)
2. **Key Types**: Ed25519 is preferred for security and performance
3. **IdentitiesOnly**: Set to `yes` to prevent SSH agent from trying all keys
4. **Known Hosts**: Verify GitHub fingerprints match official values
5. **Private Keys**: Never log or display private key content

## Testing

Test the SSH loader:

```sh
# Load core library first
. installers/git/lib/core/_loader.sh
load_all_core_functions

# Test listing
. installers/git/lib/ssh/_loader.sh
list_ssh_functions

# Test selective loading
load_ssh_function "discover_existing_keys"
discover_existing_keys
echo "Found ${SSH_KEY_COUNT} keys"

# Test with dependencies
load_ssh_function "add_ssh_host_entry"
# Should automatically load: ssh_globals, extract_non_andzsh_config, validate_ssh_config
```

## Integration with Git Identity Management

These SSH functions integrate with the broader Git identity management system:

1. **Key Discovery**: Finds existing keys for identity selection
2. **Key Generation**: Creates new keys for new identities
3. **Config Management**: Maps contexts to specific SSH keys
4. **Commit Signing**: Enables verified commits with SSH keys
5. **State Persistence**: Works with core library's identity state functions

For complete identity management workflow, see the main Git setup script that orchestrates these functions.
