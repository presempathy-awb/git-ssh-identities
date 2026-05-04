#!/bin/sh
# Create a library-specific loader with load_* and list_* functions
# This centralizes all common loader logic to eliminate duplication
#
# Usage: loader_create_library <lib_name> <lib_dir> <manifest_path> <signature_file>
# Example: loader_create_library "core" "/path/to/core" "/path/to/_manifest.txt" "colors.sh"
#
# This will create:
#   - load_<lib_name>() function (with compiled version support)
#   - list_<lib_name>() function
#   - compile_<lib_name>() function

loader_create_library() {
    _lib_name="$1"
    _lib_dir="$2"
    _manifest_path="$3"
    _signature_file="$4"
    
    if [ -z "${_lib_name}" ] || [ -z "${_lib_dir}" ]; then
        _loader_error "loader_create_library: library name and directory required"
        return 1
    fi
    
    # Validate directory exists
    if [ ! -d "${_lib_dir}" ]; then
        _loader_error "loader_create_library: directory does not exist: ${_lib_dir}"
        return 1
    fi
    
    # Parse manifest configuration (library-specific overrides)
    loader_parse_manifest_config "${_manifest_path}"
    
    # Auto-load constants if enabled
    loader_auto_load_constants "${_lib_dir}"
    
    # Determine compiled file path
    _compiled_file="${_lib_dir}/${_lib_name}${LOADER_COMPILED_SUFFIX}"
    
    # Create the load function dynamically
    # We use eval to create a function with the library-specific name
    eval "
load_${_lib_name}() {
    _func=\"\$1\"
    
    # Check for compiled version first (if enabled and loading all)
    if [ -z \"\${_func}\" ] && [ \"\${LOADER_USE_COMPILED}\" = \"1\" ] && [ -f \"${_compiled_file}\" ]; then
        # Check if compiled version is newer than manifest
        if [ \"${_compiled_file}\" -nt \"${_manifest_path}\" ]; then
            # Source compiled version
            . \"${_compiled_file}\"
            return \$?
        fi
    fi
    
    # If specific function requested, load it with dependencies
    if [ -n \"\${_func}\" ]; then
        loader_load_function \"${_lib_dir}\" \"\${_func}\" \"${_manifest_path}\"
        return \$?
    fi
    
    # Default: load everything from manifest
    if [ ! -f \"${_manifest_path}\" ]; then
        # No manifest: load all files recursively
        loader_load_dir \"${_lib_dir}\" 1
        return \$?
    fi
    
    # Load all functions from manifest using framework
    _manifest_functions=\$(grep -v '^#' \"${_manifest_path}\" | grep -v '^[[:space:]]*\$' | cut -d: -f1)
    for _func_name in \${_manifest_functions}; do
        loader_is_loaded \"\${_func_name}\" || loader_load_function \"${_lib_dir}\" \"\${_func_name}\" \"${_manifest_path}\" || return 1
    done
    
    return 0
}
"
    
    # Create the list function dynamically
    eval "
list_${_lib_name}() {
    if [ -f \"${_manifest_path}\" ]; then
        printf \"Available ${_lib_name} library functions:\\\n\\\n\"
        grep -v '^#' \"${_manifest_path}\" | grep -v '^[[:space:]]*\$' | while IFS=: read -r _name _deps; do
            if [ -n \"\${_deps}\" ]; then
                printf \"  %s (deps: %s)\\\n\" \"\${_name}\" \"\${_deps}\"
            else
                printf \"  %s\\\n\" \"\${_name}\"
            fi
        done
    else
        printf \"Available ${_lib_name} library functions (no manifest):\\\n\\\n\"
        find \"${_lib_dir}\" -type f -name \"*.sh\" ! -name \"_*.sh\" ! -path \"*/\\_*/*\" | while IFS= read -r _file; do
            _name=\$(basename \"\${_file}\" .sh)
            # Extract dependencies from file if present
            _deps=\$(grep '^# Dependencies:' \"\${_file}\" 2>/dev/null | sed 's/^# Dependencies: //')
            if [ -n \"\${_deps}\" ]; then
                printf \"  %s (deps: %s)\\\n\" \"\${_name}\" \"\${_deps}\"
            else
                printf \"  %s\\\n\" \"\${_name}\"
            fi
        done | sort
    fi
}
"
    
    # Create the compile function dynamically
    eval "
compile_${_lib_name}() {
    loader_compile_library \"${_lib_dir}\" \"${_manifest_path}\" \"${_compiled_file}\"
    return \$?
}
"
    
    return 0
}
