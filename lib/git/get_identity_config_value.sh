#!/bin/sh
# lib/git/get_identity_config_value.sh
# Get user info from identity gitconfig

# Source guard - only load once
case "${_GS_SOURCED_LIBS-}" in
*:get_identity_config_value:*) return 0 2>/dev/null || exit 0 ;;
esac
_GS_SOURCED_LIBS="${_GS_SOURCED_LIBS-}:get_identity_config_value:"

# Get user info from identity gitconfig
# Usage: name=$(_gs_get_identity_config_value "context" "user.name")
_gs_get_identity_config_value() {
	_context="$1"
	_key="$2"
	_config_file="${HOME}/.gitconfig-${_context}"

	if [ -f "${_config_file}" ]; then
		git config -f "${_config_file}" "${_key}" 2>/dev/null || true
	fi
}
