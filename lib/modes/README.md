# Modes Library Functions

Command-line mode handlers for git-setup.sh operations (--list, --add, --remove, etc.).

## Overview

Each function implements a specific command-line mode/operation for the main script. These are high-level orchestration functions that combine multiple library functions to accomplish user tasks.

## Mode Functions

### [`show_help.sh`](show_help.sh)

Display help message with all available options.

### [`list_identities.sh`](list_identities.sh)

List all configured Git identities with details (--list mode).

### [`show_status_dashboard.sh`](show_status_dashboard.sh)

Show status dashboard with connection tests (--status mode, default mode). Uses shared git helper `ensure_global_gpg_format_ssh` so global signing format is set when identities exist.

### [`add_single_identity.sh`](add_single_identity.sh)

Add a new identity without full wizard (--add mode).

### [`remove_single_identity.sh`](remove_single_identity.sh)

Remove an existing identity (--remove mode).

### [`rotate_identity_key.sh`](rotate_identity_key.sh)

Rotate/regenerate SSH key for identity (--rotate mode).

### [`export_config.sh`](export_config.sh)

Export identity configuration to tarball (--export mode).

### [`import_config.sh`](import_config.sh)

Import identity configuration from tarball (--import mode).

### [`run_diagnostics.sh`](run_diagnostics.sh)

Run comprehensive system diagnostics (--diagnose mode).

## Usage

These functions are called by the main script based on command-line arguments:

```sh
./git-setup.sh --list          # Calls list_identities
./git-setup.sh --add           # Calls add_single_identity
./git-setup.sh --status        # Calls show_status_dashboard
./git-setup.sh --diagnose      # Calls run_diagnostics
```

## Mode Characteristics

All mode functions:

- Are high-level orchestrators
- Handle user interaction
- Combine multiple library functions
- Provide comprehensive error handling
- Report success/failure clearly
- Support dry-run mode (GIT_SETUP_DRY_RUN=true)

## Dependencies

Mode functions depend on nearly all other libraries:

- Core: output, logging, validation
- SSH: key management, config
- Git: config management (including `ensure_global_gpg_format_ssh`, `show_signing_format_status` for status/diagnostics)
- GitHub: API integration, testing
- Wizard: setup workflows
- Backup: restore operations
