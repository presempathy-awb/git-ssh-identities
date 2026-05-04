# Install Library Functions

Cross-platform dependency installation and package management functions.

## Overview

Provides automated dependency checking and installation across multiple platforms:

- **macOS**: Homebrew
- **Debian/Ubuntu**: apt
- **Fedora**: dnf
- **RHEL/CentOS**: dnf/yum
- **Arch**: pacman
- **Alpine**: apk
- **SUSE**: zypper
- **FreeBSD**: pkg

## Core Functions

### Dependency Checking

- [`is_git_installed.sh`](is_git_installed.sh) - Check if git is installed
- [`is_ssh_installed.sh`](is_ssh_installed.sh) - Check if SSH client is installed
- [`is_curl_installed.sh`](is_curl_installed.sh) - Check if curl is installed
- [`is_ssh_agent_available.sh`](is_ssh_agent_available.sh) - Check if ssh-agent is available
- [`check_required_commands.sh`](check_required_commands.sh) - Check all required commands
- [`get_missing_deps.sh`](get_missing_deps.sh) - Get list of missing dependencies

### Package Management

- [`get_package_manager.sh`](get_package_manager.sh) - Detect system package manager
- [`get_install_cmd.sh`](get_install_cmd.sh) - Get install command for package
- [`get_update_cmd.sh`](get_update_cmd.sh) - Get update command for package manager
- [`install_package.sh`](install_package.sh) - Install a package using system package manager

### Package Names

- [`get_git_package.sh`](get_git_package.sh) - Get git package name for OS
- [`get_ssh_client_package.sh`](get_ssh_client_package.sh) - Get SSH client package name
- [`get_ssh_server_package.sh`](get_ssh_server_package.sh) - Get SSH server package name
- [`get_curl_package.sh`](get_curl_package.sh) - Get curl package name
- [`get_optional_tools.sh`](get_optional_tools.sh) - Get list of optional enhancement tools

### Installation Functions

- [`install_dependencies.sh`](install_dependencies.sh) - Install all required dependencies
- [`install_git.sh`](install_git.sh) - Install git
- [`install_ssh_client.sh`](install_ssh_client.sh) - Install SSH client
- [`install_ssh_server.sh`](install_ssh_server.sh) - Install SSH server
- [`install_curl.sh`](install_curl.sh) - Install curl
- [`install_homebrew.sh`](install_homebrew.sh) - Install Homebrew (macOS)
- [`install_optional_tools.sh`](install_optional_tools.sh) - Install optional tools (delta, gh, jq)

## Usage Example

```sh
#!/bin/sh
. installers/git/lib/install/_loader.sh

# Check and install dependencies
if ! is_git_installed || ! is_ssh_installed || ! is_curl_installed; then
    echo "Missing dependencies detected"
    install_dependencies
fi

# Install optional tools
install_optional_tools
```

## Supported Platforms

| Platform      | Package Manager | Status      |
| ------------- | --------------- | ----------- |
| macOS         | brew            | ✓ Supported |
| Debian/Ubuntu | apt             | ✓ Supported |
| Fedora        | dnf             | ✓ Supported |
| RHEL/CentOS   | dnf/yum         | ✓ Supported |
| Arch          | pacman          | ✓ Supported |
| Alpine        | apk             | ✓ Supported |
| SUSE          | zypper          | ✓ Supported |
| FreeBSD       | pkg             | ✓ Supported |

## Dependencies

Requires:

- Core library for output functions
- Platform library for OS detection
- Sudo access for system package installation (on most platforms)
