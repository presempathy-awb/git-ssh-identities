# Loader Framework

A sophisticated POSIX-compliant shell library loader with dependency resolution, manifest support, and configurable error handling.

## Architecture

The loader framework is implemented as a set of single-function files that work together to provide:

- **Dependency Resolution**: Automatically loads required functions before the requested function
- **Manifest Support**: Centralized dependency declarations for optimal loading order
- **Error Handling Modes**: Strict, lenient, or silent error handling
- **Duplicate Prevention**: Tracks loaded functions to avoid re-sourcing
- **POSIX Compliance**: Works across sh, bash, dash, zsh

## Components

### Core Files

1. **[`constants.sh`](constants.sh)** - Global variables, error modes, and configuration
2. **[`_loader_error.sh`](_loader_error.sh)** - Internal error handler respecting error modes
3. **[`loader_is_loaded.sh`](loader_is_loaded.sh)** - Check if function already loaded
4. **[`loader_mark_loaded.sh`](loader_mark_loaded.sh)** - Mark function as loaded
5. **[`loader_get_dependencies.sh`](loader_get_dependencies.sh)** - Extract dependencies from file or manifest
6. **[`loader_resolve_path.sh`](loader_resolve_path.sh)** - Resolve function name to file path
7. **[`loader_source_file.sh`](loader_source_file.sh)** - Source file with error handling
8. **[`loader_load_function.sh`](loader_load_function.sh)** - Recursively load function with dependencies
9. **[`loader_load_dir.sh`](loader_load_dir.sh)** - Load all files in a directory
10. **[`loader_set_mode.sh`](loader_set_mode.sh)** - Set error handling mode
11. **[`loader_list_loaded.sh`](loader_list_loaded.sh)** - List all loaded functions
12. **[`loader_reset.sh`](loader_reset.sh)** - Reset loader state (for testing)
13. **[`loader_detect_lib_dir.sh`](loader_detect_lib_dir.sh)** - Multi-method library directory detection
14. **[`loader_auto_load_constants.sh`](loader_auto_load_constants.sh)** - Auto-load constants from invocation/parent/lib directories
15. **[`loader_compile_library.sh`](loader_compile_library.sh)** - Compile library into optimized single file
16. **[`loader_recompile_all.sh`](loader_recompile_all.sh)** - Batch recompile all loaded libraries
17. **[`loader_create_library.sh`](loader_create_library.sh)** - Generate library-specific load/list/compile functions
18. **[`init.sh`](init.sh)** - Initialize loader framework

## Quick Start

### For Library Users

**Simple: Just source and go** (recommended for most use cases)

```sh
# Load entire core library automatically
. installers/git/lib/core/_loader.sh
# All 62 functions now available: print_success, log_info, sed_inplace, etc.

# Load entire SSH library
. installers/git/lib/ssh/_loader.sh
# All 15 SSH functions now available
```

### Advanced: Selective loading for faster startup

```sh
# Don't auto-load, I'll choose what I need
CORE_NO_AUTO_LOAD=1 . installers/git/lib/core/_loader.sh

# Load only what I need (dependencies loaded automatically)
load_core "print_success"   # Loads: colors, log, log_info, print_success
load_core "sed_inplace"      # Loads: is_macos, is_linux, has_gnu_sed, sed_inplace
```

### Expert: Fine-grained control with framework

```sh
# Initialize loader framework
. installers/git/lib/_loader/init.sh

# Configure error handling
loader_set_mode lenient

# Load from any library
loader_load_function "/custom/lib" "my_function" "/custom/lib/_manifest.txt"

# Check what's loaded
loader_list_loaded
```

### For Library Developers

**Create a new library with the loader framework (modern approach):**

