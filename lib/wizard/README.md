# Wizard Library Functions

Interactive setup wizard functions for multi-identity Git configuration.

## Functions

### [`run_wizard.sh`](run_wizard.sh)

Main interactive setup wizard that guides users through complete identity configuration.

**Usage:**

```sh
run_wizard
```

**Features:**

- Dependency checking and installation
- Multiple identity setup
- SSH key discovery or generation
- Git config creation
- GitHub API integration
- Connection testing

### [`setup_identity.sh`](setup_identity.sh)

Setup a single Git identity with SSH key and configuration.

**Usage:**

```sh
setup_identity "work" "false" "true"
# Args: context, is_default, has_existing_keys
```

**Configures:**

- SSH key (existing or new)
- Git configuration file
- Conditional includes
- GitHub key upload (optional)

### [`print_wizard_summary.sh`](print_wizard_summary.sh)

Display setup completion summary with all configured identities.

**Usage:**

```sh
print_wizard_summary contexts_file keys_file default_context
```

### [`print_github_token_instructions.sh`](print_github_token_instructions.sh)

Display instructions for creating GitHub Personal Access Token.

**Usage:**

```sh
print_github_token_instructions
```

### [`print_manual_key_instructions.sh`](print_manual_key_instructions.sh)

Display instructions for manually adding SSH key to GitHub.

**Usage:**

```sh
print_manual_key_instructions "/path/to/key"
```

## Wizard Workflow

1. **Dependency Check** - Verify git, ssh-keygen, curl
2. **Network Check** - Test GitHub connectivity
3. **SSH Key Discovery** - Scan for existing keys
4. **Identity Count** - Prompt for number of identities
5. **Default Selection** - Choose default identity
6. **Per-Identity Setup:**
   - Name and email
   - Code directory
   - SSH key selection/generation
   - Git config creation
   - GitHub token (optional)
   - Key upload (optional)
7. **Verification** - Test SSH connections
8. **Summary** - Display configuration

## Usage Example

```sh
#!/bin/sh
. installers/git/lib/core/_loader.sh
. installers/git/lib/wizard/_loader.sh

# Run full wizard
run_wizard

# Or setup single identity manually
setup_identity "work" "true" "false"
```

## Interactive Prompts

The wizard guides users through:

- Context names (work, personal, etc.)
- Display names for commits
- Email addresses
- Code directories
- SSH key selection
- GitHub PAT (optional)
- Confirmation steps

## Dependencies

Requires multiple library functions:

- Core: print*\*, prompt*_, log\__
- SSH: generate_ssh_key, add_ssh_host_entry, setup_allowed_signers
- Git: create_identity_gitconfig, add_conditional_include
- GitHub: upload_key_to_github, test_github_auth, get_github_username
