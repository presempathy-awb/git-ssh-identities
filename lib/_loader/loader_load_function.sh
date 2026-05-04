#!/bin/sh
# Recursively load a function with its dependencies
# Dependencies: constants.sh, _loader_error.sh, loader_is_loaded.sh, loader_resolve_path.sh, loader_get_dependencies.sh, loader_source_file.sh

# Usage: loader_load_function <lib_dir> <function_name> [manifest_path]
# Loads function and all its dependencies recursively
loader_load_function() {
	_lib_dir="$1"
	_func="$2"
	_manifest="$3"

	[ -z "${_lib_dir}" ] && {
		_loader_error "loader_load_function: library directory required" 1
		return 1
	}

	[ -z "${_func}" ] && {
		_loader_error "loader_load_function: function name required" 1
		return 1
	}

	# Strip .sh extension
	_func_clean="${_func%.sh}"

	# Check if already loaded
	if loader_is_loaded "${_func_clean}"; then
		return 0
	fi

	# Resolve function path
	_file=$(loader_resolve_path "${_lib_dir}" "${_func_clean}") || return 1

	# Get dependencies (from manifest if provided, else from file header)
	_deps=$(loader_get_dependencies "${_file}" "${_manifest}")

	# Load dependencies first (recursively)
	if [ -n "${_deps}" ]; then
		# Use process substitution alternative for POSIX
		# Save to temp variable to avoid subshell issue with pipes
		_old_ifs="${IFS}"
		IFS='
'
		_dep_error=0
		for _dep in ${_deps}; do
			if [ -n "${_dep}" ]; then
				# Check if this is a cross-library dependency (contains /)
				case "${_dep}" in
				*/*)
					# Cross-library dependency format: library/function
					_dep_lib="${_dep%%/*}"
					_dep_func="${_dep#*/}"

					# Check if function already loaded
					if ! loader_is_loaded "${_dep_func}"; then
						# Ensure the external library loader is sourced
						_dep_lib_dir="${_lib_dir}/../${_dep_lib}"
						_dep_loader="${_dep_lib_dir}/_loader.sh"

						if [ -f "${_dep_loader}" ]; then
							# Source the library loader (sets up load_* functions)
							# shellcheck disable=SC1090  # Dynamic sourcing is intentional
							. "${_dep_loader}"

							# Call the library-specific load function
							_load_func="load_${_dep_lib}"
							if command -v "${_load_func}" >/dev/null 2>&1; then
								if ! "${_load_func}" "${_dep_func}"; then
									_loader_error "Failed to load cross-library dependency: ${_dep}" 1
									_dep_error=1
									break
								fi
							else
								_loader_error "Load function not found for library: ${_dep_lib}" 1
								_dep_error=1
								break
							fi
						else
							_loader_error "Loader not found for library: ${_dep_lib} at ${_dep_loader}" 1
							_dep_error=1
							break
						fi
					fi
					;;
				*)
					# Same-library dependency - recursive call
					if ! loader_load_function "${_lib_dir}" "${_dep}" "${_manifest}"; then
						_dep_error=1
						break
					fi
					;;
				esac
			fi
		done
		IFS="${_old_ifs}"

		# Check if any dependency failed
		[ "${_dep_error}" = "1" ] && return 1
	fi

	# Load the function itself
	loader_source_file "${_file}" "${_func_clean}" || return 1

	return 0
}
