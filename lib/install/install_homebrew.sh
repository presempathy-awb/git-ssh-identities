#!/bin/sh
# Install Homebrew on macOS
# Dependencies: core/print_error, core/print_info, core/print_warn, core/print_dry, core/print_success, core/detect_os, core/prompt_yn

# Usage: _gs_install_homebrew
_gs_install_homebrew() {
	_dry_run="${GIT_SETUP_DRY_RUN:-false}"

	if [ "$(_gs_detect_os)" != "macos" ]; then
		_gs_print_error "Homebrew is only for macOS"
		return 1
	fi

	if command -v brew >/dev/null 2>&1; then
		_gs_print_info "Homebrew already installed"
		return 0
	fi

	_gs_print_warn "Homebrew is recommended for installing additional tools on macOS"

	if ! _gs_prompt_yn "Install Homebrew?" "y"; then
		_gs_print_info "Skipping Homebrew installation"
		return 0
	fi

	if [ "${_dry_run}" = "true" ]; then
		_gs_print_dry "Would install Homebrew"
		return 0
	fi

	_gs_print_info "Installing Homebrew..."

	# Official Homebrew install script
	if ! /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"; then
		_gs_print_error "Failed to install Homebrew"
		return 1
	fi

	# Add to PATH for this session
	if [ -f /opt/homebrew/bin/brew ]; then
		eval "$(/opt/homebrew/bin/brew shellenv)"
	elif [ -f /usr/local/bin/brew ]; then
		eval "$(/usr/local/bin/brew shellenv)"
	fi

	_gs_print_success "Homebrew installed"
	return 0
}
