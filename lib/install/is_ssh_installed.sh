#!/bin/sh
# Check if ssh client is installed
# No dependencies

# Usage: if _gs_is_ssh_installed; then ...
_gs_is_ssh_installed() {
	command -v ssh >/dev/null 2>&1 && command -v ssh-keygen >/dev/null 2>&1
}
