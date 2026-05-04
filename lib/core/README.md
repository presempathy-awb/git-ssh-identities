# Core Library Functions

This directory contains modular POSIX-compliant shell functions organized as single-function-per-file. Each function is self-contained with documented dependencies.

## Architecture

- **56 function files** organized into 16 dependency layers
- **Single-function-per-file** design for modularity
- **POSIX-compliant** for maximum portability
- **Comprehensive error handling** with input validation and propagation

## Using the Loader

The [`_loader.sh`](_loader.sh) script provides three modes of operation:

### 1. Load All Functions

Source the loader to load all 56 functions in correct dependency order:

```sh
. /path/to/installers/git/lib/core/_loader.sh
load_all_core_functions
```

This is the fastest approach when you need multiple functions.

### 2. List Available Functions

Display all available functions organized by dependency layer:

```sh
. /path/to/installers/git/lib/core/_loader.sh
list_core_functions
```

Output shows 16 layers from foundational (colors, logging) to high-level (identity management).

### 3. Selective Loading with Auto-Dependencies

Load only specific functions you need - dependencies are automatically resolved:

```sh
. /path/to/installers/git/lib/core/_loader.sh

# Load a single function (+ its dependencies)
load_core_function "print_success"
# Automatically loads: colors, log, log_info

# Load another function
load_core_function "set_env_var"
# Automatically loads: is_macos, is_linux, has_gnu_sed, sed_inplace
# (already loaded functions are skipped)
```

Each function file declares its dependencies in a header comment:

```sh
# Dependencies: colors.sh, log.sh
```

The loader parses these declarations and recursively loads dependencies before loading the requested function.

## Function Categories

### Layer 1: Constants

- [`colors.sh`](colors.sh) - ANSI color codes and formatting

### Layer 2: Core Logging

- [`log.sh`](log.sh) - Base logging function with color support

### Layer 3: Log Wrappers

- [`log_info.sh`](log_info.sh), [`log_warn.sh`](log_warn.sh), [`log_error.sh`](log_error.sh)

### Layer 4: Print Functions

- [`print_header.sh`](print_header.sh), [`print_info.sh`](print_info.sh), [`print_success.sh`](print_success.sh)
- [`print_warn.sh`](print_warn.sh), [`print_error.sh`](print_error.sh)
- [`print_dry.sh`](print_dry.sh), [`print_debug.sh`](print_debug.sh)

### Layer 5: OS Detection

- [`is_macos.sh`](is_macos.sh), [`is_linux.sh`](is_linux.sh)

### Layer 6: GNU Tool Detection

- [`has_gnu_sed.sh`](has_gnu_sed.sh), [`has_gnu_stat.sh`](has_gnu_stat.sh)

### Layer 7: Cross-Platform Utilities

- [`sed_inplace.sh`](sed_inplace.sh), [`sed_delete.sh`](sed_delete.sh), [`sed_delete_block.sh`](sed_delete_block.sh)
- [`get_file_perms.sh`](get_file_perms.sh), [`get_file_mtime.sh`](get_file_mtime.sh), [`get_file_mtime_human.sh`](get_file_mtime_human.sh)

### Layer 8: String Utilities

- [`str_trim.sh`](str_trim.sh), [`str_lower.sh`](str_lower.sh), [`str_upper.sh`](str_upper.sh)
- [`str_replace.sh`](str_replace.sh), [`str_contains.sh`](str_contains.sh), [`str_starts_with.sh`](str_starts_with.sh)

### Layer 9: System Utilities

- [`detect_os.sh`](detect_os.sh), [`get_package_manager.sh`](get_package_manager.sh), [`has_sudo.sh`](has_sudo.sh)

### Layer 10: List Utilities (POSIX Array Alternative)

- [`list_new.sh`](list_new.sh), [`list_append.sh`](list_append.sh)
- [`list_get.sh`](list_get.sh), [`list_size.sh`](list_size.sh)

### Layer 11: User Input

