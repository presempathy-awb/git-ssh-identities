#!/bin/sh
# lib/file/check_network.sh - Check if network is available (POSIX-compliant)
# Sourced by git-setup.sh

# Check if network is available (can reach internet)
# Usage: if _gs_check_network; then ...
# Returns: 0 if online, 1 if offline
_gs_check_network() {
	_timeout_secs="${1:-5}"

	# Try multiple reliable endpoints
	for _endpoint in "https://github.com" "https://api.github.com" "https://1.1.1.1"; do
		if curl -s --connect-timeout "${_timeout_secs}" --max-time "${_timeout_secs}" \
			-o /dev/null -w '' "${_endpoint}" 2>/dev/null; then
			return 0
		fi
	done

	return 1
}