```sh
# 1. Create library structure
mkdir -p mylib
cd mylib

# 2. Create function files
cat > hello.sh << 'EOF'
#!/bin/sh
# Description: Print hello message
# Dependencies: colors.sh

hello() {
    printf "${GREEN}Hello!${NC}\n"
}
EOF

cat > colors.sh << 'EOF'
#!/bin/sh
# Description: ANSI color codes
# No dependencies

GREEN='\033[0;32m'
NC='\033[0m'
EOF

# 3. Create manifest
cat > _manifest.txt << 'EOF'
# My Library Manifest

# Layer 1
colors:

# Layer 2
hello: colors
EOF

# 4. Create loader (simple 15-line wrapper)
cat > _loader.sh << 'EOF'
#!/bin/sh
# Minimal path detection (bash/zsh/POSIX)
_MYLIB_DIR="$(
    if [ -n "${BASH_SOURCE:-}" ]; then
        cd "$(dirname "${BASH_SOURCE[0]}")" && pwd
    elif [ -n "${ZSH_VERSION:-}" ]; then
        cd "$(dirname "${(%):-%x}")" && pwd
    else
        pwd
    fi
)"
_LOADER_FW_DIR="${_MYLIB_DIR}/../git/lib/_loader"

# Initialize framework
[ -z "${_LOADER_FRAMEWORK_INITIALIZED}" ] && . "${_LOADER_FW_DIR}/init.sh"

# Create library functions (load_mylib and list_mylib)
loader_create_library "mylib" "${_MYLIB_DIR}" "${_MYLIB_DIR}/_manifest.txt" "colors.sh"

# Auto-load by default
[ "${MYLIB_NO_AUTO_LOAD}" != "1" ] && load_mylib
EOF

# 5. Use your library
. mylib/_loader.sh
hello  # Prints green "Hello!"

# Or selective loading
MYLIB_NO_AUTO_LOAD=1 . mylib/_loader.sh
load_mylib "hello"  # Loads hello + colors dependency
list_mylib          # Shows available functions
```

**What [`loader_create_library`](loader_create_library.sh) does:**

This framework function eliminates boilerplate by dynamically creating:

- `load_<lib_name>()` - Load all or specific functions from your library
- `list_<lib_name>()` - List available functions with dependencies

Instead of 100+ lines of duplicated code, each library loader is now just ~15-30 lines.

## Usage Guide

### Basic Initialization

```sh
# Initialize the loader framework (for direct framework usage)
. /path/to/installers/git/lib/_loader/init.sh

# Now all loader functions are available:
# loader_load_function, loader_set_mode, loader_is_loaded, etc.
```

### Configuration Options

The loader framework can be configured using environment variables. Set these **before** sourcing the framework or library loaders.

#### Auto-Load Configuration

Control whether libraries auto-load when sourced:

```sh
# Default behavior (auto-load enabled)
LOADER_AUTO_LOAD_DEFAULT=1  # Enable auto-load globally (default)

# Disable auto-load globally (require explicit load_* calls)
LOADER_AUTO_LOAD_DEFAULT=0 . installers/git/lib/core/_loader.sh
load_core  # Now required

# Override per library (takes precedence)
CORE_NO_AUTO_LOAD=1 . installers/git/lib/core/_loader.sh  # Core won't auto-load
. installers/git/lib/ssh/_loader.sh                       # SSH will auto-load (respects global default)
```

**Priority:** Library-specific setting (`CORE_NO_AUTO_LOAD`) > Global setting (`LOADER_AUTO_LOAD_DEFAULT`)

#### Compiled Library Configuration

Use optimized single-file versions for faster loading:

```sh
# Default behavior (use compiled if available and newer)
LOADER_USE_COMPILED=1  # Enable compiled versions (default)

# Always use individual files (ignore compiled versions)
LOADER_USE_COMPILED=0 . installers/git/lib/core/_loader.sh

# Generate compiled version
. installers/git/lib/core/_loader.sh
compile_core  # Creates core.compiled.sh

# Compiled file automatically used if:
# 1. LOADER_USE_COMPILED=1 (default)
# 2. core.compiled.sh exists
# 3. core.compiled.sh is newer than _manifest.txt
```

**Compiled version benefits:**

- ~3-5x faster loading (one source vs 62 sources for core library)
- Smaller memory footprint
- Optimal for production/deployment
- Auto-generated from manifest in dependency order

#### Auto-Load Constants Configuration

Automatically load constants files from the invocation directory, library parent, or library directory:

```sh
# Default behavior (auto-load enabled)
LOADER_AUTO_LOAD_CONSTANTS=1  # Enable auto-load (default)

# Disable auto-load
LOADER_AUTO_LOAD_CONSTANTS=0 . installers/git/lib/core/_loader.sh
```

**Search locations (in priority order):**

