# Log Library Functions

Simple logging functions with level-based output and file logging.

## Functions

### [`log.sh`](log.sh)

Base logging function with timestamp and level.

**Usage:**

```sh
log "INFO" "Message"
```

### [`log_info.sh`](log_info.sh)

Log informational message.

**Usage:**

```sh
log_info "Operation completed"
```

### [`log_warn.sh`](log_warn.sh)

Log warning message.

**Usage:**

```sh
log_warn "Deprecated feature used"
```

### [`log_error.sh`](log_error.sh)

Log error message.

**Usage:**

```sh
log_error "Operation failed"
```

## Log Format

```text
[2026-01-30 03:00:00] [INFO] Message
[2026-01-30 03:00:01] [WARN] Warning message
[2026-01-30 03:00:02] [ERROR] Error message
```

## Log File

Default location: `~/logs/git-ssh-identities/git-setup.log`

## Examples

```sh
#!/bin/sh
. installers/git/lib/log/_loader.sh

log_info "Script started"
log_warn "Using default configuration"
log_error "Failed to connect"
```
