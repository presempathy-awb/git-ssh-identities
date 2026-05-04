# Platform Library Functions

Cross-platform OS detection and system utilities for portable shell scripts.

## Functions

### [`detect_os.sh`](detect_os.sh)

Detect operating system type.

**Usage:**

```sh
os=$(detect_os)
# Returns: macos, debian, ubuntu, fedora, rhel, arch, alpine, suse, freebsd, unknown
```

### [`get_package_manager.sh`](get_package_manager.sh)

Get the system package manager.

**Usage:**

```sh
pm=$(get_package_manager)
# Returns: brew, apt, dnf, yum, pacman, apk, zypper, pkg, or empty
```

### [`has_sudo.sh`](has_sudo.sh)

Check if sudo is available and configured.

**Usage:**

```sh
if has_sudo; then
    sudo command
else
    command
fi
```

### [`is_bsd.sh`](is_bsd.sh)

Check if running on BSD system.

**Usage:**

```sh
if is_bsd; then
    # BSD-specific code
fi
```

### [`is_linux.sh`](is_linux.sh)

Check if running on Linux.

**Usage:**

```sh
if is_linux; then
    # Linux-specific code
fi
```

### [`is_macos.sh`](is_macos.sh)

Check if running on macOS.

**Usage:**

```sh
if is_macos; then
    # macOS-specific code
fi
```

## Examples

### OS-Specific Commands

```sh
#!/bin/sh
. installers/git/lib/platform/_loader.sh

if is_macos; then
    echo "Using macOS-specific commands"
    stat -f %m file
elif is_linux; then
    echo "Using Linux-specific commands"
    stat -c %Y file
fi
```

### Package Installation

```sh
#!/bin/sh
. installers/git/lib/platform/_loader.sh

pm=$(get_package_manager)
case "${pm}" in
    apt) sudo apt-get install package ;;
    dnf) sudo dnf install package ;;
    brew) brew install package ;;
    *) echo "Unsupported package manager" ;;
esac
```

### Conditional Sudo

```sh
#!/bin/sh
. installers/git/lib/platform/_loader.sh

if has_sudo; then
    sudo make install
else
    make install  # Hope for the best
fi
```

## Supported Platforms

- **macOS**: Darwin kernel
- **Linux**: Debian, Ubuntu, Fedora, RHEL, CentOS, Arch, Alpine, SUSE
- **BSD**: FreeBSD, OpenBSD, NetBSD
- **Unknown**: Falls back to generic POSIX behavior