- [`prompt.sh`](prompt.sh), [`prompt_yn.sh`](prompt_yn.sh)

### Layer 12: Advanced Input

- [`prompt_choice.sh`](prompt_choice.sh) - Interactive menu selection

### Layer 13: ENV File Management

- [`init_env_file.sh`](init_env_file.sh), [`env_var_exists.sh`](env_var_exists.sh)
- [`get_env_var.sh`](get_env_var.sh), [`set_env_var.sh`](set_env_var.sh), [`remove_env_var.sh`](remove_env_var.sh)

### Layer 14: Input Wrapper

- [`input.sh`](input.sh) - High-level user input with validation

### Layer 15: Identity State Management

- [`save_identity_state.sh`](save_identity_state.sh), [`load_identity_state.sh`](load_identity_state.sh)
- [`remove_identity_state.sh`](remove_identity_state.sh), [`get_all_contexts.sh`](get_all_contexts.sh)

### Layer 16: Identity Selection

- [`select_identity_from_list.sh`](select_identity_from_list.sh) - Interactive identity chooser

## Error Handling

All functions follow consistent error handling patterns:

1. **Input Validation**: Check for required parameters

   ```sh
   [ -z "${param}" ] && return 1
   ```

2. **File Existence**: Verify files before operations

   ```sh
   [ ! -f "${file}" ] && return 1
   ```

3. **Error Propagation**: Chain commands with `||`

   ```sh
   command "${arg}" || return 1
   ```

4. **Return Codes**: 0 for success, non-zero for failure

## POSIX Compliance

Key compliance features:

- **`read -r`**: Prevents backslash interpretation
- **Parameter expansion**: `${var}` instead of `$var` for consistency
- **No Bash/Zsh-isms**: Pure POSIX shell constructs
- **Portable commands**: Platform detection for GNU vs BSD tools

## Usage in Scripts

Example script using selective loading:

```sh
#!/bin/sh

# Load the loader
. "$(dirname "$0")/installers/git/lib/core/_loader.sh"

# Load only what you need
load_core_function "print_success"
load_core_function "prompt_yn"

# Use the functions
print_success "Script started"
if prompt_yn "Continue?"; then
    print_success "Continuing..."
fi
```

Example script loading everything:

```sh
#!/bin/sh

# Load all functions
. "$(dirname "$0")/installers/git/lib/core/_loader.sh"
load_all_core_functions

# All 56 functions are now available
print_header "System Check"
if is_macos; then
    print_info "Running on macOS"
elif is_linux; then
    print_info "Running on Linux"
fi
```

## Development Guidelines

When adding new functions:

1. **One function per file** named `function_name.sh`
2. **Document dependencies** in header comment
3. **Add error handling** with validation and propagation
4. **Update loader** to include in appropriate dependency layer
5. **Test POSIX compliance** on multiple shells (sh, bash, dash, zsh)

Example function template:

```sh
#!/bin/sh
# Description: Brief description of what this function does
# Dependencies: required_func.sh, another_func.sh
# Usage: function_name arg1 arg2

function_name() {
    _arg1="$1"
    _arg2="$2"
    
    # Input validation
    [ -z "${_arg1}" ] && return 1
    [ -z "${_arg2}" ] && return 1
    
    # Function logic with error handling
    command "${_arg1}" || return 1
    another_command "${_arg2}" || return 1
    
    return 0
}
```

## Performance Considerations

- **Selective loading**: Faster startup when you only need a few functions
- **Load all**: Better when you need many functions (avoids multiple file system operations)
- **Caching**: The loader tracks loaded functions to prevent duplicate sourcing
- **Dependency resolution**: Automatic but may load more than you expect if dependencies are deep

## Testing

Test the loader:

```sh
# Test listing
. installers/git/lib/core/_loader.sh
list_core_functions

# Test selective loading
load_core_function "print_success"
print_success "Test message"

# Test loading with dependencies
load_core_function "select_identity_from_list"
# Should automatically load: colors, list utilities, prompt_choice
```
