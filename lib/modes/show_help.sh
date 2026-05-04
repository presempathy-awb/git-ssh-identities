#!/bin/sh
# lib/modes/show_help.sh - Show help message (POSIX sh)

# Source guard - only load once
case "${_GS_SOURCED_LIBS-}" in
*:show_help:*) return 0 2>/dev/null || exit 0 ;;
esac
_GS_SOURCED_LIBS="${_GS_SOURCED_LIBS-}:show_help:"

# Show help message
# Usage: _gs_show_help
_gs_show_help() {
	cat <<'EOF'
Git & SSH Multi-Identity Setup

USAGE:
    git-setup.sh [OPTIONS]

OPTIONS:
    --help, -h       Show this help message
    --wizard         Interactive setup wizard for new identities
    --install        Install required dependencies (git, ssh, curl)
    --check-network  Check if network connectivity is available
    --dry-run        Show what would be done without making changes
    --restore        Restore SSH/Git configs from most recent backup
    --list           List currently configured identities
    --test           Test all configured GitHub connections
    --add            Add a new identity without full reconfiguration
    --remove         Remove an existing identity
    --rotate         Rotate (regenerate) key for an existing identity
    --verify         Verify GitHub username for each configured token
    --diagnose       Run diagnostics on current setup
    --status         Quick status dashboard showing all identities
    --copy-key       Copy a public key to clipboard
    --fix-remotes    Migrate existing repos to use correct SSH hosts
    --fix-permissions Fix SSH file/directory permissions
    --fix-connections Re-upload SSH keys for failed connections (uses saved PATs)
    --cleanup        Clean up orphaned gitconfig includes
    --edit           Edit name, code directory, or email for an identity
    --export         Export identity configuration for backup
    --import FILE    Import identity configuration from backup
    --which          Show which identity applies to current directory

DESCRIPTION:
    This script helps you set up multiple GitHub identities with:
    • Separate SSH keys per identity (use existing or generate new)
    • SSH config with host aliases for non-default identities
    • Conditional git configs that auto-switch based on directory
    • SSH commit signing (more secure than GPG)
    • Automatic key upload to GitHub via API (optional)

EXAMPLES:
    # Interactive setup
    ./git-setup.sh

    # Preview changes without applying
    ./git-setup.sh --dry-run

    # List configured identities
    ./git-setup.sh --list

    # Test all connections
    ./git-setup.sh --test

    # Add another identity later
    ./git-setup.sh --add

    # Rotate a key (security best practice)
    ./git-setup.sh --rotate

    # Run diagnostics
    ./git-setup.sh --diagnose

AFTER SETUP:
    # Clone using default identity
    git clone git@github.com:company/repo.git

    # Clone using alternate identity
    git clone git@github-personal:username/repo.git

    # Identity auto-switches based on directory!
    cd ~/code/personal/repo && git config user.email
    # → outputs your personal email

FILES:
    ~/.ssh/config              SSH host configurations
    ~/.ssh/.backups/           Automatic backups
    ~/.ssh/allowed_signers     For commit signature verification
    ~/.gitconfig               Global git config with conditional includes
    ~/.gitconfig-<context>     Per-identity git configs

ENVIRONMENT:
    DEBUG=1                    Enable debug output
    GIT_IDENTITIES_CONFIG_DIR          Override config directory for .env file

EOF
}
