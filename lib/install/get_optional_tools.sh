#!/bin/sh
# Get optional tools list for OS (colon-separated)
# No dependencies

# Usage: tools=$(_gs_get_optional_tools "debian")
_gs_get_optional_tools() {
	_os_type="$1"
	case "${_os_type}" in
	macos | debian | ubuntu | fedora | rhel)
		echo "git-delta:gh:jq"
		;;
	arch)
		echo "git-delta:github-cli:jq"
		;;
	windows)
		echo "GitDelta.GitDelta:GitHub.cli:jqlang.jq"
		;;
	*)
		echo ""
		;;
	esac
}