1. **Invocation directory** (`$PWD/_constants.sh` or `$PWD/constants.sh`) - Where your script is run from
2. **Library parent directory** (`/lib/_constants.sh` if library is `/lib/core`)
3. **Library directory** (`/lib/core/_constants.sh`)

**Filenames searched (in priority order):**

1. `_constants.sh` (preferred, hidden from file listings)
2. `constants.sh`

**Use cases:**

```sh
# Project structure
myproject/
├── _constants.sh           # Project-wide constants (API keys, URLs)
├── scripts/
│   └── deploy.sh          # Script that sources libraries
└── lib/
    ├── _constants.sh      # Shared library constants
    ├── core/
    │   ├── _loader.sh
    │   └── _constants.sh  # Core-specific constants
    └── ssh/
        └── _loader.sh

# When deploy.sh sources core/_loader.sh:
# 1. Checks myproject/_constants.sh (PWD) ✓ FOUND - uses this
# 2. Would check lib/_constants.sh (parent)
# 3. Would check lib/core/_constants.sh (library)
```

**Benefits:**

- **Environment-specific config** - Different constants per deployment
- **Shared configuration** - Constants available to all libraries
- **Override hierarchy** - Invocation > parent > library
- **Zero configuration** - Just place `_constants.sh` in any search location
- **Optional** - Disable with `LOADER_AUTO_LOAD_CONSTANTS=0`

#### Error Handling Modes

Set the error handling mode before operations:

```sh
# Strict mode (default) - exit on fatal errors
loader_set_mode strict
# or
loader_set_mode 0

# Lenient mode - log errors but continue
loader_set_mode lenient
# or
loader_set_mode 1

# Silent mode - suppress all error messages
loader_set_mode silent
# or
loader_set_mode 2
```

### Complete Usage Examples

#### Example 1: Simple Script Using Core Library

```sh
#!/bin/sh
# backup.sh - Simple backup script

# Load core library
. "$(dirname "$0")/installers/git/lib/core/_loader.sh"

# Now use any core function
print_header "Starting Backup"

if [ ! -d "$BACKUP_DIR" ]; then
    print_error "Backup directory not found"
    exit 1
fi

print_info "Backing up files..."
tar czf backup.tar.gz /data || {
    print_error "Backup failed"
    exit 1
}

print_success "Backup complete"
```

#### Example 2: Selective Loading for Performance

```sh
#!/bin/sh
# fast_script.sh - Only load what we need

# Disable auto-load
CORE_NO_AUTO_LOAD=1 . installers/git/lib/core/_loader.sh

# Load only the functions we actually use
load_core "print_info"      # Also loads: colors, log, log_info
load_core "print_success"   # Already loaded from previous deps
load_core "prompt_yn"       # Also loads: colors, prompt

print_info "Starting process..."

if prompt_yn "Continue?"; then
    print_success "Processing..."
fi
```

#### Example 3: Using Framework Directly

```sh
#!/bin/sh
# advanced.sh - Direct framework usage

# Initialize framework
. installers/git/lib/_loader/init.sh

# Set lenient mode (continue on errors)
loader_set_mode lenient

# Load functions from multiple libraries
loader_load_function "installers/git/lib/core" "validate_email" \
    "installers/git/lib/core/_manifest.txt"

loader_load_function "installers/git/lib/ssh" "generate_ssh_key" \
    "installers/git/lib/ssh/_manifest.txt"

# Check what's loaded
printf "Loaded functions:\n"
loader_list_loaded

# Use the functions
validate_email "user@example.com" && echo "Valid email"
```

#### Example 4: Conditional Loading

```sh
#!/bin/sh
# conditional.sh - Load features based on environment

. installers/git/lib/core/_loader.sh

# Always load basics
print_info "Starting application..."

# Load SSH features only if needed
if [ "${ENABLE_SSH}" = "1" ]; then
    print_info "Loading SSH features..."
    . installers/git/lib/ssh/_loader.sh
    generate_ssh_key "user@example.com" "default" "$HOME/.ssh/id_ed25519"
fi

# Load optional features in lenient mode
loader_set_mode lenient
load_core "optional_feature" 2>/dev/null && \
    print_success "Optional feature loaded" || \
    print_warn "Optional feature not available"
```

#### Example 5: Testing Different Shells

