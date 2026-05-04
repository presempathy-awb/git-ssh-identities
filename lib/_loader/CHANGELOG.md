# Loader Framework Changelog

## Bug Fixes

### Critical: Subshell State Loss (Fixed)

**Problem**: Using pipes created subshells, causing `loader_mark_loaded` calls to be lost, resulting in duplicate loading of functions.

**Affected Files**:

- [`loader_load_function.sh`](loader_load_function.sh) - Line 38-43
- [`installers/git/lib/core/_loader.sh`](../core/_loader.sh) - Line 36-49
- [`installers/git/lib/ssh/_loader.sh`](../ssh/_loader.sh) - Line 36-49
- [`loader_load_dir.sh`](loader_load_dir.sh) - Line 23-27

**Root Cause**: POSIX shell pipes create subshells:

```sh
# BAD - Creates subshell, _LOADER_LOADED_FUNCTIONS changes don't persist
printf "%s\n" "${_deps}" | while IFS= read -r _dep; do
    loader_load_function "${_lib_dir}" "${_dep}"  # Changes lost!
done
```

**Solution**: Use command substitution and for loops instead:

```sh
# GOOD - No subshell, changes persist
_old_ifs="${IFS}"
IFS='
'
for _dep in ${_deps}; do
    IFS="${_old_ifs}"
    loader_load_function "${_lib_dir}" "${_dep}"  # Changes preserved!
done
IFS="${_old_ifs}"
```

**Impact**: Without this fix, functions would be sourced multiple times, causing:

- Performance degradation
- Potential variable overwrites
- Incorrect behavior with functions that have side effects on load

## Potential Improvements

### 1. Add Verbose/Debug Mode

Add a loader debug mode to trace loading operations:

```sh
# In constants.sh
_LOADER_DEBUG_MODE="${_LOADER_DEBUG_MODE:-0}"

# In loader_source_file.sh
if [ "${_LOADER_DEBUG_MODE}" = "1" ]; then
    printf "[LOADER] Loading: %s\n" "${_file}" >&2
fi
```

### 2. Circular Dependency Detection

Add detection for circular dependencies:

```sh
# Track loading stack
_LOADER_STACK=""

# In loader_load_function.sh before loading
case " ${_LOADER_STACK} " in
    *" ${_func_clean} "*)
        _loader_error "Circular dependency detected: ${_LOADER_STACK} -> ${_func_clean}" 1
        return 1
        ;;
esac

_LOADER_STACK="${_LOADER_STACK} ${_func_clean}"
# ... load function ...
_LOADER_STACK=$(printf "%s" "${_LOADER_STACK}" | sed "s/ ${_func_clean}//")
```

### 3. Performance: Manifest Caching

Cache parsed manifest in memory:

```sh
# In loader_get_dependencies.sh
if [ -n "${_manifest}" ] && [ -z "${_MANIFEST_CACHE}" ]; then
    _MANIFEST_CACHE=$(cat "${_manifest}")
fi
```

### 4. Better Error Messages

Include dependency chain in error messages:

```sh
_loader_error "Failed to load '${_func}' (required by: ${_DEPENDENCY_CHAIN})" 1
```

### 5. Load Time Tracking

Track and report loading time:

```sh
# Before load
_start=$(date +%s 2>/dev/null || printf "0")

# After load
_end=$(date +%s 2>/dev/null || printf "0")
_duration=$((_end - _start))
if [ "${_LOADER_DEBUG_MODE}" = "1" ]; then
    printf "[LOADER] Loaded %s in %ds\n" "${_func}" "${_duration}" >&2
fi
```

### 6. Lazy Loading Hints

Add manifest hints for optional/lazy loading:

```bash
# In manifest
function_name: dep1 dep2 #lazy
another_function: dep3 #optional
```

### 7. Parallel Loading (Advanced)

For shells that support it, load independent functions in parallel:

