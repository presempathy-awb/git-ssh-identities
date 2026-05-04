#!/bin/sh
# Parse and apply configuration from manifest file
# Looks for lines starting with @ like: @LOADER_USE_COMPILED=1
#
# Usage: loader_parse_manifest_config <manifest_path>
# Example: loader_parse_manifest_config "/path/to/_manifest.txt"

loader_parse_manifest_config() {
    _manifest_config="$1"
    
    if [ -z "${_manifest_config}" ] || [ ! -f "${_manifest_config}" ]; then
        # No manifest or doesn't exist - not an error
        return 0
    fi
    
    # Extract configuration lines (start with @)
    _config_lines=$(grep '^@' "${_manifest_config}" 2>/dev/null)
    
    if [ -z "${_config_lines}" ]; then
        # No configuration in manifest
        return 0
    fi
    
    # Parse and apply each configuration
    _old_ifs="${IFS}"
    IFS='
'
    for _config_line in ${_config_lines}; do
        IFS="${_old_ifs}"
        
        # Remove @ prefix
        _config_line="${_config_line#@}"
        
        # Split on = to get variable name and value
        _var_name="${_config_line%%=*}"
        _var_value="${_config_line#*=}"
        
        # Skip if no = found or empty variable name
        if [ -z "${_var_name}" ] || [ "${_var_name}" = "${_config_line}" ]; then
            continue
        fi
        
        # Validate variable name (only allow LOADER_* variables for safety)
        case "${_var_name}" in
            LOADER_*)
                # Safe to set and export
                eval "export ${_var_name}='${_var_value}'"
                ;;
            *)
                printf "Warning: Ignoring non-LOADER variable in manifest: %s\n" "${_var_name}" >&2
                ;;
        esac
    done
    IFS="${_old_ifs}"
    
    return 0
}
