#!/bin/sh
# lib/string/dirname.sh - Get dirname of path (POSIX-compliant)
# Sourced by git-setup.sh

# Get dirname of path (like ${var%/*} in bash)
# Usage: dir=$(_gs_dirname "/path/to/file.txt")
_gs_dirname() {
	dirname "$1"
}
