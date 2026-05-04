#!/bin/sh
# Check if git is installed
# No dependencies

# Usage: if _gs_is_git_installed; then ...
_gs_is_git_installed() {
	command -v git >/dev/null 2>&1
}
