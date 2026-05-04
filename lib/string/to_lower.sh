#!/bin/sh
# lib/string/to_lower.sh - Convert string to lowercase (POSIX-compliant)
# Sourced by git-setup.sh

# Convert string to lowercase
# Usage: lower=$(_gs_to_lower "STRING")
_gs_to_lower() {
	echo "$1" | tr '[:upper:]' '[:lower:]'
}