```sh
# Only for bash/zsh with job control
if [ -n "${BASH_VERSION}" ] || [ -n "${ZSH_VERSION}" ]; then
    # Load independent functions in background
    loader_load_function "${_lib_dir}" "func1" &
    loader_load_function "${_lib_dir}" "func2" &
    wait
fi
```

## Testing Recommendations

### 1. Create Test Suite

```sh
# tests/test_loader.sh
. /path/to/_loader/init.sh

# Test 1: Basic loading
loader_reset
load_core "colors"
assert loader_is_loaded "colors"

# Test 2: Dependency resolution
loader_reset
load_core "print_success"
assert loader_is_loaded "colors"
assert loader_is_loaded "log"
assert loader_is_loaded "log_info"

# Test 3: Duplicate prevention
loader_reset
load_core "colors"
_count=$(loader_list_loaded | grep -c colors)
assert [ "${_count}" -eq 1 ]

# Test 4: Error modes
loader_set_mode lenient
load_core "nonexistent_function"  # Should not exit
loader_set_mode strict
```

### 2. Performance Benchmarking

```sh
#!/bin/sh
# benchmark_loader.sh

echo "=== Loader Performance Benchmark ==="

# Test 1: Load all functions
_start=$(date +%s)
. /path/to/core/_loader.sh
_end=$(date +%s)
echo "Load all core functions: $((_end - _start))s"

# Test 2: Selective loading
loader_reset
_start=$(date +%s)
load_core "select_identity_from_list"
_end=$(date +%s)
echo "Selective load (with deps): $((_end - _start))s"

# Test 3: Already loaded (cache hit)
_start=$(date +%s)
load_core "colors"  # Already loaded
_end=$(date +%s)
echo "Cache hit: $((_end - _start))s"
```

### 3. POSIX Compliance Testing

Test on multiple shells:

```sh
#!/bin/sh
# test_shells.sh

for shell in /bin/sh /bin/bash /bin/dash /bin/zsh; do
    if [ -x "${shell}" ]; then
        echo "Testing with ${shell}..."
        "${shell}" -c '. /path/to/_loader/init.sh && load_core && printf "OK\n"'
    fi
done
```

## Known Limitations

1. **Subshell Context**: Functions loaded in subshells (e.g., within `$()` or backticks) won't persist
2. **Export**: Loaded functions are not automatically exported to child processes
3. **Unloading**: No mechanism to unload functions once loaded
4. **Name Conflicts**: No namespace isolation - functions can conflict with existing names
5. **Error Recovery**: In strict mode, there's no way to recover from errors mid-load

## Best Practices

1. **Always use manifests** for libraries with >10 functions
2. **Set error mode early** before any loading operations
3. **Use selective loading** in scripts that only need a few functions
4. **Test on multiple shells** if targeting broad compatibility
5. **Document dependencies** in both manifest and file headers for redundancy
6. **Avoid circular dependencies** - refactor shared code into separate functions
7. **Use descriptive function names** to avoid conflicts
8. **Reset in tests** using `loader_reset` before each test case

## Migration Guide

### From Old Loader

If migrating from the old monolithic loader:

```sh
# Old way
. /path/to/core/_loader.sh
load_all_core_functions

# New way (same result)
. /path/to/core/_loader.sh
# Functions loaded automatically by default

# Or with opt-out
CORE_NO_AUTO_LOAD=1 . /path/to/core/_loader.sh
load_core  # Explicit load
```

### Adding New Functions

1. Create function file: `my_function.sh`
2. Add dependencies in header:

   ```sh
   # Dependencies: colors.sh, log.sh
   ```

3. Add to manifest: `_manifest.txt`

   ```text
   my_function: colors log
   ```

4. Test loading:

   ```sh
   load_core "my_function"
   ```

## Version History

- **v2.0** (Current) - Fixed critical subshell bugs, added manifest support
- **v1.0** - Initial loader with basic dependency resolution