```sh
#!/bin/sh
# test_compat.sh - Test on different shells

for shell in sh bash dash; do
    command -v "$shell" >/dev/null || continue

    echo "Testing with $shell..."
    "$shell" << 'EOF'
. installers/git/lib/core/_loader.sh
print_success "Loaded successfully with $0"
loader_list_loaded | wc -l | xargs echo "Functions loaded:"
EOF
done
```

### Loading Functions

#### Load a Single Function with Dependencies

```sh
# Load a function and all its dependencies
loader_load_function "/path/to/lib/dir" "function_name"

# With manifest file for optimal ordering
loader_load_function "/path/to/lib/dir" "function_name" "/path/to/manifest.txt"
```

#### Load All Functions in a Directory

```sh
# Load all .sh files in directory (top-level only)
loader_load_dir "/path/to/lib/dir" 0

# Load all .sh files recursively (including subdirectories)
loader_load_dir "/path/to/lib/dir" 1
```

### Checking Load Status

```sh
# Check if a function is loaded
if loader_is_loaded "function_name"; then
    echo "Already loaded"
fi

# List all loaded functions
loader_list_loaded
```

### Path Resolution

```sh
# Resolve function name to file path
file_path=$(loader_resolve_path "/path/to/lib/dir" "function_name")
```

## Manifest File Format

Manifest files provide centralized dependency management for your library.

### Basic Syntax

```txt
# Lines starting with # are comments
# Blank lines are ignored

# Format: function_name: dependency1 dependency2 dependency3
# Dependencies are space-separated
# If no dependencies, leave blank after colon

function_name:
function_with_deps: dep1 dep2 dep3
```

### Example 1: Small Utility Library

```txt
# lib/utils/_manifest.txt
# Simple utility library with 8 functions

# Layer 1: No dependencies
colors:
constants:

# Layer 2: Basic utilities (depend on constants)
log: colors
validate_input: constants

# Layer 3: Higher-level functions
log_error: log colors
log_info: log colors
format_output: colors validate_input

# Layer 4: Complex operations
process_data: log_info log_error validate_input format_output
```

**Usage:**

```sh
. lib/utils/_loader.sh          # Auto-loads all 8 functions
load_utils "process_data"        # Loads just process_data + its 6 dependencies
```

### Example 2: Core Library (Excerpt from Real Project)

```txt
# installers/git/lib/core/_manifest.txt
# Production library with 62 functions in 20 layers

# Layer 1: Foundation (no dependencies)
colors:

# Layer 2: Core logging
log: colors

# Layer 3: Log wrappers
log_info: log
log_warn: log
log_error: log

# Layer 4: Output functions
print_success: colors log log_info
print_error: colors log log_error
print_info: colors log log_info
print_header: colors log log_info
print_warn: colors log log_warn
print_dry: colors log log_info
print_debug: colors log log_info

# Layer 5: Platform detection
is_macos:
is_linux:
is_bsd:

# Layer 6: GNU tool detection
has_gnu_sed: is_macos is_linux
has_gnu_stat: is_macos is_linux

# Layer 7: Cross-platform utilities
sed_inplace: has_gnu_sed
sed_delete: has_gnu_sed
sed_delete_block: has_gnu_sed
get_file_perms: has_gnu_stat
get_file_mtime: has_gnu_stat
get_file_mtime_human: has_gnu_stat

# ... continues through layer 20
```

**Usage:**

```sh
. installers/git/lib/core/_loader.sh           # Auto-loads all 62 functions
CORE_NO_AUTO_LOAD=1 . installers/git/lib/core/_loader.sh  # Manual control
load_core "print_success"                        # Loads just print_success + 3 dependencies
list_core                                        # Lists all available functions
```

### Example 3: SSH Library (Complete Manifest)

```txt
# installers/git/lib/ssh/_manifest.txt
# SSH key and config management - 15 functions in 6 layers

# Layer 1: Global variables
ssh_globals:

# Layer 2: Key discovery
discover_existing_keys: ssh_globals
get_key_count: ssh_globals
get_key_at_index: ssh_globals

# Layer 3: Key selection (also needs core lib)
select_key: discover_existing_keys get_key_count get_key_at_index

# Layer 4: Key generation (needs core lib)
generate_ssh_key:

# Layer 5: Config management
extract_non_andzsh_config:
validate_ssh_config:
init_ssh_config: extract_non_andzsh_config
add_ssh_host_entry: extract_non_andzsh_config validate_ssh_config init_ssh_config
remove_ssh_host_entry: extract_non_andzsh_config init_ssh_config

# Layer 6: Security & signing
setup_known_hosts:
fix_permissions:
setup_allowed_signers:
remove_from_allowed_signers:
```

