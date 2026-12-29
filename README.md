# macOS Dotfiles

Development tools, macOS preferences, and dotfiles managed with mise. Includes configurations for Neovim, Zsh, Starship, Ghostty, Kitty, and Zed.

## Getting Started

### Prerequisites

- macOS, Git, and `curl`. Installation and first launch require a network connection.
- Xcode Command Line Tools are recommended: Treesitter needs a C compiler to build parsers, as well as `curl`, `tar`, and the `tree-sitter` CLI.
- The terminal configurations use Input Mono, JetBrainsMono Nerd Font, and PingFang SC. Missing fonts may affect rendering. This repository does not install fonts.
- Review existing configuration in `~/.config` and your home directory before installation: deployment maps repository contents to these locations. Bootstrap also installs tools and applications and applies the macOS settings listed below.

### Installation

Clone and inspect the script, then preview its actions before installing:

```bash
git clone https://github.com/n1cetomee7you/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
./install.sh --help
./install.sh --dry-run
./install.sh
```

Set `DOTFILES_DIR` to use a different installation directory. When the script is run directly, it clones the repository if that directory does not exist. If the directory is already a Git repository, it uses the existing checkout without pulling updates.

```bash
DOTFILES_DIR="$HOME/my-dotfiles" ./install.sh --dry-run
```

The installer checks for Git and `curl`, initializes submodules, installs mise if needed, runs bootstrap with the repository's mise configuration, then trusts the repository and applies the dotfiles mapping. Review your local mise settings before running it: some mise operations may automatically remove older tool versions.

### Deployment and Updates

The root [mise.toml](mise.toml) defines these deployment mappings:

| Repository path | Destination |
| --- | --- |
| `config/*` | `~/.config/*` |
| `home/.??*` | Corresponding hidden entries in the home directory |
| `skills` (Git submodule) | `~/.agents/skills` |

