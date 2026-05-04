# Moving git-setup to its own repo (git-ssh-identities)

To run this installer from a standalone repo at e.g. `/home/andrew/code/work/setup/git-ssh-identities`, apply the changes below. The compiled lib and standalone script are generated from source under `lib/`; after editing source files, run `lib/_build/compile-all.sh` (or use the migration script).

## 1. Copy the tree

```bash
mkdir -p /home/andrew/code/work/setup
cp -a /home/andrew/code/shell/andzsh/installers/git /home/andrew/code/work/setup/git-ssh-identities
cd /home/andrew/code/work/setup/git-ssh-identities
```

Or use the provided script: `./migrate-to-standalone.sh` (run from `installers/git`).

## 2. Substitutions (apply in the new repo)

Do these **after** copying so the andzsh repo is unchanged.

| Find | Replace (standalone repo) |
|------|---------------------------|
| `# GIT_IDENTITIES:` | `# GIT_IDENTITIES:` |
| `GIT_IDENTITIES_CONFIG_DIR` | `GIT_IDENTITIES_CONFIG_DIR` |
| `.git-ssh-identities.json` | `.git-ssh-identities.json` |
| `git-identities-managed` | `git-identities-managed` |
| `Managed by git-ssh-identities` | `Managed by git-ssh-identities` |
| `git-ssh-identities` | `git-ssh-identities` |
| `_title="git-identities-` | `_title="git-identities-` |
| `_gs_extract_non_managed_config` | `_gs_extract_non_managed_config` |
| `_in_managed_block` | `_in_managed_block` |

Debug log paths: replace hardcoded andzsh paths with repo-relative or env-based paths:

| Find | Replace (standalone repo) |
|------|---------------------------|
| `${GIT_IDENTITIES_ROOT:-.}/debug.log` | `${GIT_IDENTITIES_ROOT:-.}/debug.log` (and set `GIT_IDENTITIES_ROOT` at script start to script dir) |
| `${GIT_IDENTITIES_ROOT:-.}/debug-run.log` | `${GIT_IDENTITIES_ROOT:-.}/debug-run.log` |
| `/tmp/git-ssh-identities-debug.log` | `/tmp/git-ssh-identities-debug.log` (optional) |

## 3. git-setup.sh defaults (in the new repo)

In `git-setup.sh`, set defaults for the standalone project:

- **State file:**  
  `GIT_SETUP_STATE_FILE="${GIT_SETUP_SSH_DIR}/.git-ssh-identities.json"`

- **ENV file:**  
  Use `GIT_IDENTITIES_CONFIG_DIR` (e.g. `~/.config/git-ssh-identities`) and set  
  `GIT_SETUP_ENV_FILE` to `${GIT_IDENTITIES_CONFIG_DIR}/.env` when that var is set; otherwise keep XDG/default logic but use dir `git-ssh-identities` instead of `andzsh`.

- **LOG_DIR:**  
  `LOG_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/git-ssh-identities/logs"`  
  or `LOG_DIR="${HOME}/logs/git-ssh-identities"`.

- **Debug logs:**  
  At top of script (after `SCRIPT_DIR`):  
  `GIT_IDENTITIES_ROOT="${GIT_IDENTITIES_ROOT:-${SCRIPT_DIR}}"`  
  and use `GIT_IDENTITIES_ROOT` for any debug log paths in lib (or only log when `GIT_IDENTITIES_DEBUG=1`).

## 4. Files to edit (source only; then recompile)

- **Entrypoint:** `git-setup.sh` (LOG_DIR, GIT_SETUP_STATE_FILE, GIT_SETUP_ENV_FILE, GIT_IDENTITIES_ROOT).
- **Core:** `lib/core/get_all_contexts.sh`, `lib/core/load_identity_state.sh`, `lib/core/save_identity_state.sh` (debug paths, marker `# GIT_IDENTITIES:` → `# GIT_IDENTITIES:`).
- **SSH:** `lib/ssh/init_ssh_config.sh`, `lib/ssh/extract_non_andzsh_config.sh`, `lib/ssh/add_ssh_host_entry.sh`, `lib/ssh/remove_ssh_host_entry.sh` (markers, “Managed by”, function name).
- **Git:** `lib/git/create_identity_gitconfig.sh` (if it references andzsh).
- **GitHub:** `lib/github/upload_key_to_github.sh` (_title), `lib/github/copy_key_to_clipboard.sh` (if any).
- **Modes:** `lib/modes/show_help.sh` (GIT_IDENTITIES_CONFIG_DIR → GIT_IDENTITIES_CONFIG_DIR), `lib/modes/list_identities.sh`, `lib/modes/*.sh` that reference markers or “andzsh”.
- **Wizard:** `lib/wizard/run_wizard.sh` (if it references andzsh paths or markers).

After editing, from the new repo run:

```bash
cd /home/andrew/code/work/setup/git-ssh-identities/lib/_build && ./compile-all.sh
```

That regenerates `lib/git-lib.compiled.sh`, `lib/git-lib.compiled.min.sh`, and `git-setup.standalone.sh`.

## 5. New repo layout

- **Trunk & VSCode:** `.trunk/` and `.vscode/` are included in this tree; they are copied by `migrate-to-standalone.sh`. Trunk is configured for shellcheck (POSIX), shfmt, markdownlint, cspell, yamllint, prettier, gitleaks, trufflehog. VSCode uses Trunk as the default formatter and recommends the Trunk extension.
- Add a top-level `README.md` and optionally `.env.example` under `~/.config/git-ssh-identities`.
- `.gitignore`: ignore `debug.log`, `debug-run.log`, and any local debug/cache dirs.
- Existing identities in `~/.ssh/.git-ssh-identities.json` are **not** migrated automatically; users can copy/rename the file to `.git-ssh-identities.json` or run with `GIT_SETUP_STATE_FILE=~/.ssh/.git-ssh-identities.json` for compatibility.

## 6. Backward compatibility (optional)

If you want one codebase to support both andzsh and the standalone repo:

- Use a single marker and state filename controlled by env, e.g.  
  `GIT_SETUP_SSH_MARKER_PREFIX="${GIT_SETUP_SSH_MARKER_PREFIX:-# GIT_IDENTITIES:}"`  
  and `GIT_SETUP_STATE_FILE` defaulting to `.git-ssh-identities.json` in andzsh and `.git-ssh-identities.json` in the standalone repo (set in `git-setup.sh` only). Then lib code uses the variable instead of literal `# GIT_IDENTITIES:`.
- Debug logs: only write when `GIT_IDENTITIES_DEBUG=1` or `GIT_SETUP_DEBUG_DIR` is set, and use that dir for all debug files.
