# Git Setup Library System

Modular POSIX-compliant function library with automatic dependency resolution and compilation. This directory contains 16 specialized libraries with 140 functions that power the Git/SSH multi-identity setup system.

## Directory Structure

```bash
lib/
├── README.md                   # This file
├── compile-all.sh              # Comprehensive build script
├── rebuild.sh                  # Library rebuild/compilation utility
├── master_manifest.txt         # Cross-library dependency map (auto-generated)
├── git-lib.compiled.sh         # Readable combined library (165KB)
├── git-lib.compiled.min.sh     # Minified library (97KB, 39% smaller)
├── _compiled.sh                # Master compiled (legacy)
├── _loader.sh                  # Loader framework bootstrap
├── _loader/                    # Compilation & loading framework
│   ├── loader_compile_library.sh
│   ├── loader_compile_master.sh
│   ├── loader_create_master_manifest.sh
│   └── ... (20+ loader utilities)
├── core/                       # Identity state management (8 functions)
│   ├── _manifest.txt
│   ├── _compiled.sh
│   ├── get_all_contexts.sh
│   ├── load_identity_state.sh
│   └── ...
├── env/                        # Environment variables (6 functions)
├── file/                       # File operations (11 functions)
├── git/                        # Git configuration (9 functions)
├── github/                     # GitHub API (7 functions)
├── input/                      # User prompts (4 functions)
├── install/                    # Dependency management (22 functions)
├── list/                       # List operations (6 functions)
├── log/                        # Logging (5 functions)
├── modes/                      # Command handlers (10 functions)
├── platform/                   # OS detection (7 functions)
├── sed/                        # Portable sed (5 functions)
├── ssh/                        # SSH management (16 functions)
├── string/                     # String utilities (7 functions)
├── ui/                         # UI components (11 functions)
└── wizard/                     # Setup wizard (6 functions)
```

## Quick Start

### Rebuilding Libraries

After modifying any library source files:

```bash
cd lib
./compile-all.sh
```

This automatically:

1. Runs `./rebuild.sh compile` to regenerate individual library compiled files
2. Creates readable combined library: `git-lib.compiled.sh`
3. Creates minified library: `git-lib.compiled.min.sh` (39% smaller)
4. Creates standalone script: `../git-setup.standalone.sh` (embedded libraries)

### Rebuild Modes

The `rebuild.sh` script supports multiple modes:

```bash
./rebuild.sh              # Compile (default - same as compile mode)
./rebuild.sh compile      # Explicit compile mode (readable with comments)
./rebuild.sh minify       # Compile with minification (~40% size reduction)
./rebuild.sh test         # Compile and run tests
```

**Note**: Both `./rebuild.sh` and `./rebuild.sh compile` produce the same output - readable compiled libraries with comments preserved. The default behavior is to compile.

## Library Organization

### Core Libraries

#### `core/` - Identity State Management (8 functions)

Central identity and context management.

- `get_all_contexts.sh` - List all configured contexts
- `load_identity_state.sh` - Load identity from state file
- `remove_identity_state.sh` - Remove identity from state
- `save_identity_state.sh` - Persist identity to state file
- `select_identity_from_list.sh` - Interactive identity selection
- `validate_context_name.sh` - Context name validation
- `validate_email.sh` - Email format validation
- `input.sh` - Generic input wrapper

#### `env/` - Environment Variables (6 functions)

Environment file and variable management.

- `env_var_exists.sh` - Check if variable exists
- `get_env_var.sh` - Read variable from .env
- `init_env_file.sh` - Initialize/create .env file
- `remove_env_var.sh` - Remove variable from .env
- `set_env_var.sh` - Set variable in .env
- `update_env_var.sh` - Update existing variable

#### `file/` - File Operations (11 functions)

File system operations and utilities.

- `check_network.sh` - Test network connectivity
- `cleanup_temp_files.sh` - Clean tracked temp files
- `ensure_directories.sh` - Create required directories
- `get_file_mtime.sh` - Get file modification time
- `get_file_mtime_human.sh` - Human-readable mtime
- `get_file_perms.sh` - Get file permissions
- `has_gnu_stat.sh` - Detect GNU stat availability
- `mktemp_tracked.sh` - Create tracked temp file
- `require_network.sh` - Exit if no network
- `timeout.sh` - Portable timeout wrapper

#### `git/` - Git Configuration (9 functions)

Git configuration and identity detection.