The [skills](https://github.com/n1cetomee7you/skills) submodule is linked as the entire `~/.agents/skills` directory. Back up or move any existing directory at that path before applying the mapping; it will not be merged with the submodule. Other entries under `~/.agents` are not part of this mapping.

After cloning or updating the repository, initialize submodules before reapplying the dotfiles mappings:

```bash
git submodule update --init --recursive
mise trust .
mise -C . bootstrap dotfiles apply --yes
```

This does not rerun the initial machine bootstrap. Tools, applications, and macOS settings are managed in [config/mise/config.toml](config/mise/config.toml). After updating that file, run `mise install` as needed to install configured tools, or rerun the installer to perform bootstrap. Tools set to `latest` change over time; some versions are pinned in the configuration.

## mise: Development Tools and macOS Settings

| Category | Configured tools |
| --- | --- |
| JavaScript / TypeScript | Node.js 24, Bun, Deno, pnpm, Oxfmt |
| Python | Python 3.14, uv, Ruff |
| Go / Rust | Go 1.26.2, Rust 1.94.1 |
| Java | Java 21, Maven, Gradle |
| Lua / Shell | Lua, Stylua, ShellCheck, shfmt |
| Editing and parsing | Neovim 0.13.0, tree-sitter CLI |
| Command line | bat, cmake, delta, dust, eza, fd, fzf, gh, ripgrep, starship, tlrc, yazi, zoxide |
| Homebrew packages and apps | btop, glab, Claude Code, Ghostty, Kitty, Homebrew App |

Node is configured to recognize idiomatic version files. mise also defines `install-homebrew` and `setup-pnpm` tasks; run `mise run install-homebrew` or `mise run setup-pnpm` when needed.

Bootstrap configures the Dock to hide automatically and not show recent applications; Finder to sort folders first, show the path and status bars, use column view, and search the current folder by default; faster keyboard repeat with press-and-hold disabled; and tap-to-click on the trackpad.

## Neovim

The configuration lives in [config/nvim](config/nvim). Plugins are managed by lazy.nvim, with revisions recorded in [lazy-lock.json](config/nvim/lazy-lock.json). First launch requires network access to download plugins. After opening a file, Mason installs configured language servers in interactive Neovim; Treesitter attempts to install missing parsers asynchronously. If installation fails, check notifications and `:messages`.

### Editing Features

- Catppuccin selects Latte or Mocha based on the background; includes a file tree, statusline, bufferline, indent guides, notifications, and keybinding hints.
- Relative line numbers, system clipboard, mouse support, persistent undo, search highlighting, yank highlighting, and cursor restoration when reopening files.
- File and text search, Git change signs and actions, diagnostics lists, commenting, and automatic pairs.
- LSP, buffer, path, and snippet completion; LuaSnip snippets; command-line and search completion.
- Conform formats on save. Losing focus automatically saves the current modified normal file and reports failures. Formatting and autosave may modify files.

### Languages, Parsers, and Formatting

Mason is configured with the following language servers. Availability depends on successful installation, the project, and each server's requirements:

| Language / file | Language server | Formatting |
| --- | --- | --- |
| Lua | `lua_ls` | Stylua |
| Python | Pyright, Ruff | Ruff formatting and import organization |
| JavaScript, TypeScript, JSX, TSX | `ts_ls` | Oxfmt |
| Go | `gopls` | gofmt |
| Rust | `rust_analyzer` | rustfmt |
| Java | `jdtls` | LSP formatting fallback |
| Shell | `bashls` | shfmt |
| JSON, YAML, HTML, CSS | `jsonls`, `yamlls`, `html`, `cssls` | Oxfmt |
| Markdown, SCSS | No language server configured specifically | Oxfmt |

When a formatter is unavailable, Conform is configured to fall back to an available LSP formatter. There is no automatic formatting fallback if no LSP formatter is available. Oxfmt prefers a project-local installation and otherwise uses the version on PATH.

Node, Bun, and Deno projects all use `ts_ls`. Deno LSP is not enabled, so Deno-specific types and diagnostics are unavailable. Java completion, diagnostics, and related features depend on `jdtls` and project configuration.

Treesitter is configured to install parsers for Bash, CSS, Go, go.mod, go.work, HTML, Java, JavaScript, JSON, Lua, Markdown, Python, Rust, TOML, TSX, TypeScript, Vim, Vimdoc, and YAML. Highlighting depends on successful installation of parsers and query files.

### Keybindings

`<leader>` is Space. Unless otherwise noted, the following mappings are in normal mode. Press Space and wait briefly to see which-key hints.

**Files, Windows, and Buffers**

| Key | Action |
| --- | --- |
| `<leader>w` / `<leader>q` / `<leader>Q` | Save / quit window / quit Neovim |
| `<leader>e` / `<leader>o` / `<leader>ef` | Toggle file tree / focus file tree / locate current file in tree |
| `<C-h/j/k/l>` | Move to the left / lower / upper / right window |
| `<C-Up/Down/Left/Right>` | Resize window |
| `H` / `L` / `<leader>bd` | Previous buffer / next buffer / delete buffer |
| `<Esc>` | Clear search highlighting |
| `n` / `N` | Next / previous search result and center |
| `<C-d>` / `<C-u>` | Scroll down / up and center |
| Visual mode `<` / `>`, `J` / `K` | Indent / move selection |
| Visual mode `<leader>p` | Paste without replacing the unnamed register |

**Search (Telescope)**

| Key | Action |
| --- | --- |
| `<leader>ff` / `<leader>fg` | Find files / live grep |
| `<leader>fb` / `<leader>fr` | Find buffers / recent files |
| `<leader>fh` / `<leader>fk` | Help tags / keybindings |
| `<leader>fs` / `<leader>fS` | Document symbols / workspace symbols |
| `<leader>fd` | Workspace diagnostics |
| `<leader>/` / `<leader>:` | Search current buffer / commands |

In Telescope insert mode, use `<C-j>` / `<C-k>` to navigate results and `<C-q>` to send selected entries to the quickfix list. Live grep requires `rg`.

**Code, Diagnostics, and Formatting**

LSP mappings become available after a language server attaches to the buffer:

| Key | Action |
| --- | --- |
| `gd` / `gD` / `gr` | Definition / declaration / references |
| `gi` / `gy` | Implementation / type definition |
| `K` / `gs` | Hover documentation / signature help |
| `<leader>ca` / `<leader>rn` | Code action / rename |
| `<leader>ds` / `[d` / `]d` | Line diagnostics / previous diagnostic / next diagnostic |
| `<leader>wa` / `<leader>wr` / `<leader>wl` | Add / remove / list workspace folders |
| `<leader>cf` / `<leader>cF` | Format current buffer / toggle format on save for current buffer |
| `<leader>xx` / `<leader>xs` | Toggle Trouble diagnostics / symbols |
| `<leader>xq` / `<leader>xl` | Toggle quickfix / location list |

In insert mode, `<C-Space>` triggers completion, `<C-e>` aborts it, and `<CR>` confirms the selected item. `<Tab>` / `<S-Tab>` select completion items or jump through snippets; `<C-b>` / `<C-f>` scroll completion documentation.

**Git**

Git mappings become available after gitsigns attaches to the buffer:

| Key | Action |
| --- | --- |
| `]h` / `[h` | Next / previous hunk |
| `<leader>gs` / `<leader>gr` | Stage / reset hunk |
| `<leader>gS` / `<leader>gP` | Stage buffer / preview hunk inline |
| `<leader>gb` / `<leader>gd` | Blame current line / diff current buffer |

## Zsh and Starship

- [home/.zshenv](home/.zshenv) sets XDG paths, `ZDOTDIR`, the editor, and PATH. [.zprofile](config/zsh/.zprofile) initializes Homebrew when `/opt/homebrew/bin/brew` exists.
- [.zshrc](config/zsh/.zshrc) enables shared history, deduplication, automatic directory changes, and case-insensitive and fuzzy completion. `Ctrl-X Ctrl-E` edits the current command line in the editor.
- The custom `_zplug` helper clones and loads completion, autosuggestion, history substring search, and syntax highlighting plugins as needed. Run `_zplug update` to update installed plugins.
- Docker, mise, pnpm, and glab prefer the static completions in this repository. Generated completions and caches live under `$XDG_CACHE_HOME/zsh`. Use `_zcomp update` to refresh generated completions or `_zcomp update <command>` for one command.
- When installed, mise, fzf, zoxide, and Starship are initialized. fzf uses fd to search hidden files while excluding `.git`; zoxide is integrated as `cd`.
- `vi` and `vim` are aliases for `nvim`. Starship uses the Catppuccin Frappé palette and displays the directory, Git status, language versions, Docker context, and time, among other information.

Common aliases in [aliases.zsh](config/zsh/aliases.zsh):

| Alias | Command |
| --- | --- |
| `ls` / `ll` / `la` / `lt` | `eza` / long listing with Git status / all entries / tree view |
| `cat` | `bat --paging=never` |
| `..` / `...` / `....` | Move up one / two / three directories |
| `g` / `gs` / `ga` | Git / status / add |
| `gd` / `gds` | Git diff / staged diff |
| `gc` / `gco` / `gb` | Git commit / checkout / branch |
| `gl` / `gp` / `gpl` | Git graph log / push / fast-forward-only pull |

The `eza` and `bat` aliases are always enabled and require those tools on PATH.

## Terminals and Zed

- [Ghostty](config/ghostty/config): Catppuccin light/dark themes, transparent blurred background, Zsh integration, copy on selection, and command-completion notifications. `Cmd+\` splits right; `Cmd+Shift+\` splits down.
- [Kitty](config/kitty/kitty.conf): Input Mono, Nerd Font icons and Chinese font mappings, transparent blurred background, and split layout. Catppuccin Mocha / Latte automatic theme files are included, with the same split shortcuts.
- [Zed](config/zed/settings.json): Vim mode; Lua and Shell format on save with Stylua and shfmt respectively, using two-space indentation. Zed itself is not included in the mise application list.

## Troubleshooting and Validation

In Neovim:

| Command | Purpose |
| --- | --- |
| `:Lazy` | Inspect plugin status |
| `:Mason` | Inspect and install language servers |
| `:checkhealth nvim-treesitter` | Check Treesitter dependencies and parsers |
| `:checkhealth vim.lsp` | Check LSP configuration and connections |
| `:ConformInfo` | Inspect formatters for the current buffer |
| `:messages` | View startup and installation messages |

Run these focused checks from the repository root:

```bash
bash -n install.sh
shellcheck install.sh
zsh -n home/.zshenv config/zsh/.zprofile config/zsh/.zshrc config/zsh/*.zsh
stylua --check config/nvim
```

These checks require the corresponding tools to be installed.
