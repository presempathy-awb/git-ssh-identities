#!/bin/sh
# lib/modes/edit_identity.sh - Edit name, folder, or email for an identity (POSIX-compliant)
#
# Required variables: GIT_SETUP_STATE_FILE, GIT_SETUP_SSH_CONFIG, GIT_SETUP_GIT_CONFIG
# Required functions: _gs_print_header, _gs_print_info, _gs_print_success, _gs_print_error, _gs_print_warn
#   _gs_select_identity_from_list, _gs_save_identity_state, _gs_prompt, _gs_prompt_yn
#   _gs_add_conditional_include, _gs_remove_conditional_include (by path for one context)
#   _gs_validate_email

# Edit an identity's display name, code directory, or email
# Usage: _gs_edit_identity
_gs_edit_identity() {
	_state_file="${GIT_SETUP_STATE_FILE:-${HOME}/.ssh/.git-ssh-identities.json}"
	_git_config="${GIT_SETUP_GIT_CONFIG:-${HOME}/.gitconfig}"

	_gs_print_header "Edit Identity"

	_context=$(_gs_select_identity_from_list "Select identity to edit:") || return $?
	[ -z "${_context}" ] && return 1

	_state_line=$(grep "^context=${_context} " "${_state_file}" 2>/dev/null | head -n 1) || true
	if [ -z "${_state_line}" ]; then
		_gs_print_error "Identity '${_context}' not found in state file."
		return 1
	fi

	# Parse state line: context=X key=Y email=Z name="A B" dir=W default=V
	_key_path=$(echo "${_state_line}" | sed 's/.* key=\([^ ]*\).*/\1/')
	[ "${_key_path}" = "${_state_line}" ] && _key_path=""
	_email=$(echo "${_state_line}" | sed 's/.* email=\([^ ]*\).*/\1/')
	[ "${_email}" = "${_state_line}" ] && _email=""
	_name=$(echo "${_state_line}" | sed 's/.* name="\([^"]*\)".*/\1/' | sed 's/.* name=\([^ ]*\).*/\1/')
	# If name had no quotes, fallback
	_name_plain=$(echo "${_state_line}" | sed 's/.* name=\([^ ]*\).*/\1/')
	case "${_name}" in
		*dir=*|*default=*) _name="${_name_plain}" ;;
	esac
	_dir=$(echo "${_state_line}" | sed 's/.* dir=\([^ ]*\).*/\1/')
	[ "${_dir}" = "${_state_line}" ] && _dir=""
	[ "${_dir}" = "default" ] && _dir=""
	_default=$(echo "${_state_line}" | sed 's/.* default=\([^ ]*\).*/\1/')
	[ "${_default}" = "${_state_line}" ] && _default=""

	# Expand ~ in paths
	case "${_key_path}" in "~/"*) _key_path="${HOME}/${_key_path#\~/}" ;; "~") _key_path="${HOME}" ;; esac
	case "${_dir}" in "~/"*) _dir_expanded="${HOME}/${_dir#\~/}" ;; "~") _dir_expanded="${HOME}" ;; *) _dir_expanded="${_dir}" ;; esac

	_config_file="${HOME}/.gitconfig-${_context}"
	if [ -f "${_config_file}" ]; then
		_name_from_cfg=$(git config -f "${_config_file}" user.name 2>/dev/null) || true
		_email_from_cfg=$(git config -f "${_config_file}" user.email 2>/dev/null) || true
		[ -n "${_name_from_cfg}" ] && _name="${_name_from_cfg}"
		[ -n "${_email_from_cfg}" ] && _email="${_email_from_cfg}"
	fi

	printf '\n'
	_gs_print_info "Current values for '${_context}':"
	printf '  Display name: %s\n' "${_name}"
	printf '  Email:        %s\n' "${_email}"
	printf '  Code dir:     %s\n' "${_dir}"
	printf '\n'

	_gs_prompt "_change_what" "Change 1) Display name 2) Code directory 3) Email (e.g. 1 3 or all)" ""
	[ -z "${_change_what}" ] && _gs_print_info "Nothing to change." && return 0

	_new_name="${_name}"
	_new_email="${_email}"
	_new_dir="${_dir}"
	_changed_name=false
	_changed_dir=false
	_changed_email=false

	case "${_change_what}" in *1*|*[Nn]ame*|*[Aa]ll*)
		_gs_prompt "_new_name" "Display name" "${_name}"
		[ -n "${_new_name}" ] && _new_name="${_new_name}" && _changed_name=true
		;;
	esac
	case "${_change_what}" in *2*|*[Dd]ir*|*[Ff]older*|*[Aa]ll*)
		_gs_prompt "_new_dir" "Code directory" "${_dir}"
		[ -n "${_new_dir}" ] && _new_dir="${_new_dir}" && _changed_dir=true
		;;
	esac
	case "${_change_what}" in *3*|*[Ee]mail*|*[Aa]ll*)
		_gs_prompt "_new_email" "Email" "${_email}"
		[ -n "${_new_email}" ] && _new_email="${_new_email}" && _changed_email=true
		_gs_validate_email "${_new_email}" || { _gs_print_error "Invalid email."; return 1; }
		;;
	esac

	if [ "${_changed_name}" = "false" ] && [ "${_changed_dir}" = "false" ] && [ "${_changed_email}" = "false" ]; then
		_gs_print_info "No changes made."
		return 0
	fi

	if [ "${GIT_SETUP_DRY_RUN:-false}" = "true" ]; then
		_gs_print_info "DRY-RUN: Would update identity '${_context}' (name=${_new_name}, dir=${_new_dir}, email=${_new_email})"
		return 0
	fi

	# Update state file
	_gs_save_identity_state "${_context}" "${_key_path}" "${_new_email}" "${_new_name}" "${_new_dir}" "${_default}" || return 1

	# Update identity gitconfig
	if [ -f "${_config_file}" ]; then
		git config -f "${_config_file}" user.name "${_new_name}" 2>/dev/null || true
		git config -f "${_config_file}" user.email "${_new_email}" 2>/dev/null || true
	fi

	# If directory changed: remove old include, add new
	if [ "${_changed_dir}" = "true" ] && [ "${_new_dir}" != "${_dir}" ]; then
		_old_dir_slash="${_dir_expanded}/"
		case "${_dir_expanded}" in */) _old_dir_slash="${_dir_expanded}" ;; *) _old_dir_slash="${_dir_expanded}/" ;; esac
		_includes=$(git config --global --get-regexp '^includeIf\..*\.path$' 2>/dev/null) || true
		_target="${HOME}/.gitconfig-${_context}"
		echo "${_includes}" | while IFS= read -r _line; do
			[ -z "${_line}" ] && continue
			_key="${_line%% *}"
			_value="${_line#* }"
			case "${_value}" in
				"${_target}"|*".gitconfig-${_context}")
					_key_path_gitdir=$(echo "${_key}" | sed 's/includeIf\.gitdir:\(.*\)\.path/\1/')
					case "${_key_path_gitdir}" in
						"${_old_dir_slash}"|"${_dir_expanded}")
							git config --global --unset "${_key}" 2>/dev/null || true
						;;
					esac
				;;
			esac
		done
		_gs_add_conditional_include "${_context}" "${_new_dir}"
	fi

	_gs_print_success "Updated identity '${_context}'"
	return 0
}