- `add_git_includeif.sh` - Add conditional include
- `configure_git_identity.sh` - Set up git identity
- `get_git_includeif_path.sh` - Get include path
- `get_identity_config_value.sh` - Read identity config
- `list_git_identities.sh` - List configured identities
- `remove_git_identity.sh` - Remove git identity
- `setup_git_signing.sh` - Configure commit signing
- `update_git_config.sh` - Update git config file
- `which_identity.sh` - Detect current identity

#### `github/` - GitHub API Integration (7 functions)

GitHub API operations and authentication.

- `get_github_username.sh` - Get username from API
- `test_github_auth.sh` - Test authentication
- `upload_key_to_github.sh` - Upload SSH key
- `verify_github_token.sh` - Verify PAT token
- `get_github_user_info.sh` - Get user details
- `list_github_keys.sh` - List user's SSH keys
- `delete_github_key.sh` - Remove SSH key

#### `input/` - User Prompts (4 functions)

Interactive user input handling.

- `prompt.sh` - Basic text prompt
- `prompt_choice.sh` - Multiple choice selection
- `prompt_yn.sh` - Yes/No confirmation
- `validate_input.sh` - Input validation

#### `install/` - Dependency Management (22 functions)

Package detection and installation across platforms.

- `check_required_commands.sh` - Verify dependencies
- `get_curl_package.sh` - Get curl package name
- `get_git_package.sh` - Get git package name
- `get_install_cmd.sh` - Get install command
- `get_optional_tools.sh` - List optional tools
- `get_package_manager.sh` - Detect package manager
- `get_ssh_client_package.sh` - Get SSH client package
- `get_ssh_server_package.sh` - Get SSH server package
- `get_update_cmd.sh` - Get update command
- `install_dependencies.sh` - Install all dependencies
- `is_curl_installed.sh` - Check curl
- `is_git_installed.sh` - Check git
- `is_ssh_agent_available.sh` - Check ssh-agent
- `is_ssh_installed.sh` - Check SSH
- ... (8 more platform-specific installers)

#### `list/` - List Operations (6 functions)

List data structure utilities.

- `list_add.sh` - Add item to list
- `list_contains.sh` - Check if item in list
- `list_count.sh` - Count list items
- `list_env_vars.sh` - List all env variables
- `list_iterate.sh` - Iterate over list
- `list_remove.sh` - Remove item from list

#### `log/` - Logging Functions (5 functions)

Structured logging with levels.

- `log.sh` - Generic log function
- `log_debug.sh` - Debug level logging
- `log_error.sh` - Error level logging
- `log_info.sh` - Info level logging
- `log_warn.sh` - Warning level logging

#### `modes/` - Command Handlers (10 functions)

Main command/mode implementations.

- `add_single_identity.sh` - Add identity mode
- `copy_key_to_clipboard.sh` - Copy key mode
- `export_config.sh` - Export configuration
- `fix_remotes.sh` - Fix git remotes
- `import_config.sh` - Import configuration
- `list_identities.sh` - List mode
- `remove_single_identity.sh` - Remove mode
- `restore_latest_backup.sh` - Restore mode
- `rotate_identity_key.sh` - Rotate key mode
- `run_diagnostics.sh` - Diagnostic mode
- ... (and more)

#### `platform/` - OS Detection (7 functions)

Cross-platform OS detection.

- `detect_os.sh` - Detect operating system
- `get_package_manager.sh` - Get package manager
- `has_sudo.sh` - Check sudo availability
- `is_bsd.sh` - Check if BSD
- `is_linux.sh` - Check if Linux
- `is_macos.sh` - Check if macOS
- `is_windows.sh` - Check if Windows/WSL

#### `sed/` - Portable Sed Operations (5 functions)

Cross-platform sed compatibility.

- `has_gnu_sed.sh` - Detect GNU sed
- `sed_delete.sh` - Delete lines
- `sed_delete_block.sh` - Delete blocks
- `sed_inplace.sh` - In-place editing
- `sed_replace.sh` - Replace patterns

#### `ssh/` - SSH Management (16 functions)

SSH key generation, configuration, and management.

- `add_ssh_identity.sh` - Add SSH identity
- `backup_ssh_config.sh` - Create SSH backup
- `configure_ssh_host.sh` - Configure SSH host
- `extract_non_andzsh_config.sh` - Extract configs
- `fix_permissions.sh` - Fix SSH permissions
- `generate_ssh_key.sh` - Generate SSH key pair
- `get_ssh_host_alias.sh` - Get host alias
- `list_ssh_keys.sh` - List SSH keys
- `parse_ssh_config.sh` - Parse SSH config
- `remove_ssh_host.sh` - Remove host config
- `setup_allowed_signers.sh` - Configure signers
- `setup_known_hosts.sh` - Configure known_hosts
- `ssh_globals.sh` - Global SSH settings
- `validate_ssh_config.sh` - Validate config
- `validate_ssh_key.sh` - Validate key pair
- `verify_ssh_connection.sh` - Test connection