**Usage:**

```sh
# Load core library first (SSH functions depend on it)
. installers/git/lib/core/_loader.sh

# Load SSH library
. installers/git/lib/ssh/_loader.sh             # Auto-loads all 15 functions
load_ssh "generate_ssh_key"                      # Selective loading
load_ssh "add_ssh_host_entry"                    # Loads function + 3 deps
list_ssh                                         # List available SSH functions
```

### Creating Your Own Manifest

### Step 1: List all functions

```sh
# In your library directory
ls -1 *.sh | sed 's/\.sh$//' | grep -v '^_' > _manifest.txt
```

### Step 2: Add colons

```sh
# Add colon after each function name
sed 's/$/:/' -i _manifest.txt
```

### Step 3: Manually add dependencies

```txt
# Edit _manifest.txt
# For each function, list its dependencies after the colon

# Example - my_function.sh has this header:
# # Dependencies: colors.sh, log.sh

# Add to manifest:
my_function: colors log
```

### Step 4: Organize by layers

```txt
# Group functions with similar dependency levels
# Add comments for clarity

# Layer 1
colors:
constants:

# Layer 2
log: colors
utils: constants

# Layer 3
my_function: colors log
```

### Manifest Best Practices

1. **Group by layers**: Organize functions in dependency layers
2. **Comment each layer**: Label layers for documentation
3. **List all functions**: Even those without dependencies (with empty deps)
4. **Order matters**: List in load order within each layer
5. **Keep updated**: Update when adding/removing functions
6. **Test loading**: Verify dependencies are correct

### Manifest Benefits

1. **Centralized**: All dependencies in one place
2. **Optimal Loading**: Pre-computed dependency order
3. **Easy Maintenance**: Add/remove dependencies without editing function files
4. **Self-Documenting**: Clear view of function relationships
5. **Faster Loading**: No need to parse file headers
6. **Validation Ready**: Easy to validate for circular dependencies

## Dependency Resolution

The loader uses recursive dependency resolution:

1. Check if function already loaded (skip if yes)
2. Resolve function name to file path
3. Extract dependencies (from manifest or file header)
4. Load each dependency (recursive call)
5. Source the function file
6. Mark function as loaded

### Dependency Sources

1. **Manifest file** (preferred): Read from manifest if provided
2. **File header** (fallback): Parse `# Dependencies:` comment in file

Example file header format:

```sh
#!/bin/sh
# Description: Print success message
# Dependencies: colors.sh, log.sh, log_info.sh

print_success() {
    # Function implementation
}
```

## Error Handling

### Error Modes

| Mode    | Value | Behavior                          |
| ------- | ----- | --------------------------------- |
| Strict  | 0     | Exit on fatal errors (default)    |
| Lenient | 1     | Log errors but continue execution |
| Silent  | 2     | Suppress all error messages       |

### Error Types

- **Fatal errors**: Missing files, failed sourcing, invalid parameters
- **Warnings**: Non-critical issues that don't prevent operation

In strict mode, fatal errors cause immediate exit. In lenient mode, they return error codes but don't exit. In silent mode, errors are completely suppressed.

## Loader Creation Helpers

The framework provides helper functions to eliminate boilerplate when creating library loaders.

### [`loader_create_library`](loader_create_library.sh)

Dynamically creates library-specific `load_*` and `list_*` functions.

**Signature:**

```sh
loader_create_library <lib_name> <lib_dir> <manifest_path> <signature_file>
```

**Parameters:**

- `lib_name` - Library identifier (e.g., "core", "ssh", "mylib")
- `lib_dir` - Absolute path to library directory
- `manifest_path` - Path to manifest file (can be non-existent)
- `signature_file` - A file unique to this library (for validation)

**Creates:**

- `load_<lib_name>([function])` - Load all or specific function(s)
- `list_<lib_name>()` - List available functions with dependencies

**Example:**

```sh
. /path/to/_loader/init.sh
loader_create_library "utils" "/opt/lib/utils" "/opt/lib/utils/_manifest.txt" "colors.sh"

# Now you have:
load_utils              # Load all functions
load_utils "my_func"    # Load specific function + dependencies
list_utils              # List all available functions
```

