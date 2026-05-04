#!/bin/sh
# Create a master manifest with optimal loading order across all libraries
# Analyzes dependencies across libraries and generates a topologically sorted manifest
#
# Usage: loader_create_master_manifest <lib_parent_dir> <output_file>
# Example: loader_create_master_manifest "/path/to/lib" "/path/to/master_manifest.txt"

loader_create_master_manifest() {
	_parent_dir="$1"
	_output="$2"

	if [ -z "${_parent_dir}" ] || [ -z "${_output}" ]; then
		printf "Error: loader_create_master_manifest requires parent_dir and output_file\n" >&2
		return 1
	fi

	if [ ! -d "${_parent_dir}" ]; then
		printf "Error: Directory not found: %s\n" "${_parent_dir}" >&2
		return 1
	fi

	# Temporary files for processing (use mktemp for safety)
	_tmp_dir="$(mktemp -d "${TMPDIR:-/tmp}/loader_manifest.XXXXXX")" || return 1
	_all_funcs="${_tmp_dir}/all_functions.txt"
	_all_deps="${_tmp_dir}/all_dependencies.txt"
	_dep_graph="${_tmp_dir}/dependency_graph.txt"
	_sorted="${_tmp_dir}/sorted.txt"

	# Clear temp files
	: >"${_all_funcs}"
	: >"${_all_deps}"
	: >"${_dep_graph}"

	printf "Scanning libraries in: %s\n" "${_parent_dir}"

	# Step 1: Collect all functions and their dependencies from all libraries
	_lib_count=0
	_func_count=0

	for _lib_dir in "${_parent_dir}"/*; do
		[ ! -d "${_lib_dir}" ] && continue

		_lib_name="$(basename "${_lib_dir}")"

		# Skip _loader directory
		[ "${_lib_name}" = "_loader" ] && continue

		_manifest="${_lib_dir}/_manifest.txt"
		[ ! -f "${_manifest}" ] && continue

		_lib_count=$((_lib_count + 1))
		printf "  Processing library: %s\n" "${_lib_name}"

		# Parse manifest and collect functions with their dependencies
		while IFS= read -r _line; do
			# Skip comments and empty lines
			case "${_line}" in
			\#* | '') continue ;;
			esac

			# Extract function name and dependencies
			_func_name="${_line%%:*}"
			_deps="${_line#*:}"

			# Skip if no function name
			[ -z "${_func_name}" ] && continue

			# Trim whitespace
			_func_name="$(printf '%s' "${_func_name}" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"
			_deps="$(printf '%s' "${_deps}" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"

			# Fully qualify the function name with library
			_qualified="${_lib_name}/${_func_name}"

			# Add to all functions list
			printf "%s\n" "${_qualified}" >>"${_all_funcs}"
			_func_count=$((_func_count + 1))

			# Process dependencies
			if [ -n "${_deps}" ]; then
				# Split dependencies on whitespace
				for _dep in ${_deps}; do
					[ -z "${_dep}" ] && continue

					# If dependency doesn't contain /, it's same-library
					case "${_dep}" in
					*/*)
						# Already qualified
						_qualified_dep="${_dep}"
						;;
					*)
						# Same library - qualify it
						_qualified_dep="${_lib_name}/${_dep}"
						;;
					esac

					# Record dependency: function -> depends on -> dep
					printf "%s:%s\n" "${_qualified}" "${_qualified_dep}" >>"${_all_deps}"
				done
			fi
		done <"${_manifest}"
	done

	printf "\nFound %s libraries with %s total functions\n" "${_lib_count}" "${_func_count}"

	# Step 2: Build dependency graph and calculate depth
	printf "\nCalculating dependency depths...\n"

	# Create function -> depth mapping
	_depth_file="${_tmp_dir}/depths.txt"
	: >"${_depth_file}"

	# Function to calculate depth recursively
	_calculate_depth() {
		_target="$1"
		_visited="$2"

		# Check for circular dependency
		case " ${_visited} " in
		*" ${_target} "*)
			printf "0\n"
			return
			;;
		esac

		# Get dependencies of this function
		_target_deps="$(grep "^${_target}:" "${_all_deps}" 2>/dev/null | cut -d: -f2)"

		# If no dependencies, depth is 0
		if [ -z "${_target_deps}" ]; then
			printf "0\n"
			return
		fi

		# Calculate max depth of dependencies
		_max_depth=0
		for _dep in ${_target_deps}; do
			_dep_depth="$(_calculate_depth "${_dep}" "${_visited} ${_target}")"
			[ "${_dep_depth}" -gt "${_max_depth}" ] && _max_depth="${_dep_depth}"
		done

		printf "%s\n" "$((_max_depth + 1))"
	}

	# Calculate depth for each function
	while IFS= read -r _func; do
		[ -z "${_func}" ] && continue
		_depth="$(_calculate_depth "${_func}" "")"
		printf "%s:%s\n" "${_depth}" "${_func}" >>"${_depth_file}"
	done <"${_all_funcs}"

	# Step 3: Sort by depth (topological sort)
	sort -t: -k1,1n -k2,2 "${_depth_file}" | cut -d: -f2- >"${_sorted}"

	# Step 4: Generate master manifest with layers
	{
		printf "# Master Manifest - Auto-generated Cross-Library Loading Order\n"
		printf "# Generated: %s\n" "$(date -u +"%Y-%m-%d %H:%M:%S UTC")"
		printf "# Total functions: %s from %s libraries\n" "${_func_count}" "${_lib_count}"
		printf "#\n"
		printf "# Format: library/function: dependency1 dependency2 ...\n"
		printf "# Dependencies use library/function notation for cross-library refs\n"
		printf "\n"

		_current_depth=""
		_layer_num=0

		while IFS= read -r _func; do
			[ -z "${_func}" ] && continue

			# Get depth for this function
			_this_depth="$(grep ":${_func}$" "${_depth_file}" | cut -d: -f1 | head -1)"

			# Print layer header when depth changes
			if [ "${_this_depth}" != "${_current_depth}" ]; then
				_current_depth="${_this_depth}"
				_layer_num=$((_layer_num + 1))
				printf "\n# Layer %s (Depth %s)\n" "${_layer_num}" "${_current_depth}"
			fi

			# Get dependencies for this function
			_func_deps="$(grep "^${_func}:" "${_all_deps}" 2>/dev/null | cut -d: -f2 | tr '\n' ' ' | sed 's/[[:space:]]*$//')"

			# Print function with dependencies
			if [ -n "${_func_deps}" ]; then
				printf "%s: %s\n" "${_func}" "${_func_deps}"
			else
				printf "%s:\n" "${_func}"
			fi
		done <"${_sorted}"

		printf "\n# End of master manifest - %s functions in %s layers\n" "${_func_count}" "${_layer_num}"
	} >"${_output}"

	# Cleanup (safety check)
	if [ -n "${_tmp_dir}" ] && [ -d "${_tmp_dir}" ]; then
		rm -rf "${_tmp_dir}"
	fi

	printf "\nMaster manifest created: %s\n" "${_output}"
	printf "  Functions: %s\n" "${_func_count}"
	printf "  Layers: %s\n" "${_layer_num}"
	printf "  Libraries: %s\n" "${_lib_count}"

	return 0
}
