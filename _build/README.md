# Library Compilation Guide

## Overview

This document describes the compilation system for the git identity management library system, test results, and recommendations for when to use compiled vs. non-compiled versions.

## What is Compilation?

The library system supports two loading modes:

1. **Non-compiled (Dynamic)**: Functions are loaded on-demand from individual `.sh` files
2. **Compiled (Static)**: All library functions are pre-combined into single optimized files

## Best Practices for POSIX Shell Compilation

### What We Implement ✓

1. **Strip Shebangs** - Remove `#!/bin/sh` from included files (only one at top)
2. **Prevent Self-Inclusion** - Skip `_compiled.sh` files when compiling
3. **Dependency Ordering** - Use manifests to control load order
4. **Syntax Validation** - Test compiled files with `bash -n`
5. **Timestamping** - Add generation timestamp to compiled files
6. **Optional Minification** - Strip comments and whitespace for production

### Additional Best Practices

1. **Always validate syntax** before and after compilation
2. **Preserve string literals** - Don't minify quoted strings
3. **Keep variable names** - Don't obfuscate (makes debugging impossible)
4. **Use version control** - Git tag compiled versions for releases
5. **Test thoroughly** - Compiled files may behave differently than sourced
6. **Document dependencies** - Maintain accurate manifest files

### Trade-offs

| Feature          | Benefit        | Cost                   | Recommendation   |
| ---------------- | -------------- | ---------------------- | ---------------- |
| Strip comments   | 30-40% smaller | Harder to debug        | Production only  |
| Strip whitespace | 10-20% smaller | Less readable          | Production only  |
| Minify variables | Minimal gain   | Breaks debugging       | ❌ Don't do      |
| Gzip compression | 70-80% smaller | Requires decompression | For distribution |

### What NOT To Do ❌

1. ❌ **Don't minify variable names** - Shell doesn't benefit and breaks debugging
2. ❌ **Don't strip all comments** - Keep license headers and critical docs
3. ❌ **Don't compile in development** - Slows iteration and debugging
4. ❌ **Don't include compiled files in git** - They're generated artifacts
5. ❌ **Don't forget syntax validation** - Always test after compilation

## Compilation Tools

### Individual Library Compilation

```bash
loader_compile_library <lib_dir> <manifest_path> <output_file> [minify]
```

Compiles a single library (e.g., `ui`, `log`, `platform`) into one file.

**Parameters:**

- `lib_dir` - Directory containing the library
- `manifest_path` - Path to library manifest file
- `output_file` - Path where compiled file will be written
- `minify` - Optional: `"1"` to strip comments/whitespace (default: readable)

**Examples:**

```bash
. ./_loader.sh

# Readable compilation (default)
loader_compile_library "./ui" "./ui/_manifest.txt" "ui/_compiled.sh"

# Minified compilation (~40% smaller)
loader_compile_library "./ui" "./ui/_manifest.txt" "ui/_compiled.sh" "1"
```

### Master Library Compilation

```bash
loader_compile_master <lib_parent_dir> <master_manifest> <output_file> [minify]
```

Compiles ALL libraries into a single file, using the master manifest for optimal cross-library dependency ordering.

**Parameters:**

- `parent_dir` - Parent directory containing all libraries
- `master_manifest` - Path to master manifest file
- `output_file` - Path where compiled file will be written
- `minify` - Optional: `"1"` to strip comments/whitespace (default: readable)

**Examples:**

```bash
. ./_loader.sh

# Readable compilation (development)
loader_compile_master "." "./master_manifest.txt" "_compiled.sh"

# Minified compilation (production)
loader_compile_master "." "./master_manifest.txt" "_compiled.sh" "1"
```

**Minification Results:**

- Regular: 4,254 lines, 129KB (readable, preserves comments/formatting)
- Minified: 2,938 lines, 87KB (40% size reduction)
- Gzipped: ~15KB (88% reduction from regular)

## Test Results

### Compilation Success Rate

All libraries compiled successfully:

| Library  | Status | Size (lines) | Syntax Check |
| -------- | ------ | ------------ | ------------ |
| backup   | N/A    | -            | -            |
| core     | ✓      | 244          | ✓            |
| env      | ✓      | 134          | ✓            |
| file     | ✓      | 141          | ✓            |
| git      | ✓      | 611          | ✓            |
| github   | ✓      | 435          | ✓            |
| input    | ✓      | 109          | ✓            |
| install  | ✓      | 677          | ✓            |
| list     | ✓      | 82           | ✓            |
| log      | ✓      | 47           | ✓            |
| modes    | ✓      | 966          | ✓            |
| platform | ✓      | 144          | ✓            |
| sed      | ✓      | 90           | ✓            |
| ssh      | ✓      | 870          | ✓            |
| string   | ✓      | 76           | ✓            |
| ui       | ✓      | 178          | ✓            |
| wizard   | ✓      | 515          | ✓            |

