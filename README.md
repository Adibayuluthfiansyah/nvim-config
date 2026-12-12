# Neovim Config

> *My Neovim config. It works for me. Your mileage is your problem.*

My personal [LazyVim](https://github.com/LazyVim/LazyVim) setup. Darker than necessary, smoother than it needs to be.

Ultra Black Monokai, smooth motion, and everything I need for daily coding.

![Neovim Config Ultra Black Monokai showcase — Chiseled Steel 3D NEOVIM dashboard, Explorer, code editing, Picker, and Markdown docs](assets/demo/showcase.gif)

## Highlights

- **Ultra Black Monokai**: Near-black surfaces across the editor, Explorer, statusline, bufferline, and floating windows, paired with authentic Monokai syntax colors inside source files.
- **Chiseled Steel 3D Dashboard**: A custom heavy-metal-inspired `NEOVIM` wordmark with dimensional monochromatic green shading and a short startup emergence animation. Falls back to the original six-row LazyVim artwork on narrow terminals or whenever you prefer it.
- **Smooth, restrained motion**: Green cursor trails, smooth scrolling, animated rounded scope guides, gentle split transitions, and quick micro-animations for yank, undo, redo, and search.
- **Modern editing & navigation**: Interactive breadcrumbs, compact inline diagnostics with cursor-line wrapping, live diff previews for code actions, syntax-tree movement and node swapping, floating fold previews, visual-only whitespace, and inline color swatches.
- **Workspaces & profiles**: Switch between **Studio**, **Focus**, **Debug**, **Git**, and **Docs** layouts without losing unsaved buffers. Run **Full Rice** by default, switch to **Lightweight** on remote or smaller terminals, or cycle motion between **Full**, **Subtle**, and **Reduced**.

<details>
<summary>More demos: motion &amp; editing feedback, diagnostics &amp; workspaces</summary>

![Cursor trails, editing feedback, visual whitespace, and floating fold preview](assets/demo/motion.gif)

![Compact diagnostics, Studio workspace, visual undo diff, and Lightweight profile](assets/demo/workflow.gif)

</details>

## Requirements

Tested on **Linux** with **Neovim `0.12.6`**. Other operating systems and older Neovim versions have not been tested. Kitty, tmux, and Omarchy are optional.

- **Required**:
  - [Neovim](https://neovim.io/) (tested on `0.12.6`)
  - `git`, `ripgrep` (`rg`), `fd`
  - A C compiler (`gcc` or `clang`) and `tree-sitter-cli` (for Treesitter parsers)
  - A true-color terminal
- **Recommended**:
  - A [Nerd Font](https://www.nerdfonts.com/) (such as JetBrainsMono Nerd Font) for icons
  - A clipboard utility (`wl-copy` on Wayland or `xclip`/`xsel` on X11)
- **Optional** (install only what you actually use):
  - Language runtimes (`node`/`npm`, `python3`, `go`, `cargo`/`rustup`, `php`) for their matching Mason LSPs, formatters, and linters
  - [Kitty](https://sw.kovidgoyal.net/kitty/) (or another Kitty Graphics Protocol terminal) + ImageMagick (`magick`) for inline image previews
  - `tmux` for seamless Neovim/tmux split navigation (`<C-h/j/k/l>`); add `set -g allow-passthrough on` to `~/.tmux.conf` if you want inline images inside tmux
  - `gh` CLI for GitHub PR and issue reviews (`octo.nvim`)

## Installation

### Standard install (with safe timestamped backup)

This backs up any existing Neovim config directory or symlink to a unique timestamped path and aborts before cloning if the backup fails:

```sh
NVIM_CFG="${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
if [ -e "$NVIM_CFG" ] || [ -L "$NVIM_CFG" ]; then
  BACKUP="${NVIM_CFG}.bak-$(date +%Y%m%d-%H%M%S)"
  [ ! -e "$BACKUP" ] && [ ! -L "$BACKUP" ] || { echo "Backup path exists: $BACKUP" >&2; exit 1; }
  mv -- "$NVIM_CFG" "$BACKUP" || { echo "Backup failed; aborting install." >&2; exit 1; }
  echo "Backed up existing config to: $BACKUP"
fi
git clone https://github.com/Adibayuluthfiansyah/nvim-config.git "$NVIM_CFG"
nvim
```

If cloning fails or you want your previous config back right away, move the backup back into place:

```sh
mv -- "$BACKUP" "$NVIM_CFG"
```

### Isolated install (`NVIM_APPNAME`)

Try this config without touching your existing Neovim config, plugins, state, or cache:

```sh
git clone https://github.com/Adibayuluthfiansyah/nvim-config.git "${XDG_CONFIG_HOME:-$HOME/.config}/nvim-monokai"
NVIM_APPNAME=nvim-monokai nvim
```

## First-Time Setup

- **Automatic bootstrap**: On first launch, `lazy.nvim` bootstraps itself, installs pinned plugin revisions from `lazy-lock.json`, and seeds `lazyvim.json` from `lazyvim.defaults.json`. Restart Neovim once installation finishes, then run `:checkhealth` to inspect your environment.
- **Language tooling**: Run `:Mason` to install or review LSP servers, formatters, linters, and debug adapters for the languages you work with.
- **Optional account-backed integrations** (never required for core editing):
  - **Copilot**: Run `:Copilot auth` to enable AI completions.
  - **Octo**: Authenticate with `gh auth login` for GitHub PR and issue workflows.
  - **Kulala**: Works on public HTTP endpoints without authentication; protected endpoints require your own credentials or headers.

## Getting Started

Space (`<Space>`) is the leader key. Press `<Space>` and pause anytime to browse menus with Which-Key.

| Keys | Action |
| --- | --- |
| `<Space>e` | Toggle Explorer (`nvim .` opens it beside the dashboard) |
| `<Space>ff` / `<Space>sg` | Find files / Search text across project |
| `[b` / `]b` / `<Space>bd` | Previous / next / close buffer |
| `<Space>fS` / `<Space>ft` | Floating terminal / Split terminal |
| `gd` / `gr` / `K` | Go to definition / References / Hover docs |
| `<Space>cA` / `<Space>cf` | Code action diff preview / Format file |
| `<Space>su` | Visual Undo history with diff preview |
| `zc` / `zo` / `zK` | Close fold / Open fold / Floating fold preview |
| `<M-Up/Down/Left/Right>` | Move through syntax tree (`<M-S-Arrows>` to swap nodes) |
| `<Space>gd` / `<Space>gH` | Diffview / Git hunks |
| `<Space>uWp` | Pick workspace (Studio / Focus / Debug / Git / Docs) |
| `<Space>ua` / `<Space>urM` | Toggle animations / Cycle Full → Subtle → Reduced motion |
| `<Space>urp` | Switch between Full Rice and Lightweight profile |

## Customization

- **Lightweight mode**: Press `<Space>urp` or launch with `NVIM_RICE_PROFILE=lightweight nvim`. Keeps LSP and dev tooling active while disabling decorative overlays and animations.
- **Reduced motion**: Launch with `NVIM_REDUCED_MOTION=1 nvim`, or cycle `<Space>urM` at runtime.
- **Classic dashboard artwork**: Set `vim.g.dashboard_art = "classic"` in `lua/config/options.lua` to use the original six-row LazyVim ASCII header.
- **Optional Omarchy theme sync**: Launch with `NVIM_THEME=omarchy nvim` to follow `lua/plugins/theme.lua`. If the file is missing, it falls back cleanly to Ultra Black Monokai.
- **Personal tweaks**: Edit `lua/config/options.lua`, `lua/config/keymaps.lua`, or add plugin specs under `lua/plugins/`.

## Known Limitations & Troubleshooting

- **Platform & version scope**: Verified on Linux with Neovim `0.12.6`. macOS and Windows are untested.
- **Dependency pinning boundary**: `lazy-lock.json` pins Neovim plugin commits, not external Mason packages, Treesitter parser binaries, or system language runtimes. Running `:TSUpdate` may update parsers beyond the tested versions.
- **Verification scope**: Core UI, Treesitter parsing, folding, diagnostics, workspaces, profiles, and Git helpers were functionally tested; `conform.nvim`, `nvim-dap`, `neotest`, `tiny-code-action`, and `treewalker` were verified via module-load checks rather than full end-to-end language suites.
- **Inline images**: Require a Kitty Graphics Protocol terminal and `magick` (plus `set -g allow-passthrough on` inside `tmux`). Unsupported terminals degrade gracefully without errors.
- **Missing icons / stalled install / Mason errors**: Select a Nerd Font in your terminal; run `nvim --headless "+Lazy! restore" +qa` to sync pinned plugins; ensure the matching language runtime is on `PATH` before installing Mason packages.

## Updates & Rollback

Check your branch and save or commit any local edits before updating, then fast-forward and restore locked plugins:

```sh
git -C "${XDG_CONFIG_HOME:-$HOME/.config}/nvim" status --short --branch
git -C "${XDG_CONFIG_HOME:-$HOME/.config}/nvim" pull --ff-only
nvim --headless "+Lazy! restore" +qa
```

For an isolated `NVIM_APPNAME=nvim-monokai` install:

```sh
git -C "${XDG_CONFIG_HOME:-$HOME/.config}/nvim-monokai" pull --ff-only
NVIM_APPNAME=nvim-monokai nvim --headless "+Lazy! restore" +qa
```

### Safe rollback to V2 (`430dcb1`)

Preserve local changes first, then switch cleanly to a recovery branch at the V2 baseline commit `430dcb1` (works even after V3 is merged into `main`, and handles an existing `rollback/v2` branch safely):

```sh
NVIM_CFG="${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
if git -C "$NVIM_CFG" show-ref --verify --quiet refs/heads/rollback/v2; then
  git -C "$NVIM_CFG" switch rollback/v2
else
  git -C "$NVIM_CFG" switch -c rollback/v2 430dcb1
fi
nvim --headless "+Lazy! restore" +qa
```

Note: Rollback restores the configuration and locked plugin revisions; it does not downgrade separately managed Mason packages, Treesitter parsers, or local editor state. To return to V3 afterward:

```sh
git -C "${XDG_CONFIG_HOME:-$HOME/.config}/nvim" switch main
nvim --headless "+Lazy! restore" +qa
```

## License

[Apache-2.0](LICENSE) · [Third-party notices](THIRD_PARTY_NOTICES.md)
