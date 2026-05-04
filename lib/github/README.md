# GitHub API Library Functions

Functions for GitHub API integration, SSH key management, and connection testing.

## Functions

### [`get_github_username.sh`](get_github_username.sh)

Retrieve GitHub username from Personal Access Token.

**Usage:**

```sh
username=$(get_github_username "${GITHUB_TOKEN}")
echo "Authenticated as: ${username}"
```

### [`verify_github_tokens.sh`](verify_github_tokens.sh)

Verify all configured GitHub tokens and display associated usernames.

**Usage:**

```sh
verify_github_tokens
# Tests GH_TOKEN_WORK, GH_TOKEN_PERSONAL, etc.
```

### [`test_github_auth.sh`](test_github_auth.sh)

Test SSH authentication to GitHub using specified host alias.

**Usage:**

```sh
if test_github_auth "github-work"; then
    echo "SSH authentication successful"
fi
```

### [`upload_key_to_github.sh`](upload_key_to_github.sh)

Upload SSH public key to GitHub account via API.

**Usage:**

```sh
upload_key_to_github "work" "${GITHUB_TOKEN}" "~/.ssh/id_work"
```

**Requires:** GitHub PAT with `write:public_key` scope

### [`copy_key_to_clipboard.sh`](copy_key_to_clipboard.sh)

Copy SSH public key to clipboard for manual upload.

**Usage:**

```sh
copy_key_to_clipboard
# Prompts for identity selection, copies key
```

### [`test_all_connections.sh`](test_all_connections.sh)

Test SSH connections to all configured GitHub identities.

**Usage:**

```sh
test_all_connections
# Tests: github.com, github-work, github-personal, etc.
```

## Usage Examples

### Verify Tokens

```sh
#!/bin/sh
. installers/git/lib/github/_loader.sh

verify_github_tokens
# Output:
#   work: ✓ @johndoe
#   personal: ✓ @johndoe-personal
#   old: ✗ Invalid or expired token
```

### Upload Key Automatically

```sh
#!/bin/sh
. installers/git/lib/github/_loader.sh

token="ghp_xxxxxxxxxxxxxxxxxxxx"
context="work"
key_path="~/.ssh/id_work"

if upload_key_to_github "${context}" "${token}" "${key_path}"; then
    echo "Key uploaded successfully"
else
    echo "Upload failed - add manually"
fi
```

### Test Connections

```sh
#!/bin/sh
. installers/git/lib/github/_loader.sh

# Test all configured identities
test_all_connections

# Or test specific identity
if test_github_auth "github-work" 10; then
    echo "Work identity connected"
fi
```

### Copy Key for Manual Upload

```sh
#!/bin/sh
. installers/git/lib/github/_loader.sh

copy_key_to_clipboard
# Key copied to clipboard
# Add at: https://github.com/settings/ssh/new
```

## GitHub API Integration

### Token Requirements

For automatic key upload, create a GitHub Personal Access Token:

1. Go to <https://github.com/settings/tokens?type=beta>
2. Create Fine-Grained Personal Access Token
3. Set permission: **Account permissions > SSH signing keys > Read and write**
4. Copy token (starts with `ghp_`)

### Token Storage

Tokens are stored in `~/.config/git-ssh-identities/.env`:

```ini
GH_TOKEN_WORK="ghp_xxxxxxxxxxxxxxxxxxxx"
GH_TOKEN_PERSONAL="ghp_yyyyyyyyyyyyyyyyyyyy"
```

### API Rate Limits

- Authenticated: 5,000 requests/hour
- Unauthenticated: 60 requests/hour
- Key upload counts as 1 request

## SSH Connection Testing

Tests SSH authentication by connecting to `git@{host}`:

```sh
ssh -T git@github.com
# Response: Hi username! You've successfully authenticated...
```

Host aliases are tested:

- `github.com` (default identity)
- `github-work`
- `github-personal`
- etc.

## Clipboard Support

Auto-detects available clipboard tool:

- **Wayland:** `wl-copy`
- **X11:** `xclip` or `xsel`
- **macOS:** `pbcopy`

If no clipboard tool available, displays key for manual copying.

## Dependencies

Requires:

- `curl` for API requests
- SSH client for authentication testing
- Clipboard tool (optional) for key copying
- Core library for output functions

## Error Handling

All functions provide clear error messages:

- Invalid/expired tokens
- Network connectivity issues
- Missing SSH keys
- GitHub API errors (with HTTP status codes)
