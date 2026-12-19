# MORN1NGST4R · Event Horizon

A keyboard-first LazyVim configuration. V4 pairs Monokai Pro syntax with a solid Refined Dark background. Start in Orbit, open a project and follow a function from its definition to a breakpoint.

[![Orbit dashboard with keyboard focus moving between file, workspace and tool shortcuts](assets/demo/showcase.gif)](assets/demo/showcase.gif)

[Try it](#try-it) · [Navigation](#navigation) · [Workspaces](#workspaces) · [Language tools](#language-tools)

## Try it

Use Neovim 0.12+ and the tree-sitter CLI 0.26.1+. Tested on Linux with Neovim 0.12.6. Install Git, curl, tar, unzip, ripgrep, fd and a C compiler. Some Mason packages also need Node.js, npm or Python with pip. Use a true-color terminal with a Nerd Font for the icons. The demos use FiraCode Nerd Font at 9 pt. Kitty, tmux and Omarchy are optional.

Start with an isolated app name to keep your current configuration, plugins, state and cache separate.

```sh
git clone https://github.com/Adibayuluthfiansyah/nvim-config.git "${XDG_CONFIG_HOME:-$HOME/.config}/nvim-monokai" &&
  NVIM_APPNAME=nvim-monokai nvim
```

First launch uses [lazy-lock.json](lazy-lock.json) for plugin revisions and seeds the active extras from [lazyvim.defaults.json](lazyvim.defaults.json). Keep the editor open while plugins, parsers and tools download. Once the installs finish, restart with the same app name, then run `:checkhealth` and `:Mason`. The lockfile covers Neovim plugins. Mason packages, parser binaries and language runtimes are managed separately.

<details>
<summary>Install as your default Neovim configuration</summary>

The following block moves an existing config or symlink to a timestamped backup. Keep the printed backup path.

```sh
(
  set -eu
  cfg="${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
  if [ -e "$cfg" ] || [ -L "$cfg" ]; then
    backup="$cfg.bak-$(date +%Y%m%d-%H%M%S)"
    [ ! -e "$backup" ] && [ ! -L "$backup" ] || exit 1
    mv -- "$cfg" "$backup"
    printf 'Saved %s\n' "$backup"
  fi
  git clone https://github.com/Adibayuluthfiansyah/nvim-config.git "$cfg"
)
```

Run `nvim` once cloning succeeds. To restore the backup, close Neovim, move the new directory aside and move the saved directory or symlink back to its original path. Restoring the config alone leaves installed tooling and caches in place.

</details>

## Navigation

Launch `nvim` without a file to see Orbit. Use `j` and `k` to change rows, `Tab` and `Shift-Tab` to move across a row, and `Enter` to run the highlighted action. Direct shortcuts work immediately.

| Open | Workspace | Tools |
| --- | --- | --- |
| `f` Find files | `p` Projects | `c` Edit config |
| `g` Search text | `w` Workspaces | `l` Plugins |
| `r` Recent files | `m` Toggle profile | `x` Lazy extras |
| `n` New buffer | `s` Resume session | `q` Quit |

**Sharing your screen?** Start with `NVIM_ORBIT_PRIVATE=1 nvim` to hide recent files and the session path on Orbit. The `s` shortcut still restores the session. Pressing `r` opens the full recent-file picker.

By default, Orbit skips common credential filenames and sensitive directories such as `.env`, `*.pem` and `.ssh/`. This is a filename filter. It leaves your history, Explorer and editor buffers alone.

The [Orbit artwork](lua/config/orbit/) uses precomputed ASCII and highlight groups at 86, 56 and 44 columns. Short windows can skip the artwork. Set `vim.g.dashboard_art = "classic"` in [options.lua](lua/config/options.lua) for the original LazyVim header on wide screens.

### Explorer

The gold mark tracks the open file. Its parent folders stay warm as the selection moves. Use `h` and `l` to collapse and expand a branch, or drag the divider for longer paths. Below 92 columns the tree opens in a temporary panel.

Hidden and ignored files are visible by default. Press `H` and `I` in the list to toggle them.

[![Explorer navigation in a mixed-language project, with a branch collapsing and reopening in Refined Dark, followed by Flexoki Light](assets/demo/workflow.gif)](assets/demo/workflow.gif)

[Studio in Refined Dark](assets/screens/studio.png) · [Same project in Flexoki Light](assets/screens/light.png)

### Editor shortcuts

In Monokai Pro, the current search match stays orange as you move with `n` and `N`. Other matches keep a muted background.

Space is the leader. Pause after pressing it to see available commands in Which-key.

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
| `<Space>urg` | Toggle animated edit feedback for this session. Reduced Motion keeps it off. |
| `<Space>urp` | Switch between Full Rice and Lightweight profile |

## Workspaces

| Shortcut | Workspace | What changes |
| --- | --- | --- |
| `<Space>uWs` | Studio | Open the project tree and bring breadcrumbs back. |
| `<Space>uWf` | Focus | Center the current buffer and dim code outside the active scope. |
| `<Space>uWd` | Debug | Open DAP panels and follow the amber execution line in Monokai Pro. |
| `<Space>uWg` | Git | Review changes in Diffview. |
| `<Space>uWm` | Docs | Wrap text at word boundaries and enable Markdown rendering. |
| `<Space>uWr` | Reset | Close workspace panels and restore reading options. |

### A debugging session

Helios is a small example project used for these recordings. Six voltage readings go into a C function. CodeLLDB stops just before the first `printf`. The watch panel shows a mean of 42 mV, with a minimum of 18 and a maximum of 76.

[![Neovim paused at line 37 with three evaluated C variables in the watch panel](assets/screens/debug.png)](assets/screens/debug.png)

Open the full-resolution views to compare [Focus on the C loop](assets/screens/focus.png), [TypeScript with vtsls](assets/screens/typescript.png) and [Docs with a Markdown table](assets/screens/docs.png).

### Motion and profiles

[![Removing a printf line in C, putting it back, undoing and redoing the edit, then opening the header in a split](assets/demo/motion.gif)](assets/demo/motion.gif)

Click a GIF to open it at 1920 × 1080. The clips pause on selected frames so you can read the code.

| Mode | Behaviour |
| --- | --- |
| Full | Short split transitions, smooth scroll and editing feedback. Kitty owns the cursor trail when detected. |
| Subtle | Keep smooth scrolling and edit feedback. Splits, indent guides and the cursor move immediately. |
| Reduced | Disable editor motion and keep brief static range cues. Terminal cursor effects remain independent. |
| Lightweight | Start with reduced motion and fewer overlays while keeping language tools available. |

```sh
NVIM_REDUCED_MOTION=1 nvim
NVIM_RICE_PROFILE=lightweight nvim
NVIM_THEME=omarchy nvim
```

For the isolated install, add `NVIM_APPNAME=nvim-monokai` before the command. Standalone mode uses Monokai Pro. Omarchy mode reads the optional `lua/plugins/theme.lua` symlink when its target exists. A dangling link is expected on a standalone install. To try a light background in the running editor, use `:colorscheme flexoki-light`. Return with `:colorscheme monokai-pro`.

## Language tools

Use `:checkhealth vim.lsp` inside a project to inspect attached clients and `:ConformInfo` to check formatters. Open the project root so tools can resolve local configuration.

| Stack | Editor integration | Check the project |
| --- | --- | --- |
| TypeScript, JavaScript, React, Next.js | vtsls, Blink, Oxc | Use the project's package manager, local TypeScript and declared check or test scripts. |
| Go | gopls, goimports, gofumpt, Delve | `go test ./...`, `go test -race ./...`, `go vet ./...` |
| Rust | Rustaceanvim, rust-analyzer, rustfmt | `cargo check`, `cargo test`, `cargo clippy` |
| C and C++ | clangd, clang-format, clang-tidy, CodeLLDB | Build with debug symbols. For CMake use `-DCMAKE_EXPORT_COMPILE_COMMANDS=ON` so clangd sees project flags. |
| Python | Pyright, Ruff, venv-selector, debugpy | Select the project interpreter with `<Space>cv`. Run `python -m unittest` or `python -m pytest` in the matching environment. |

For C debugging, build the executable in the same source tree, place a breakpoint with `<Space>db`, then start with `<Space>dc`. CodeLLDB uses IPv4 loopback. Check variables in Debug and use Quickfix or Trouble to revisit compiler errors.

Neotest uses language adapters where configured. Keep project-specific build, test and dependency checks in the terminal. Use Kulala for HTTP requests and keep credentials out of tracked files.

## Optional integrations and troubleshooting

- If icons look broken, check the terminal font. For system clipboard support install `wl-copy` and `wl-paste` on Wayland, or `xclip` or `xsel` on X11.
- Inline image previews need a compatible terminal and ImageMagick. tmux may also require `allow-passthrough` for these previews.
- Copilot can download its server when you open a file, even before sign-in. If you are offline, expect a download warning. Use `:Copilot auth` to sign in. Octo uses the GitHub CLI and `gh auth login`.
- If `tsc` or pytest is missing, check the project's dependencies and active environment before changing the editor. A working language server does not install the project's test runner.
- Add personal plugin modules to [config/specs.lua](lua/config/specs.lua). The config imports an explicit list and keeps the optional Omarchy file separate.

## Updates and recovery

Save local edits before updating. Use a fast-forward update from the configuration directory, then run `:Lazy restore` and restart. For rollback, restore your saved configuration together with its lockfile and repeat `:Lazy restore`. The historical V2 baseline is `430dcb1`.

## License

[Apache-2.0](LICENSE) · [Third-party notices](THIRD_PARTY_NOTICES.md)