#### `string/` - String Utilities (7 functions)

String manipulation helpers.

- `basename.sh` - Get filename from path
- `dirname.sh` - Get directory from path
- `get_ext.sh` - Get file extension
- `remove_ext.sh` - Remove extension
- `to_lower.sh` - Convert to lowercase
- `to_upper.sh` - Convert to uppercase
- `trim.sh` - Trim whitespace

#### `ui/` - UI Components (11 functions)

Terminal UI and output formatting.

- `colors.sh` - Color definitions
- `copy_to_clipboard.sh` - Copy to clipboard
- `get_clipboard_cmd.sh` - Detect clipboard tool
- `print_debug.sh` - Debug output
- `print_dry.sh` - Dry-run output
- `print_error.sh` - Error messages
- `print_header.sh` - Section headers
- `print_info.sh` - Info messages
- `print_success.sh` - Success messages
- `print_warn.sh` - Warning messages
- `show_progress.sh` - Progress indicator

#### `wizard/` - Setup Wizard (6 functions)

Interactive setup wizard components.

- `run_wizard.sh` - Main wizard loop
- `wizard_ask_context.sh` - Context prompt
- `wizard_ask_email.sh` - Email prompt
- `wizard_ask_github_token.sh` - Token prompt
- `wizard_ask_username.sh` - Username prompt
- `print_github_token_instructions.sh` - Token help

## Compilation System

### Architecture

The library system uses a sophisticated loader framework with:

1. **Dependency Resolution**: Master manifest tracks cross-library dependencies across 5 layers
2. **Automatic Ordering**: Functions compiled in dependency order
3. **Source Guards**: Prevents double-loading
4. **Minification**: Optional comment/whitespace stripping
5. **POSIX Compliance**: Pure shell, no external dependencies

### Manifest Format

Each library has a `_manifest.txt` listing functions and dependencies:

```text
# Format: function_name: dependency1 dependency2 ...
function_without_deps:
function_with_deps: other_function another_function
function_cross_lib: other_lib/external_function
```

### Master Manifest

The `master_manifest.txt` aggregates all libraries with resolved dependencies:

```text
# Layer 1 (Depth 0) - No dependencies
core/validate_email:
platform/is_linux:

# Layer 2 (Depth 1) - Depend on Layer 1
core/save_identity_state: core/validate_email
git/configure_git_identity: platform/is_linux core/validate_email

# Layer 3 (Depth 2) - Depend on Layer 1-2
modes/add_single_identity: git/configure_git_identity core/save_identity_state
```

### Compilation Process

#### Individual Libraries

```bash
cd lib
./rebuild.sh compile
```

For each library:

1. Reads `<lib>/_manifest.txt`
2. Resolves function file paths
3. Strips shebangs
4. Combines in dependency order
5. Outputs to `<lib>/_compiled.sh`

#### Combined Libraries

```bash
cd lib
./compile-all.sh
```

Produces three artifacts:

**1. Readable Combined (`git-lib.compiled.sh`)**

- All 16 libraries combined
- Comments and formatting preserved
- 5,528 lines, 165KB
- Best for debugging

**2. Minified Combined (`git-lib.compiled.min.sh`)**

- Comments stripped
- Whitespace removed
- 3,374 lines, 97KB (39% smaller)
- Best for production/distribution

**3. Standalone Script (`../git-setup.standalone.sh`)**

- Minified library + main script
- Zero external dependencies
- 3,693 lines, 106KB
- Best for sharing/portability

### Compilation Best Practices

The system implements these best practices:

✅ **Dependency Resolution** - 5-layer topological sort
✅ **Shebang Stripping** - Prevents duplicate shebangs
✅ **Self-Exclusion** - Skips `_compiled.sh` files
✅ **Executable Permissions** - Auto-sets +x
✅ **Timestamps** - Generation tracking
✅ **Minification** - Optional size reduction
✅ **POSIX Compliance** - No

## Development Workflow

### Adding a New Function

1. **Create function file**:

   ```bash
   cat > lib/mylib/my_function.sh <<'EOF'
   #!/bin/sh
   # Description of function
   my_function() {
       # Implementation
   }
   EOF
   ```

2. **Update manifest**:

   ```bash
   # Add to lib/mylib/_manifest.txt
   my_function: dependency1 dependency2
   ```

3. **Rebuild**:

   ```bash
   cd lib
   ./compile-all.sh
   ```

