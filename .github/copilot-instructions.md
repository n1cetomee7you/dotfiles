# Copilot instructions

## Repository purpose

This is a macOS dotfiles repository. `mise.toml` is the deployment manifest: it maps repository paths into the user's home directory, while `config/mise/config.toml` declares tools, macOS settings, and mise bootstrap tasks.

## Bootstrap and deployment

Prerequisites for the installer are macOS, Git, and `curl`.

- Preview installer usage: `./install.sh --help`
- Preview installer actions without changes: `./install.sh --dry-run`
- Run the interactive machine bootstrap: `./install.sh`
- Apply or reapply the dotfiles mapping without the first-time tool/bootstrap pass:
  `mise -C . bootstrap dotfiles apply --yes`
- Trust and apply a local checkout:
  `mise trust . && mise -C . bootstrap dotfiles apply --yes`

The installer clones the repository into `${DOTFILES_DIR:-$HOME/.dotfiles}` if needed, installs mise, bootstraps `config/mise/config.toml`, then applies the dotfiles mapping.

The active mappings are:

- `config/*` maps to `~/.config/*`
- `home/.??*` maps to hidden entries under `~/.??*`

Do not assume files under `config/` are self-contained home directories; the mise dotfiles bootstrap creates the links or copies they apply to.

## Validation and formatting

There is no application build or general test framework in this repository. A focused installer dry-run regression test is available.

- Check installer shell syntax: `bash -n install.sh`
- Lint installer and dry-run test shell code: `shellcheck install.sh tests/install-dry-run.sh`
- Test dry-run behavior without making system changes: `bash tests/install-dry-run.sh`
- Test configurable Zsh completion generators: `zsh tests/zsh-completions.zsh`
- Test Zsh plugin loading: `zsh tests/zsh-plugins.zsh`
- Check Zsh syntax: `zsh -n home/.zshenv config/zsh/.zprofile config/zsh/.zshrc config/zsh/*.zsh`
- Check test syntax: `bash -n tests/install-dry-run.sh && zsh -n tests/zsh-completions.zsh && zsh -n tests/zsh-plugins.zsh`
- Check all Lua formatting: `stylua --check config/nvim`
- Format all Lua: `stylua config/nvim`
- Check one Lua file: `stylua --check config/nvim/lua/plugins/lsp.lua`
- Check shell formatting with the repository's two-space style: `shfmt -i 2 -d install.sh tests/install-dry-run.sh tests/zsh-completions.zsh config/zsh/*.zsh config/zsh/.zprofile config/zsh/.zshrc home/.zshenv`
- Format shell files with two-space indentation: `shfmt -i 2 -w install.sh tests/install-dry-run.sh tests/zsh-completions.zsh config/zsh/*.zsh config/zsh/.zprofile config/zsh/.zshrc home/.zshenv`

For a changed shell file, prefer the focused `zsh -n`/`shfmt -d`/`shellcheck` command over running the whole file set. The repository has no separate unit-test command or single-test runner.

## Architecture

- `install.sh` is the only end-to-end machine setup entry point. It is intentionally strict (`set -Eeuo pipefail`) and handles missing Git/curl, mise installation, mise bootstrap, and dotfiles application.
- `mise.toml` is deployed dotfile mapping metadata, not a list of runtime tool versions.
- `config/mise/config.toml` is the authoritative tool and macOS machine configuration. It pins or installs Node, Bun, Deno, pnpm, Python, uv, Ruff, Go, Rust, Java, Lua, shell tools, CLI utilities, Neovim, and terminal applications.
- `config/nvim/` is a standalone lazy.nvim configuration:
  - `init.lua` loads the four `config/*.lua` modules and lazy.nvim setup.
  - `lua/config/lazy.lua` imports every module under `lua/plugins`.
  - `lua/plugins/*.lua` each return one or more lazy.nvim plugin specifications.
  - `lazy-lock.json` pins plugin revisions.
- `config/zsh/` supplies Zsh startup files and custom completion/plugin helpers.
- `home/.zshenv` establishes XDG config/data/cache directories, PATH, editors, ZDOTDIR, and Zplug paths for every Zsh process.
- `config/zsh/.zprofile` initializes Homebrew on Apple Silicon.
- `config/zsh/.zshrc` assembles plugins/completions, history options, FZF/Zoxide/Starship integration, mise activation, aliases, and keymaps.

## Code conventions

- Keep Lua at two-space indentation and a 120-column width, as configured in `stylua.toml`. The Zed settings independently use two-space Lua and Shell Script formatting.
- Neovim plugin files return tables consumed by lazy.nvim. Keep each plugin specification in `config/nvim/lua/plugins/`; do not register plugin specs in `init.lua` or `lua/config/lazy.lua`.
- Keep shared Neovim startup behavior in `lua/config/*.lua`; options, keymaps, autocmds, and lazy.nvim setup belong in their existing modules.
- Neovim keymaps use a local `map()` helper in `config.keymaps`, silently setting defaults and adding descriptions. LSP and plugin keymaps add descriptions and use buffer-scoped mappings where attachment is relevant.
- Lua augroups are created with `{ clear = true }`. Keep highlight, cursor restoration, close-window, auto-write, LSP, and Treesitter behavior in autocmd blocks in the existing modules.
- Formatting is configured per file type by conform.nvim and defaults to formatting on save. Lua uses Stylua, shell uses shfmt, Python uses Ruff, and web/JSON/YAML/Markdown formats use Oxfmt.
- Zsh startup is split deliberately: environment variables and PATH belong in `home/.zshenv`, Homebrew setup in `.zprofile`, interactive behavior and integrations in `.zshrc`, and reusable helpers in `functions.zsh`. Keep static completions under `config/zsh/tabtab`; put generated completions and the completion dump under `$XDG_CACHE_HOME/zsh`.
- Preserve strict shell behavior in `install.sh`; add no `sudo`, unrelated package managers, or machine-wide side effects outside the existing mise bootstrap flow.
- Do not commit generated Zsh caches/history/sessions or Zed prompt/session data. The repository already excludes these paths in `.gitignore`.
