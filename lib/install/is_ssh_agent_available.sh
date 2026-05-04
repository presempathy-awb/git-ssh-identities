#!/bin/sh
# Check if ssh-agent is available
# No dependencies

# Usage: if _gs_is_ssh_agent_available; then ...
_gs_is_ssh_agent_available() {
	command -v ssh-agent >/dev/null 2>&1
}