### [`loader_detect_lib_dir`](loader_detect_lib_dir.sh)

Multi-method library directory detection for sourced scripts.

**Signature:**

```sh
loader_detect_lib_dir <env_var_name> <signature_file> <lib_name>
```

**Parameters:**

- `env_var_name` - Environment variable to check (e.g., "CORE_LIB_DIR")
- `signature_file` - Unique file in library directory (for validation)
- `lib_name` - Library name for search (e.g., "core", "ssh")

**Detection methods (in order):**

1. `BASH_SOURCE` array (bash)
2. `${(%):-%x}` parameter expansion (zsh)
3. Environment variable if set
4. Signature file in current directory
5. `$_` variable (POSIX shells)
6. Search for library directory relative to current
7. Current directory with warning

**Example:**

```sh
_LIB_DIR="$(loader_detect_lib_dir "MYLIB_DIR" "signature.sh" "mylib")"
```

### [`loader_compile_library`](loader_compile_library.sh)

Compile a library into an optimized single-file version for dramatically faster loading.

**Signature:**

```sh
loader_compile_library <lib_dir> <manifest_path> <output_file>
```

**Parameters:**

- `lib_dir` - Library directory path
- `manifest_path` - Manifest file path (determines function order)
- `output_file` - Output path for compiled file

**Behavior:**

1. Reads manifest to determine optimal function order
2. Resolves each function to its file path
3. Combines all files in dependency order
4. Strips shebangs and adds section markers
5. Creates executable compiled file with header

**Generated functions:** `loader_create_library` automatically creates a `compile_<lib_name>()` function:

```sh
# Load core library
. installers/git/lib/core/_loader.sh

# Generate optimized compiled version
compile_core  # Creates installers/git/lib/core/core.compiled.sh

# Future loads automatically use compiled version (if newer than manifest)
```

**Performance comparison:**

```sh
# Individual files (62 sources for core library)
time . installers/git/lib/core/_loader.sh
# ~0.15s

# Compiled version (1 source)
compile_core
time . installers/git/lib/core/_loader.sh
# ~0.04s  (3-4x faster!)
```

**Compiled file structure:**

```sh
#!/bin/sh
# Compiled library - auto-generated by loader_compile_library
# DO NOT EDIT - This file is automatically generated
# Generated: 2026-01-29 23:45:00 UTC

# === Function: colors ===
# ANSI color codes
GREEN='\033[0;32m'
NC='\033[0m'

# === Function: log ===
log() {
    printf "[%s] %s\n" "$(date +%H:%M:%S)" "$1"
}

# ... all 62 functions in dependency order ...

# === End of compiled library (62 functions) ===
```

**Automatic usage conditions:**

- `LOADER_USE_COMPILED=1` (default)
- Loading entire library (not selective functions)
- Compiled file exists
- Compiled file is newer than manifest

**Manual compilation workflows:**

```sh
# Development: Regenerate after adding functions
. installers/git/lib/core/_loader.sh
compile_core

# CI/CD: Pre-compile for deployment
#!/bin/sh
. installers/git/lib/core/_loader.sh
. installers/git/lib/ssh/_loader.sh
compile_core
compile_ssh
# Ship *.compiled.sh files with your application

# Makefile integration
.PHONY: compile-libs
compile-libs:
 @sh -c '. installers/git/lib/core/_loader.sh && compile_core'
 @sh -c '. installers/git/lib/ssh/_loader.sh && compile_ssh'
```

**Benefits:**

- **3-5x faster loading** (single source vs dozens)
- **Reduced I/O** (one file open vs many)
- **Optimal ordering** (manifest-based dependency resolution)
- **Production-ready** (minified loading overhead)
- **CI/CD friendly** (generate once, deploy everywhere)

**When to use individual files:**

- Development/debugging
- Selective loading (`load_core "specific_function"`)
- Testing individual functions
- Frequent function changes

**When to use compiled:**

- Production deployments
- Loading entire library
- Performance-critical scripts
- Containerized applications

### Complete Modern Loader Template

Here's a minimal, DRY library loader using the helper functions:

