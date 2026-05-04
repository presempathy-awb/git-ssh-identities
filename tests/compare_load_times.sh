#!/bin/sh
# Compare loading times between different library formats

_gs_compare_load_times() {
	_lib_dir="${1:-$(dirname "$0")/..}"
	_iterations="${2:-10}"

	echo "=== Library Load Time Comparison ==="
	echo ""

	# Benchmark readable compiled library
	if [ -f "${_lib_dir}/git-lib.compiled.sh" ]; then
		echo "Readable compiled library:"
		_gs_benchmark_load_time "${_lib_dir}/git-lib.compiled.sh" "${_iterations}"
		echo ""
	fi

	# Benchmark minified compiled library
	if [ -f "${_lib_dir}/git-lib.compiled.min.sh" ]; then
		echo "Minified compiled library:"
		_gs_benchmark_load_time "${_lib_dir}/git-lib.compiled.min.sh" "${_iterations}"
		echo ""
	fi

	# Calculate size comparison
	if [ -f "${_lib_dir}/git-lib.compiled.sh" ] && [ -f "${_lib_dir}/git-lib.compiled.min.sh" ]; then
		_readable_size=$(wc -c <"${_lib_dir}/git-lib.compiled.sh")
		_minified_size=$(wc -c <"${_lib_dir}/git-lib.compiled.min.sh")
		_reduction=$((100 - (_minified_size * 100 / _readable_size)))

		echo "Size comparison:"
		printf "  Readable: %d bytes\n" "${_readable_size}"
		printf "  Minified: %d bytes (%d%% smaller)\n" "${_minified_size}" "${_reduction}"
	fi
}
