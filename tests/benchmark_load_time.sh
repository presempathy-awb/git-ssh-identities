#!/bin/sh
# Benchmark library loading time

_gs_benchmark_load_time() {
	_lib_file="$1"
	_iterations="${2:-10}"

	if [ ! -f "${_lib_file}" ]; then
		echo "Error: Library file not found: ${_lib_file}" >&2
		return 1
	fi

	_total_time=0
	_i=0

	while [ "${_i}" -lt "${_iterations}" ]; do
		_start=$(date +%s%N 2>/dev/null || perl -MTime::HiRes=time -e 'printf "%.0f\n", time()*1000000000')

		# Source in subshell to avoid pollution
		(. "${_lib_file}") >/dev/null 2>&1

		_end=$(date +%s%N 2>/dev/null || perl -MTime::HiRes=time -e 'printf "%.0f\n", time()*1000000000')
		_elapsed=$((_end - _start))
		_total_time=$((_total_time + _elapsed))
		_i=$((_i + 1))
	done

	_avg_ns=$((_total_time / _iterations))
	_avg_ms=$((_avg_ns / 1000000))
	_avg_us=$((_avg_ns / 1000))

	printf "Library: %s\n" "$(basename "${_lib_file}")"
	printf "Iterations: %d\n" "${_iterations}"
	printf "Average time: %d.%03d ms (%d µs)\n" $((_avg_ms / 1)) $((_avg_us % 1000)) "${_avg_us}"

	return 0
}