**Total**: 16/16 libraries (100% success)

### Master Compilation

- **Status**: ✓ SUCCESS
- **Output size**: 4,254 lines
- **Functions included**: 70
- **Syntax check**: ✓ PASSED

### Performance Comparison

**Comprehensive Loading Benchmark** (143 individual files, 70 functions):

| Method                         | Avg Load Time | vs Naive          | vs Previous       |
| ------------------------------ | ------------- | ----------------- | ----------------- |
| **Naive Sourcing** (all files) | 104ms         | baseline          | -                 |
| **Dynamic Loader** (selective) | 26ms          | 🚀 **70% faster** | -                 |
| **Compiled** (single file)     | 13ms          | 🚀 **80% faster** | 🚀 **50% faster** |

**Key Takeaways:**

- ✓ Compiled loading is **50% faster** than dynamic loader
- ✓ Compiled loading is **8x faster** than naive sourcing
- ✓ Dynamic loader is **4x faster** than naive sourcing (even without compilation)
- ✓ Savings scale with number of files (143 files → 1 compiled file)

**Per-Library Performance** (individual library tests):

| Library  | Compiled | Non-compiled | Improvement |
| -------- | -------- | ------------ | ----------- |
| ui       | 0.003s   | 0.007s       | 57%         |
| log      | 0.003s   | 0.009s       | 67%         |
| platform | 0.003s   | 0.009s       | 67%         |

## Compiled File Structure

Compiled files follow this structure:

```bash
#!/bin/sh
# Compiled library - auto-generated by loader_compile_library
# DO NOT EDIT - This file is automatically generated
# Generated: 2026-01-30 01:57:01 UTC

# === Function: colors ===
# [function code without shebang]

# === Function: print_info ===
# [function code without shebang]

# === End of compiled library (10 functions) ===
```

**Key features:**

- Single shebang at top
- Timestamp for tracking
- Function separators for readability
- No internal shebangs (stripped)
- Footer with function count

## Recommendations

### ✅ Use Compiled Versions For

1. **Production Deployments**
   - Faster startup time (40-67% improvement)
   - Single file distribution
   - Reduced I/O operations

2. **Embedded/Constrained Systems**
   - Slow disk I/O
   - Limited file handles
   - Memory-mapped execution

3. **Single-File Distribution**
   - Package managers
   - Standalone installers
   - Portable scripts

4. **CI/CD Pipelines**
   - Faster test execution
   - Predictable performance
   - Reduced file system operations

### ⚠️ Use Non-Compiled (Dynamic) Loaders For

1. **Development**
   - Easier debugging (stack traces show actual file)
   - Hot-reloading during development
   - Clearer error messages with file paths

2. **Selective Loading**
   - Load only needed functions
   - Smaller memory footprint
   - Conditional feature loading

3. **Maintenance**
   - Edit individual functions without recompilation
   - Easier code review (file-based)
   - Better version control granularity

4. **Testing**
   - Mock individual functions
   - Isolated unit tests
   - Incremental testing

## Recommended Approach

### Default: Non-Compiled (Current)

The main script **SHOULD continue using non-compiled loaders** by default because:

- ✓ Development-friendly
- ✓ Easier debugging
- ✓ Flexible loading
- ✓ Easier maintenance
- ✓ Better for version control

### Optional: Compiled Mode

Provide an **optional compiled mode** for production users:

#### Option 1: Environment Variable

```bash
# Non-compiled (default)
./git-identity-manager.sh

# Compiled mode
GITID_USE_COMPILED=1 ./git-identity-manager.sh
```

#### Option 2: Installation Target

```bash
# Development/source install
make install

# Optimized/compiled install
make install-optimized
```

#### Option 3: Separate Script

```bash
# Development version
./git-identity-manager.sh

# Optimized version
./git-identity-manager-optimized.sh
```

## Implementation Strategy

### Phase 1: Keep Current Approach ✓

Continue using non-compiled loaders (current state).

### Phase 2: Add Optional Compilation (Future)

```bash
# In main script, add:
if [ "${GITID_USE_COMPILED:-0}" = "1" ] && [ -f "${LIB_DIR}/_compiled.sh" ]; then
    . "${LIB_DIR}/_compiled.sh"
else
    . "${LIB_DIR}/_loader.sh"
fi
```

### Phase 3: Build/Install Integration (Future)

