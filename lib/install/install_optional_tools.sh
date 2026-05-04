#!/bin/sh
# Install optional but recommended tools
# Dependencies: core/detect_os, core/get_package_manager, core/print_header, core/print_info, core/print_warn, core/print_success, core/prompt_yn, get_optional_tools, install_package

# Usage: _gs_install_optional_tools
_gs_install_optional_tools() {
	_os_type=$(_gs_detect_os)
	_pkg_mgr=$(_gs_get_package_manager)
	_dry_run="${GIT_SETUP_DRY_RUN:-false}"

	_gs_print_header "Optional Tools"

	printf 'These tools enhance the git-setup experience:\n'
	printf '\n'
	printf '  • delta - Better git diff viewer\n'
	printf '  • gh    - GitHub CLI for advanced operations\n'
	printf '  • jq    - JSON processor (used by some features)\n'
	printf '\n'

	if ! _gs_prompt_yn "Install optional tools?" "n"; then
		_gs_print_info "Skipping optional tools"
		return 0
	fi

	_tools=$(_gs_get_optional_tools "${_os_type}")

	if [ -z "${_tools}" ]; then
		_gs_print_warn "Optional tools installation not configured for ${_os_type}"
		return 0
	fi

	# Iterate over colon-separated tools
	_old_ifs="${IFS}"
	IFS=':'
	for _tool in ${_tools}; do
		[ -z "${_tool}" ] && continue

		# Determine check command
		_check_cmd=""
		case "${_tool}" in
		git-delta)
			_check_cmd="delta"
			;;
		github-cli)
			_check_cmd="gh"
			;;
		*)
			_check_cmd="${_tool}"
			;;
		esac

		if command -v "${_check_cmd}" >/dev/null 2>&1; then
			_gs_print_info "${_check_cmd} already installed"
			continue
		fi

		_gs_install_package "${_tool}" || _gs_print_warn "Could not install ${_tool} (continuing)"
	done
	IFS="${_old_ifs}"

	_gs_print_success "Optional tools installation complete"
}