```sh
#!/bin/sh
# mylib/_loader.sh - Modern library loader

# Detect directory (inline for bootstrap)
_MYLIB_DIR="$(
    if [ -n "${BASH_SOURCE:-}" ]; then
        cd "$(dirname "${BASH_SOURCE[0]}")" && pwd
    elif [ -n "${ZSH_VERSION:-}" ]; then
        cd "$(dirname "${(%):-%x}")" && pwd
    elif [ -n "${MYLIB_DIR:-}" ]; then
        printf "%s" "${MYLIB_DIR}"
    else
        pwd
    fi
)"
_LOADER_FW_DIR="${_MYLIB_DIR}/../_loader"

# Initialize framework
[ -z "${_LOADER_FRAMEWORK_INITIALIZED}" ] && . "${_LOADER_FW_DIR}/init.sh"

# Create library functions using framework
_MYLIB_MANIFEST="${_MYLIB_DIR}/_manifest.txt"
loader_create_library "mylib" "${_MYLIB_DIR}" "${_MYLIB_MANIFEST}" "signature_file.sh"

# Auto-load by default (opt-out via MYLIB_NO_AUTO_LOAD=1)
[ "${MYLIB_NO_AUTO_LOAD}" != "1" ] && load_mylib
```

**Result:**

- **Core loader**: 102 lines → 33 lines (68% reduction)
- **SSH loader**: 102 lines → 33 lines (68% reduction)
- All complex logic moved to framework (DRY principle)

### Comparison: Old vs New

**Old approach (102 lines per loader):**

```sh
# Duplicate 35 lines of path detection
if [ -n "${BASH_SOURCE:-}" ]; then
    _LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
elif [ -n "${ZSH_VERSION:-}" ]; then
    # ... 30 more lines ...
fi

# Duplicate 25 lines for load function
load_mylib() {
    _func="$1"
    if [ -n "${_func}" ]; then
        # ... 20 more lines ...
    fi
}

# Duplicate 25 lines for list function
list_mylib() {
    if [ -f "${_MANIFEST}" ]; then
        # ... 20 more lines ...
    fi
}

# Auto-load logic
[ "${MYLIB_NO_AUTO_LOAD}" != "1" ] && load_mylib
```

**New approach (33 lines per loader):**

```sh
# Minimal path detection (10 lines)
_MYLIB_DIR="$(
    if [ -n "${BASH_SOURCE:-}" ]; then
        cd "$(dirname "${BASH_SOURCE[0]}")" && pwd
    elif [ -n "${ZSH_VERSION:-}" ]; then
        cd "$(dirname "${(%):-%x}")" && pwd
    else
        pwd
    fi
)"

# Initialize framework (3 lines)
_LOADER_FW_DIR="${_MYLIB_DIR}/../_loader"
[ -z "${_LOADER_FRAMEWORK_INITIALIZED}" ] && . "${_LOADER_FW_DIR}/init.sh"

# Generate functions (1 line) - creates load_mylib() and list_mylib()
loader_create_library "mylib" "${_MYLIB_DIR}" "${_MYLIB_DIR}/_manifest.txt" "signature.sh"

# Auto-load (1 line)
[ "${MYLIB_NO_AUTO_LOAD}" != "1" ] && load_mylib
```

### Benefits

1. **DRY Principle**: Complex logic in one place (framework)
2. **Maintainability**: Bug fixes apply to all loaders automatically
3. **Consistency**: All loaders behave identically
4. **Simplicity**: Each loader is ~15-30 lines of configuration
5. **Extensibility**: Add features once, all loaders benefit

## Integration Example

### Creating a Library Loader (Legacy Method)

If you can't use the helper functions for some reason, here's the manual approach:

```sh
#!/bin/sh
# Library-specific loader using framework (manual method)

# Get directories
_LIB_DIR="$(cd "$(dirname "$0")" && pwd)"
_LOADER_FW_DIR="${_LIB_DIR}/../_loader"

# Initialize framework
if [ -z "${_LOADER_FRAMEWORK_INITIALIZED}" ]; then
    . "${_LOADER_FW_DIR}/init.sh"
fi

# Manifest path
_MANIFEST="${_LIB_DIR}/_manifest.txt"

# Load all functions
load_all() {
    if [ -f "${_MANIFEST}" ]; then
        # Load from manifest in order
        _manifest_functions=$(grep -v '^#' "${_MANIFEST}" | grep -v '^[[:space:]]*$' | cut -d: -f1)
        for _func_name in ${_manifest_functions}; do
            loader_is_loaded "${_func_name}" || loader_load_function "${_LIB_DIR}" "${_func_name}" "${_MANIFEST}" || return 1
        done
    else
        # Load all files recursively
        loader_load_dir "${_LIB_DIR}" 1
    fi
}

# Load specific function
load() {
    _func="$1"
    [ -z "${_func}" ] && { load_all; return $?; }

    if [ -f "${_MANIFEST}" ]; then
        loader_load_function "${_LIB_DIR}" "${_func}" "${_MANIFEST}"
    else
        loader_load_function "${_LIB_DIR}" "${_func}"
    fi
}

# Auto-load by default
load
```

