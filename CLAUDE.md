# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository purpose

Personal dotfiles for macOS. Files are laid out so the repo root mirrors `$HOME`: `.zshrc`, `.tmux.conf`, `.wezterm.lua`, `.gitconfig` and the app folders under `.config/` are symlinked into the user's home directory.

`~/.config` must be a **real directory**, created before the first `stow`, so stow links each app folder (`~/.config/nvim`, `~/.config/herdr`, …) instead of folding the whole of `~/.config` into one link to the repo. With a folded link, every app that writes to `~/.config` (gh tokens, Copilot auth, Karabiner backups) writes into the repo.

`.stow-local-ignore` is present, indicating GNU Stow is the expected symlink tool (run from the repo root, targeting `$HOME`). The file excludes `README.md`, `.git`, and common noise from stowing.

## Architecture

### Git multi-account routing

`.gitconfig` uses `includeIf "gitdir:..."` to swap identity/signing key based on the workspace directory:

- `~/Workplace/Karhdo/` → `~/.gitconfig-karhdo` (personal)
- `~/Workplace/Spartan/` → `~/.gitconfig-spartan` (work, this repo tracks the spartan variant)

Commits are GPG-signed via SSH key (`gpg.format = ssh`, `commit.gpgsign = true`), with `~/.ssh/allowed_signers` as the trust list. The personal `.gitconfig-karhdo` is intentionally NOT tracked in this repo — only the Spartan one is.

`~/.ssh/config` (outside the repo) routes `github` vs `github-spartan` hosts to different keys; remotes always use those SSH aliases, never HTTPS.

Per-workspace `.envrc` files (loaded by `direnv`) give the `gh` CLI a distinct `GH_TOKEN` per account. They are tracked here under `Workplace/Karhdo/.envrc` and `Workplace/Spartan/.envrc` and hold no secrets: each reads its token from the macOS Keychain with `gh auth token --user <account>`, so both accounts must be logged in with `gh auth login`. Stow links both. Run `direnv allow` in each workspace after changing either file.

### Neovim config (`.config/nvim/`)

Entry point: `init.lua` sets the leaders, then loads `karhdo.core` (options, keymaps, autocommands, LSP attach/diagnostics in `core/lsp.lua`) and `karhdo.lazy`.

