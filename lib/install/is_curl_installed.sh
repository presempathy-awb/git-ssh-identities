#!/bin/sh
# Check if curl is installed
# No dependencies

# Usage: if _gs_is_curl_installed; then ...
_gs_is_curl_installed() {
	command -v curl >/dev/null 2>&1
}