4. **Test**:

   ```bash
   cd ..
   ./git-setup.sh --diagnose
   ```

### Adding Cross-Library Dependencies

Use `library/function` notation in manifests:

```text
# In lib/mylib/_manifest.txt
my_function: core/validate_email ui/print_info
```

The master manifest generator resolves these automatically.

### Creating a New Library

1. **Create directory structure**:

   ```bash
   mkdir -p lib/newlib
   ```

2. **Create manifest**:

   ```bash
   cat > lib/newlib/_manifest.txt <<'EOF'
   # New Library Functions
   function1:
   function2: function1
   EOF
   ```

3. **Add functions**:

   ```bash
   touch lib/newlib/function1.sh
   touch lib/newlib/function2.sh
   ```

4. **Rebuild**:

   ```bash
   cd lib
   ./compile-all.sh
   ```

## Testing

### Testing Individual Functions

Source the compiled library and test:

```bash
. lib/git-lib.compiled.sh

# Test a function
_gs_validate_email "test@example.com"
echo $?  # Should be 0
```

### Testing Full Integration

```bash
./git-setup.sh --diagnose
./git-setup.sh --help
./git-setup.sh --test
```

### Debug Mode

Enable debug output:

```bash
DEBUG=1 ./git-setup.sh --diagnose
```

## Performance

### Load Time Comparison

- **Before (manual sourcing)**: 50+ file I/O operations (~50-100ms)
- **After (compiled library)**: 1 file I/O operation (~1-2ms)
- **Improvement**: ~50x faster startup

### Size Optimization

| Artifact             | Size   | Lines  | Description                       |
| -------------------- | ------ | ------ | --------------------------------- |
| Individual libraries | ~180KB | ~6,000 | 16 separate `_compiled.sh` files  |
| Readable combined    | 165KB  | 5,528  | All libraries, comments preserved |
| Minified combined    | 97KB   | 3,374  | 39% smaller, comments stripped    |
| Standalone script    | 106KB  | 3,693  | Minified library + main script    |

## Troubleshooting

### Rebuild Fails

```bash
# Check for syntax errors
cd lib
sh -n git-lib.compiled.sh

# Verify manifests
grep -r "nonexistent" */_manifest.txt
```

### Missing Functions

```bash
# Check if function is in manifest
grep -r "function_name" */_manifest.txt

# Check if function file exists
find lib -name "function_name.sh"

# Rebuild from scratch
cd lib
rm -f */_compiled.sh _compiled.sh
./compile-all.sh
```

### Wrong Load Order

Dependencies must be declared in manifests:

```bash
# Find function dependencies
grep "function_name" lib/master_manifest.txt

# Update manifest if needed
vim lib/mylib/_manifest.txt

# Rebuild
cd lib && ./compile-all.sh
```

## File Format Standards

### Function Files

```sh
#!/bin/sh
# Brief description of function
#
# Usage: function_name <arg1> <arg2>
#
# Parameters:
#   arg1 - Description
#   arg2 - Description
#
# Returns:
#   0 on success, 1 on error

function_name() {
    # Implementation
}
```

### Manifest Files

```text
# Comment describing this section
function_name:
function_with_deps: dep1 dep2
function_cross_lib: other_lib/function

# Another section
another_function: function_with_deps
```

### Naming Conventions

- **Functions**: `_gs_snake_case` (gs = git-setup prefix)
- **Libraries**: lowercase, singular (e.g., `core`, `git`, `ssh`)
- **Files**: Match function name (e.g., `validate_email.sh`)
- **Manifests**: Always `_manifest.txt`
- **Compiled**: Always `_compiled.sh`

## Architecture Decisions

### Why POSIX Shell?

- **Portability**: Runs everywhere (Linux, macOS, BSD, WSL)
- **No Dependencies**: Available on all Unix-like systems
- **Simplicity**: Easier to audit and understand
- **Performance**: Fast startup, low memory

### Why Compiled Libraries?

- **Speed**: 50x faster load time vs manual sourcing
- **Reliability**: Guaranteed correct load order
- **Distribution**: Single file easier to share
- **Size**: Minification reduces bandwidth

### Why Modular Design?

- **Maintainability**: Easy to find and modify functions
- **Testability**: Test libraries independently
- **Reusability**: Libraries can be used by other scripts
- **Clarity**: Clear separation of concerns

## See Also

- [`../README.md`](../README.md) - Main Git Setup documentation
- [`compile-all.sh`](compile-all.sh) - Comprehensive build script
- [`rebuild.sh`](rebuild.sh) - Library rebuild utility
- [`_loader/README.md`](_loader/README.md) - Loader framework docs
