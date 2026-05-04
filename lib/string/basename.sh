#!/bin/sh
# lib/string/basename.sh - Get basename of path (POSIX-compliant)
# Sourced by git-setup.sh

# Get basename of path (like ${var##*/} in bash)
# Usage: name=$(_gs_basename "/path/to/file.txt")
_gs_basename() {
	basename "$1"
}