**Note:** The modern approach using `loader_create_library` is recommended for new loaders.

## Best Practices

### 1. Always Use Manifests for Large Libraries

Manifests provide better control and documentation. Update manifest when adding/removing functions.

### 2. Set Error Mode Early

```sh
. /path/to/_loader/init.sh
loader_set_mode lenient  # or strict/silent
```

### 3. Use Descriptive Function Names

Function names should match their file names (without `.sh` extension).

### 4. Document Dependencies

Even with manifests, include dependencies in file headers for standalone documentation.

### 5. Check Load Status

Avoid unnecessary work:

```sh
loader_is_loaded "expensive_function" || loader_load_function "$LIB_DIR" "expensive_function"
```

### 6. Reset for Testing

When testing loader behavior:

```sh
loader_reset  # Clear all state
# Test loading behavior
```

## Performance Considerations

- **Manifest-based loading**: Faster for large libraries (predefined order)
- **Header-based loading**: More flexible but requires parsing each file
- **Duplicate prevention**: Tracks loaded functions to avoid re-sourcing
- **Lazy loading**: Only loads requested functions and their dependencies

## Advanced Features

### Conditional Loading

```sh
# Load only if not already present
if ! loader_is_loaded "optional_feature"; then
    if [ "${ENABLE_FEATURE}" = "1" ]; then
        loader_load_function "$LIB_DIR" "optional_feature"
    fi
fi
```

### Multi-Library Loading

```sh
# Load from multiple libraries
. /path/to/_loader/init.sh

loader_load_function "/path/to/core" "print_success"
loader_load_function "/path/to/utils" "validate_email"
loader_load_function "/path/to/ssh" "generate_ssh_key"

# All functions available, no duplicates
loader_list_loaded
```

### Error Handling Example

```sh
. /path/to/_loader/init.sh

# Set lenient mode for optional features
loader_set_mode lenient

# Try to load optional features
loader_load_function "$LIB_DIR" "optional_feature_1"
loader_load_function "$LIB_DIR" "optional_feature_2"

# Switch to strict mode for required features
loader_set_mode strict

# Load required features (will exit on failure)
loader_load_function "$LIB_DIR" "required_feature"
```

## Troubleshooting

### Function Not Found

```txt
Loader Error: loader_resolve_path: function file not found: func.sh in /path
```

**Solutions:**

1. Check function name matches file name (without `.sh`)
2. Verify file exists in library directory or subdirectories
3. Ensure file has `.sh` extension

### Failed to Source

```txt
Loader Error: loader_source_file: failed to source: /path/func.sh
```

**Solutions:**

1. Check file has valid shell syntax
2. Verify file permissions (must be readable)
3. Look for syntax errors in the file

### Circular Dependencies

If you encounter infinite loops, you have circular dependencies:

```txt
A depends on B
B depends on A
```

**Solution:** Refactor to break the cycle:

- Extract common code into a third function C
- Both A and B depend on C

## Development

### Adding New Loader Functions

1. Create single-function file in `_loader/`
2. Add dependencies in header comment
3. Update `init.sh` to source the new function
4. Test with `loader_reset` and reload

### Testing

```sh
# Test script
. /path/to/_loader/init.sh

# Reset state
loader_reset

# Test loading
loader_set_mode strict
loader_load_function "$TEST_DIR" "test_func"

# Verify
loader_is_loaded "test_func" || { echo "Failed"; exit 1; }
echo "Success"
```

## See Also

- [Core Library Documentation](../core/README.md)
- [SSH Library Documentation](../ssh/README.md)
- [Manifest Format](#manifest-file-format)
