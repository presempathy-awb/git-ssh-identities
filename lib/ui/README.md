# UI Library Functions

User interface functions for colored output, formatting, and clipboard operations.

## Functions

### [`colors.sh`](colors.sh)

ANSI color codes and formatting constants.

**Colors:**

```sh
_COLOR_RED, _COLOR_GREEN, _COLOR_YELLOW, _COLOR_BLUE
_COLOR_MAGENTA, _COLOR_CYAN, _COLOR_GRAY, _COLOR_RESET
```

### [`print_debug.sh`](print_debug.sh)

Print debug message (only when DEBUG=1).

**Usage:**

```sh
print_debug "Verbose debugging information"
```

### [`print_dry.sh`](print_dry.sh)

Print dry-run message showing what would be done.

**Usage:**

```sh
print_dry "Would delete file.txt"
```

### [`print_error.sh`](print_error.sh)

Print error message to stderr.

**Usage:**

```sh
print_error "Operation failed"
```

### [`print_header.sh`](print_header.sh)

Print section header with decorative borders.

**Usage:**

```sh
print_header "Configuration"
```

### [`print_info.sh`](print_info.sh)

Print informational message.

**Usage:**

```sh
print_info "Processing files..."
```

### [`print_success.sh`](print_success.sh)

Print success message.

**Usage:**

```sh
print_success "Operation completed"
```

### [`print_warn.sh`](print_warn.sh)

Print warning message.

**Usage:**

```sh
print_warn "Using default configuration"
```

### [`copy_to_clipboard.sh`](copy_to_clipboard.sh)

Copy stdin to system clipboard.

**Usage:**

```sh
echo "text" | copy_to_clipboard
```

### [`get_clipboard_cmd.sh`](get_clipboard_cmd.sh)

Get available clipboard command for the platform.

**Usage:**

```sh
cmd=$(get_clipboard_cmd)
# Returns: wl-copy, xclip, xsel, or pbcopy
```

## Examples

### Basic Output

```sh
#!/bin/sh
. installers/git/lib/ui/_loader.sh

print_header "System Check"
print_info "Checking dependencies..."
print_success "All dependencies found"
print_warn "Network connectivity slow"
print_error "Failed to connect to server"
```

### Colored Output

```sh
#!/bin/sh
. installers/git/lib/ui/_loader.sh

if [ "${GIT_SETUP_USE_COLOR}" = "true" ]; then
    printf "${_COLOR_GREEN}Success${_COLOR_RESET}\n"
    printf "${_COLOR_RED}Error${_COLOR_RESET}\n"
fi
```

### Clipboard Operations

```sh
#!/bin/sh
. installers/git/lib/ui/_loader.sh

# Copy to clipboard
cat file.txt | copy_to_clipboard

# Check if clipboard is available
if [ -n "$(get_clipboard_cmd)" ]; then
    echo "Clipboard supported"
fi
```

### Debug Mode

```sh
#!/bin/sh
. installers/git/lib/ui/_loader.sh

# Only shown when DEBUG=1
print_debug "Variable value: ${var}"
print_debug "Function entered: process_data"

# Run with: DEBUG=1 ./script.sh
```

## Color Codes

All print functions automatically use colors when:

- Output is to a terminal (not piped)
- `TERM` is not "dumb"
- `GIT_SETUP_USE_COLOR=true` (default)

Disable colors:

```sh
GIT_SETUP_USE_COLOR=false ./script.sh
```

## Icons

Functions use Unicode icons for visual clarity:

- ✓ Success (green)
- ✗ Error (red)
- ⚠ Warning (yellow)
- ℹ Info (blue)
- ⚡ Dry-run (magenta)
- 🔍 Debug (gray)
