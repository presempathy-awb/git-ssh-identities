#!/bin/sh
# Get list of missing required tools as colon-separated string
# Dependencies: is_git_installed, is_ssh_installed, is_curl_installed

# Usage: missing=$(_gs_get_missing_deps)
_gs_get_missing_deps() {
	_missing=""

	if ! _gs_is_git_installed; then
		_missing="${_missing}git:"
	fi
	if ! _gs_is_ssh_installed; then
		_missing="${_missing}ssh:"
	fi
	if ! _gs_is_curl_installed; then
		_missing="${_missing}curl:"
	fi

	# Remove trailing colon
	echo "${_missing%:}"
}