```makefile
# Makefile or build script
compile-libs:
 cd installers/git/lib && \
 . ./_loader.sh && \
 loader_compile_master "." "master_manifest.txt" "_compiled.sh"

install-optimized: compile-libs
 # Install with compiled version
```

## Quick Rebuild Command

For convenience, use the [`rebuild.sh`](rebuild.sh) script to regenerate manifests and recompile after making code changes:

```bash
# Regenerate manifests only (default)
./rebuild.sh

# Regenerate manifests and compile (readable, for testing)
./rebuild.sh compile

# Regenerate manifests and compile (minified, for production)
./rebuild.sh minify

# Regenerate, compile, and test everything
./rebuild.sh test
```

The rebuild script automatically:

1. Regenerates the master manifest (if loader supports it)
2. Cleans old `_compiled.sh` files
3. Compiles all libraries in dependency order
4. Compiles the master combined file
5. Optionally runs test suite

**Use after:** Making changes to library functions or manifest files.

## Testing

### Run Compilation Tests

```bash
cd installers/git/lib
./test_compilation.sh
```

This tests:

- Individual library compilation (all 16 libraries)
- Master compilation (combined file)
- Performance comparison
- File structure validation
- Syntax verification

### Run Loader Tests

```bash
cd installers/git/lib
./test_loaders.sh
```

This tests:

- Master loader initialization
- Cross-library loading
- Individual library access
- Dynamic function loading

### Run Performance Benchmarks

```bash
cd installers/git/lib
./benchmark_loading.sh
```

Compares loading performance of three approaches:

1. **Naive sourcing** - Source all 143 individual files
2. **Dynamic loader** - Selective loading with loader framework
3. **Compiled** - Single compiled file

Results: Compiled is **50% faster** than dynamic loader, **8x faster** than naive sourcing.

## Known Issues

### Linting False Positive

The file [`test_loaders.sh`](test_loaders.sh:10) shows a linting error:

```bash
if statement must end with "fi" (Trunk)
```

**Status**: False positive
**Verification**: `bash -n test_loaders.sh` passes successfully
**Cause**: Likely shfmt parser confusion with complex test structure
**Impact**: None - script syntax is valid

## Conclusion

**Current Recommendation**: Continue using non-compiled loaders as the default.

**Future Option**: Provide compiled version as an opt-in optimization for production deployments.

**Performance Gain**: 40-67% faster loading with compiled versions.

**Trade-off**: Development/maintenance flexibility vs. production performance.

## Compiled File Locations

When you run the compilation tests, files are created in the following locations:

### Individual Library Compilations

Each library gets its own `_compiled.sh` file in its directory (all gitignored):

- [`core/_compiled.sh`](core/_compiled.sh) - 244 lines
- [`ui/_compiled.sh`](ui/_compiled.sh) - 178 lines
- [`log/_compiled.sh`](log/_compiled.sh) - 47 lines
- [`platform/_compiled.sh`](platform/_compiled.sh) - 144 lines
- [`git/_compiled.sh`](git/_compiled.sh) - 611 lines
- [`ssh/_compiled.sh`](ssh/_compiled.sh) - 870 lines
- [`github/_compiled.sh`](github/_compiled.sh) - 435 lines
- [`install/_compiled.sh`](install/_compiled.sh) - 677 lines
- [`modes/_compiled.sh`](modes/_compiled.sh) - 966 lines
- [`wizard/_compiled.sh`](wizard/_compiled.sh) - 515 lines
- [`env/_compiled.sh`](env/_compiled.sh) - 134 lines
- [`file/_compiled.sh`](file/_compiled.sh) - 141 lines
- [`input/_compiled.sh`](input/_compiled.sh) - 109 lines
- [`list/_compiled.sh`](list/_compiled.sh) - 82 lines
- [`sed/_compiled.sh`](sed/_compiled.sh) - 90 lines
- [`string/_compiled.sh`](string/_compiled.sh) - 76 lines

### Master Library File

All libraries combined into a single file at the lib root:

- [`_compiled.sh`](_compiled.sh) - 4,254 lines, 70 functions (gitignored)

**Note**: All `_compiled.sh` files are gitignored and regenerated by running [`test_compilation.sh`](test_compilation.sh).

## Test and Tool Files

- [`test_compilation.sh`](test_compilation.sh) - Comprehensive compilation test script
- [`test_loaders.sh`](test_loaders.sh) - Loader functionality test script
- [`_loader/loader_compile_library.sh`](_loader/loader_compile_library.sh) - Individual library compiler
- [`_loader/loader_compile_master.sh`](_loader/loader_compile_master.sh) - Master library compiler
- [`master_manifest.txt`](master_manifest.txt) - Master dependency manifest
- [`.gitignore`](.gitignore) - Ignores all `_compiled.sh` files