- Plugin manager: **lazy.nvim** (bootstrapped in `lua/karhdo/lazy.lua`). Specs are auto-imported from `lua/karhdo/plugins/` and `lua/karhdo/plugins/lsp/`.
- LSP tooling is installed via **mason** + **mason-lspconfig** + **mason-tool-installer** (`plugins/lsp/mason.lua` holds the `ensure_installed` lists); per-server config is in `plugins/lsp/lspconfig.lua`. pyright uses the nearest `.venv` above the project root (one per service in monorepos), with ruff alongside it for lint, import sorting and formatting (pyright's "not accessed" hints are off, since ruff reports the same); tailwindcss only starts under a Tailwind/PostCSS config or a package.json that depends on Tailwind; postgres_lsp falls back to the git root when there is no `postgres-language-server.jsonc`. jsonls needs `validate.enable` sent explicitly or it reports nothing; `.avsc` files are mapped to `json` (`core/options.lua`) and validated against SchemaStore's Avro schema. Formatters run via **conform.nvim** (`plugins/formatting.lua`); linters via **nvim-lint** (`plugins/linting.lua`, auto-triggers on `BufEnter`/`BufWritePost`/`InsertLeave`).
- Leader keys: `,` (global), `<space>` (local). Format: `<leader><leader>f`.
- **nvim-treesitter tracks the `main` branch** (`master` is frozen and does not support nvim 0.12). `main` has no module system, so `plugins/treesitter.lua` wires up highlighting, indentation and incremental selection by hand in a `FileType` autocmd. It also builds parsers locally, so **`tree-sitter-cli` (≥ 0.26.1, via brew — not npm) is a prerequisite**; parsers land in `~/.local/share/nvim/site/parser`, not in the plugin directory. Indentation is only enabled for languages that ship an `indents.scm` — kotlin doesn't, and keeps the runtime's `GetKotlinIndent()`.

#### Neovim conventions

Follow these for every change under `.config/nvim/`; existing files are the reference.

**Plugin specs**
- One plugin per file, named after the plugin (`nvim-tree.lua`) or its role (`formatting.lua` for conform). LSP-related plugins go in `plugins/lsp/`.
- Start the file with a one-line `--` comment saying what the plugin is for, then `return { ... }`. Helpers and constants the spec needs go above the `return` as locals; never `local M = {}` / `function M.config()`.
- Spec fields in this order: repo, `enabled`/`cond`, `branch`/`version`/`build`, `lazy`/`priority`, `event`/`cmd`/`ft`/`keys`, `dependencies`, `main`, `init`, `opts`, `config`.
- Configure with `opts` whenever the plugin only needs `setup(opts)`; lazy.nvim calls it for you. Use `opts = function() ... end` when building the table needs a `require`. Add `config = function(_, opts)` only for work beyond `setup` (extra wiring, autocmds, a non-`setup` entry point), and pass `opts` through.
- Every plugin declares when it loads: `event`, `cmd`, `ft` or `keys`. Plugins that only exist as a dependency get `lazy = true`. `lazy = false` needs a comment saying why (colorscheme, nvim-treesitter `main`). Prefer `VeryLazy` for UI that is not needed for the first frame.
- Don't restate defaults (`enabled = true`, `lazy = false` on a plugin that has a trigger, empty `setup({})` in `config`).
- Shared glyphs, colors and borders come from `core/styles.lua`, never copied into a spec. Icons must be Nerd Font **v3** codepoints (the v2-only range U+F500–U+FD46 renders blank).
- After adding, removing or updating plugins, commit `lazy-lock.json` together with the spec change.

**Keymaps**
- Global keymaps that belong to a plugin go in its spec's `keys` (this is also what lazy-loads it): `{ lhs, rhs, mode = ..., desc = '...' }`. Editor keymaps with no plugin go in `core/keymaps.lua`.
- Buffer-local keymaps (LSP, gitsigns) are set in the attach callback through a local `map(mode, lhs, rhs, desc)` helper that adds `buffer = ...`.
- Every keymap has a `desc`: sentence case, starts with a verb, no trailing period, no plugin name unless it disambiguates (`'Find files in cwd'`, `'Next hunk'`).
- Right-hand sides: a Lua function, or `<Cmd>...<CR>` for an Ex command. Use `:` only when a range is needed (visual-mode `:m '>+1`), and say so in a comment.
- Key notation: `<leader>`, `<localleader>`, `<C-x>`, `<A-x>`, `<S-x>`, `<CR>`, `<Cmd>`, `<BS>`, `<Space>`. Visual-mode maps use `x`, not `v` (`v` also hits select mode, i.e. snippet placeholders).
- Before taking a key, check it is free (`:verbose map <key>`) and that it is not a prefix of an existing map. Give every new `<leader>` prefix a `group` label in `plugins/which-key.lua`.
- Current prefixes: `<leader>b` buffers, `<leader>c` code / conflicts, `<leader>g` git review (codediff), `<leader>h` git hunks (gitsigns), `<leader>s` splits, `<leader>y` yank file paths, `;` fzf-lua pickers. Git hunk keys are deliberately the same in gitsigns and codediff.

**Autocommands**
- Always in an augroup named `Karhdo<Name>` with `clear = true`; use `callback` functions, not `command` strings.

**Lua style**
- `stylua.toml` is the source of truth: tabs (width 2), single quotes, call parentheses always, 120 columns. Run `~/.local/share/nvim/mason/bin/stylua .config/nvim` before committing.
- Comments explain *why* (a workaround, a non-obvious constraint), not what the next line does. Use `vim.uv`, `vim.keymap.set`, `vim.api.nvim_create_autocmd`, `vim.lsp.config`/`vim.lsp.enable`; no deprecated APIs (`:checkhealth vim.deprecated` must stay clean).
- `.luarc.json` declares the `vim` global for editors outside Neovim; inside Neovim, lazydev provides the types.

**Verifying a change**
- Start nvim on a real file and check `:messages`, `:checkhealth lazy vim.deprecated`, and `:Lazy` (load times, nothing unexpectedly loaded at startup). Press any keymap you added.

### Shell (`.zshrc`)

- Prompt: **starship** (`.config/starship.toml`).
- Plugins sourced from `~/.zsh_custom/` (zsh-autosuggestions, zsh-syntax-highlighting) — these are not vendored in this repo.
- FZF integrates with **fd** for file/dir discovery and **bat** for preview; theme options are read from `~/.config/fzf/tokyonight`.
- `v` is an alias for `nvim` (Homebrew's `neovim`).
- Secrets and machine-local exports go in `~/.zshrc.local` (untracked, mode 600), which `.zshrc` sources last.
- Tool initializers chained via `eval`: `fnm` (Node), `zoxide`, `direnv`. Node version switches on `cd` via `--use-on-cd`.
- Docker has no Docker Desktop: the engine runs in **Colima**'s VM (`colima start`/`stop`) and the Homebrew `docker` CLI talks to it. `DOCKER_HOST` points at `~/.colima/default/docker.sock` because Testcontainers ignores Docker contexts; `TESTCONTAINERS_DOCKER_SOCKET_OVERRIDE=/var/run/docker.sock` is the socket's path *inside* the VM. Colima only shares `$HOME` with the VM, so bind mounts from `/tmp` come up empty.

### Tmux (`.tmux.conf`)

Prefix is remapped to **`C-t`** (not default `C-b`). Plugin manager is **tpm** at `~/.tmux/plugins/tpm/`; reload config with `prefix + R`.

| Key | Action |
|---|---|
| `prefix + N` | Renumber windows (`renumber-windows on` already does this on close) |

The status bar theme **tmux-tokyo-night is pinned to `v1.11.0`** (`#v1.11.0` in `.tmux.conf`; v5+ is a rewrite with a different look and extra key bindings). tpm only honours that pin on a fresh install — its updater just runs `git pull` — so the local checkout also has its `origin` remote removed, which makes `prefix + U` fail for that plugin instead of upgrading it. Don't re-add the remote or run tpm updates on it.

`source-file` only adds or overrides bindings; after removing or renaming a `bind-key`, also `tmux unbind-key -T prefix <key>` in the running server.

### herdr (`.config/herdr/`)

Claude Code runs in **herdr** (an agent multiplexer, herdr.dev), not in tmux. It is installed from the GitHub release binary into `~/.local/bin/herdr` and updated with `herdr update`; `brew install herdr` builds LLVM from source for `zig@0.16` and takes over an hour. `~/.config` is this repo's `.config`, and herdr writes logs and session state next to its config, so `.gitignore` tracks only `config.toml` and the two scripts.

- Prefix is **`ctrl+t`**, the same as tmux, so herdr runs in its own WezTerm tab, never inside tmux. In navigate mode (`prefix+w`), `j`/`k` move between workspaces and `ctrl+j`/`ctrl+k` between panes. Splits (`prefix+%`, `prefix+"`) and copy mode (`prefix+[`) use tmux's keys; `copy_mode` is missing from `herdr --default-config` and the docs but works. Key names: `percent`, `double_quote`; herdr has no PageUp/Home/End.
- `prefix+o` runs `jump-attention.sh`, which focuses a Claude that is `blocked` (else `done`), read from `herdr agent list`. herdr's own `open_notification_target` never jumped reliably, so it sits on `prefix+shift+o`.
- Notifications go through WezTerm (`[ui.toast] delivery = "terminal"`); `terminal-notifier` cannot get notification permission on this macOS. `claude-notify.sh` is a Claude Code `Notification`/`Stop` hook (registered in `~/.claude/settings.json`, outside the repo) that sends a short notice (icon + repo name) when a Claude in an unfocused herdr pane needs you or finishes. It exits outside herdr.
- `herdr integration install claude` adds a `SessionStart` hook so herdr can resume Claude sessions after a server restart. After editing the config, `herdr config check` then `herdr server reload-config`.

## Common tasks

Reload shell config: `rz` (alias for `source ~/.zshrc`).
Edit this repo's `.zshrc`: `cz`. Edit nvim entry: `cv`.
Reload tmux: inside tmux, `C-t R`.
Nvim plugin lock: `.config/nvim/lazy-lock.json` — commit changes to this file when plugin versions are intentionally bumped via `:Lazy sync`/`:Lazy update`.

## Gotchas

- When editing `.gitconfig`, remember the personal overrides live in an **untracked** `~/.gitconfig-karhdo`; don't assume a fresh clone will have the same identity behavior until that file is created and `direnv allow` has been run in each workspace.
- `.stow-local-ignore` must stay in sync with any new top-level files/directories you don't want symlinked into `$HOME`.
- The repo mixes two layouts: some configs sit at the repo root (`.zshrc`, `.tmux.conf`, `.wezterm.lua`, `.gitconfig*`) while others live under `.config/` (XDG-style). Put new configs under `.config/` when the app reads from there. Don't relocate files without checking how they'd resolve after `stow`.
- Keep secrets out of tracked files, `.zshrc` included: the repo is public on GitHub.
