# MORN1NGST4R · Event Horizon

A keyboard-first LazyVim configuration. V4 pairs Monokai Pro syntax with a solid Refined Dark background. Start in Orbit, open a project and follow a function from its definition to a breakpoint.

[![Orbit dashboard with keyboard focus moving between file, workspace and tool shortcuts](assets/demo/showcase.gif)](assets/demo/showcase.gif)

[Try it](#try-it) · [Navigation](#navigation) · [Workspaces](#workspaces) · [Language tools](#language-tools) · [Git](#git) · [Plugin inventory](#plugin-inventory) · [Troubleshooting](#troubleshooting)

## Try it

The reference setup runs Neovim 0.12.6 on Linux with tree-sitter CLI 0.26.9. The pinned Treesitter branch requires Neovim 0.12 or later and tree-sitter CLI 0.26.1 or later. Newer editor releases need separate testing. Install Git, curl, tar, unzip, ripgrep, fd and a C compiler. Some Mason packages also need Node.js, npm or Python with pip. Use a true-color terminal with a Nerd Font for the icons. The demos use FiraCode Nerd Font at 9 pt. Kitty, tmux and Omarchy are optional.

Run the following in a POSIX shell (`sh` from Fish). Use a fresh app name to keep your current configuration, plugins, state and cache separate.

Choose another name throughout if `nvim-monokai` already has data. The clone requires access to the repository.

```sh
test ! -e "${XDG_CONFIG_HOME:-$HOME/.config}/nvim-monokai" &&
  test ! -L "${XDG_CONFIG_HOME:-$HOME/.config}/nvim-monokai" &&
  git clone https://github.com/Adibayuluthfiansyah/nvim-config.git "${XDG_CONFIG_HOME:-$HOME/.config}/nvim-monokai" &&
  NVIM_APPNAME=nvim-monokai nvim
```

First launch needs network access and runs third-party build steps. It uses [lazy-lock.json](lazy-lock.json) for plugin revisions and seeds the active extras from [lazyvim.defaults.json](lazyvim.defaults.json). Keep the editor open while plugins, parsers and tools download. Once the installs finish, restart with the same app name, then run `:checkhealth` and `:Mason`. The lockfile covers Neovim plugins. Mason packages, parser binaries and language runtimes are managed separately.

<details>
<summary>Install as your default Neovim configuration</summary>

Use this only after trying the isolated setup. This shares the usual `nvim` data and state directories. Close Neovim first. The following POSIX shell block moves an existing config or symlink to a timestamped backup. Keep the printed backup path.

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

## Configuration layout

Event Horizon keeps project work in the editor and leaves builds and account selection to the shell. The same root feeds the file picker, Explorer and project terminals. The workspace keys change the view without changing the project.

| Path | Responsibility |
| --- | --- |
| [init.lua](init.lua) → [config/lazy.lua](lua/config/lazy.lua) | Bootstrap lazy.nvim and LazyVim at locked commits, prepend lazy.nvim to the runtime path and import specs. Automatic update checks are off. |
| [lazyvim.defaults.json](lazyvim.defaults.json) | Seed 33 extras **only when** local `lazyvim.json` is absent. Use `:LazyExtras` for subsequent changes. The active file is ignored by Git. |
| [config/options.lua](lua/config/options.lua) | Configure the clipboard, relative numbers, rounded borders, mouse movement and Snacks Explorer before plugin setup. |
| [config/specs.lua](lua/config/specs.lua) → [plugins/](lua/plugins/) | Import selected modules, merge Mason tool requests and set CodeLLDB to IPv4 loopback. Add new plugin files to this list. |
| [config/autocmds.lua](lua/config/autocmds.lua) | Apply palette and mode highlights, large-file guards, yank feedback and undo/redo maps. LazyVim loads these early with file arguments or on `VeryLazy` without them. |
| [config/keymaps.lua](lua/config/keymaps.lua) | On `VeryLazy`, set up folds, workspaces, motion controls and the second terminal. |
| [palette](lua/config/palette.lua), [surfaces](lua/config/surfaces.lua), [lualine](lua/plugins/lualine.lua), [UI](lua/plugins/ui.lua) | Coordinate syntax colors, panels, status line, buffer tabs, completion windows and notifications. |

## Navigation

Launch `nvim` without a file to see Orbit. Use `j` and `k` to change rows, `Tab` and `Shift-Tab` to move across a row, and `Enter` to run the highlighted action. Use the direct shortcuts below or `1`–`3` for displayed recent files. See [dashboard actions](lua/plugins/dashboard.lua#L11-L28) and [Orbit selection](lua/config/orbit/init.lua#L120-L131).

| Open | Workspace | Tools |
| --- | --- | --- |
| `f` Find files | `p` Projects | `c` Edit config |
| `g` Search text | `w` Workspaces | `l` Plugins |
| `r` Recent files | `m` Toggle profile | `x` Lazy extras |
| `n` New buffer | `s` Resume session | `q` Quit |

**Sharing your screen?** Start with `NVIM_ORBIT_PRIVATE=1 nvim` to hide recent files and the session path on Orbit. The `s` shortcut can still restore an available session. Pressing `r` opens the full recent-file picker.

By default, Orbit skips common credential filenames and sensitive directories such as `.env`, `*.pem` and `.ssh/`. This is a filename filter. It leaves your history, Explorer and editor buffers alone.

The [Orbit artwork](lua/config/orbit/) uses precomputed ASCII and highlight groups at 86, 56 and 44 columns. Short windows can skip the artwork. Set `vim.g.dashboard_art = "classic"` in [options.lua](lua/config/options.lua) for the original LazyVim header on wide screens.

### Explorer

`<Space>e` opens at the project root and `<Space>E` uses the current directory. The gold mark tracks the open file. Its parent folders stay warm as the selection moves. Use `h` and `l` to collapse and expand a branch, or drag the divider for longer paths. Below 92 columns the tree opens in a temporary panel.

Hidden and ignored files are visible by default. Press `H` and `I` in the list to toggle them.

[![Explorer navigation in a mixed-language project, with a branch collapsing and reopening in Refined Dark, followed by Flexoki Light](assets/demo/workflow.gif)](assets/demo/workflow.gif)

[Studio in Refined Dark](assets/screens/studio.png) · [Same project in Flexoki Light](assets/screens/light.png)

### Editor shortcuts

`Space` is the leader and `\` is the local leader. Press Space and pause for Which-key. Below, `SPC` means Space. Keys are case-sensitive. Normal mode is the default. **V** includes Visual and Select (`v`), **X** means Visual only, and **O** means operator-pending. Links point to the local definitions. The inherited shortcuts are a selection from the pinned LazyVim and plugin defaults.

| Keys | Action | Definition |
| --- | --- | --- |
| `SPC ff` / `SPC sg` | Find files / search project text | Snacks picker |
| `[b` / `]b` / `SPC bd` | Previous / next / close buffer | LazyVim, Bufferline |
| `SPC fS` / `SPC ft` / `SPC fT` | Second terminal in a float / root split / current directory split | [Floating terminal](lua/config/keymaps.lua#L15-L21), LazyVim |
| `Ctrl-h/j/k/l` / `Ctrl-\` | Move left/down/up/right across splits and tmux panes / previous pane | [Navigator](lua/plugins/tmux-navigator.lua#L11-L16) |
| `u` / `Ctrl-r` | Count-aware undo / redo with optional line feedback | [History](lua/config/autocmds.lua#L103-L119) |
| `SPC su` | Pick undo history with a diff preview | [Snacks](lua/plugins/ui.lua#L69-L75) |
| `zc` / `zo` / `zK` | Close / open / preview a closed fold | Native folds, [preview](lua/config/folding.lua#L106) |
| `SPC cB` / `[;` / `];` | Pick a breadcrumb / jump to context start / next context | [Dropbar](lua/plugins/editor-ux.lua#L78-L98) |
| `Alt-↑/↓/←/→` | Move up/down/out/in through syntax nodes (also V) | [Treewalker](lua/plugins/editor-ux.lua#L231-L234) |
| `Alt-Shift-↑/↓/←/→` | Swap the current node in that direction | [Treewalker](lua/plugins/editor-ux.lua#L235-L238) |
| `SPC cA` | Preview a code action with a diff (also X) | [Tiny Code Action](lua/plugins/editor-ux.lua#L223-L229) |
| `SPC cO` | Open source actions in buffers where the LSP supports code actions | [LSP mappings](lua/plugins/editor-ux.lua#L198-L210) |
| `SPC uR` | Clear search highlights, refresh diffs and redraw | [Redraw](lua/config/keymaps.lua#L5-L9) |

In Monokai Pro the current search match stays orange as you move with `n` and `N`. Other matches use a muted background.

<details>
<summary>Inherited plugin shortcuts by mode and source</summary>

These are named actions from the merged lazy.nvim key specs. The local mappings above and in [Git](#git) take priority in this guide. Numbers in parentheses refer to lines in the linked LazyVim source. Modes are `n` Normal, `i` Insert, `s` Select, `v` Visual and Select, `x` Visual, `o` operator-pending and `c` command-line. File types appear beside the mode when restricted.

The list describes declarations. Buffer-local mappings, plugin load order and terminal encoding can affect what runs. In an active buffer, inspect `:verbose map`, `:verbose map!` and `:verbose tmap` for the actual bindings. In Octo buffers `@` and `#` also act as Insert-mode triggers. Octo groups its local actions under `\`.

| Plugin source | Mode | Keys and actions |
| --- | --- | --- |
| [bufferline.nvim](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/ui.lua#L8) | n | `SPC bp` Toggle Pin (8) · `SPC bP` Delete Non-Pinned Buffers (9) · `SPC br` Delete Buffers to the Right (10) · `SPC bl` Delete Buffers to the Left (11) · `<S-h>` Prev Buffer (12) |
| [bufferline.nvim](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/ui.lua#L13) | n | `<S-l>` Next Buffer (13) · `[b` Prev Buffer (14) · `]b` Next Buffer (15) · `[B` Move buffer prev (16) · `]B` Move buffer next (17) |
| [bufferline.nvim](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/ui.lua#L18) | n | `SPC bj` Pick Buffer (18) |
| [conform.nvim](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/formatting.lua#L28) | n x | `SPC cF` Format Injected Langs (28) |
| [dial.nvim](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/extras/editor/dial.lua#L20) | n v | `<C-a>` Increment (20) · `<C-x>` Decrement (21) |
| [dial.nvim](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/extras/editor/dial.lua#L22) | n x | `g<C-a>` Increment (22) · `g<C-x>` Decrement (23) |
| [flash.nvim](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/editor.lua#L38) | n o x | `s` Flash (38) · `S` Flash Treesitter (39) |
| [flash.nvim](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/editor.lua#L40) | o | `r` Remote Flash (40) |
| [flash.nvim](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/editor.lua#L41) | o x | `R` Treesitter Search (41) |
| [flash.nvim](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/editor.lua#L42) | c | `<c-s>` Toggle Flash Search (42) |
| [flash.nvim](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/editor.lua#L44) | n o x | `<c-space>` Treesitter Incremental Selection (44) |
| [grug-far.nvim](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/editor.lua#L10) | n x | `SPC sr` Search and Replace (10) |
| [harpoon](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/extras/editor/harpoon2.lua#L15) | n | `SPC H` Harpoon File (15) · `SPC h` Harpoon Quick Menu (22) · `SPC 1` Harpoon to File 1 (33) · `SPC 2` Harpoon to File 2 (33) · `SPC 3` Harpoon to File 3 (33) |
| [harpoon](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/extras/editor/harpoon2.lua#L33) | n | `SPC 4` Harpoon to File 4 (33) · `SPC 5` Harpoon to File 5 (33) · `SPC 6` Harpoon to File 6 (33) · `SPC 7` Harpoon to File 7 (33) · `SPC 8` Harpoon to File 8 (33) |
| [harpoon](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/extras/editor/harpoon2.lua#L33) | n | `SPC 9` Harpoon to File 9 (33) |
| [kulala.nvim](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/extras/util/rest.lua#L12) | n | `SPC Rb` Open scratchpad (12) |
| [kulala.nvim](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/extras/util/rest.lua#L13) | n · http | `SPC Rc` Copy as cURL (13) · `SPC RC` Paste from curl (14) · `SPC Re` Set environment (15) · `SPC Rg` Download GraphQL schema (17) · `SPC Ri` Inspect current request (22) |
| [kulala.nvim](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/extras/util/rest.lua#L23) | n · http | `SPC Rn` Jump to next request (23) · `SPC Rp` Jump to previous request (24) · `SPC Rq` Close window (25) |
| [kulala.nvim](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/extras/util/rest.lua#L26) | n | `SPC Rr` Replay the last request (26) |
| [kulala.nvim](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/extras/util/rest.lua#L27) | n · http | `SPC Rs` Send the request (27) · `SPC RS` Show stats (28) · `SPC Rt` Toggle headers/body (29) |
| [markdown-preview.nvim](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/extras/lang/markdown.lua#L84) | n · markdown | `SPC cp` Markdown Preview (84) |
| [mason.nvim](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/lsp/init.lua#L285) | n | `SPC cm` Mason (285) |
| [mini.surround](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/extras/coding/mini-surround.lua#L26) | n x | `gsa` Add Surrounding (26) |
| [mini.surround](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/extras/coding/mini-surround.lua#L27) | n | `gsd` Delete Surrounding (27) · `gsf` Find Right Surrounding (28) · `gsF` Find Left Surrounding (29) · `gsh` Highlight Surrounding (30) · `gsr` Replace Surrounding (31) |
| [mini.surround](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/extras/coding/mini-surround.lua#L32) | n | `gsn` Update `MiniSurround.config.n_lines` (32) |
| [neogen](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/extras/coding/neogen.lua#L7) | n | `SPC cn` Generate Annotations (Neogen) (7) |
| [neotest](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/extras/test/core.lua#L109) | n | `SPC ta` Attach to Test (109) · `SPC tt` Run File (110) · `SPC tT` Run All Test Files (111) · `SPC tr` Run Nearest (112) · `SPC tl` Run Last (113) |
| [neotest](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/extras/test/core.lua#L114) | n | `SPC ts` Toggle Summary (114) · `SPC to` Show Output (115) · `SPC tO` Toggle Output Panel (116) · `SPC tS` Stop (117) · `SPC tw` Toggle Watch (118) |
| [noice.nvim](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/ui.lua#L228) | c | `<S-Enter>` Redirect Cmdline (228) |
| [noice.nvim](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/ui.lua#L229) | n | `SPC snl` Noice Last Message (229) · `SPC snh` Noice History (230) · `SPC sna` Noice All (231) · `SPC snd` Dismiss All (232) · `SPC snt` Noice history picker via Snacks (233) |
| [noice.nvim](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/ui.lua#L234) | i n s | `<c-f>` Scroll Forward (234) · `<c-b>` Scroll Backward (235) |
| [nvim-dap](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/extras/dap/core.lua#L36) | n | `SPC dB` Breakpoint Condition (36) · `SPC db` Toggle Breakpoint (37) · `SPC dc` Run/Continue (38) · `SPC da` Run with Args (39) · `SPC dC` Run to Cursor (40) |
| [nvim-dap](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/extras/dap/core.lua#L41) | n | `SPC dg` Go to Line (No Execute) (41) · `SPC di` Step Into (42) · `SPC dj` Down (43) · `SPC dk` Up (44) · `SPC dl` Run Last (45) |
| [nvim-dap](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/extras/dap/core.lua#L46) | n | `SPC do` Step Out (46) · `SPC dO` Step Over (47) · `SPC dP` Pause (48) · `SPC dr` Toggle REPL (49) · `SPC ds` Session (50) |
| [nvim-dap](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/extras/dap/core.lua#L51) | n | `SPC dt` Terminate (51) · `SPC dw` Widgets (52) |
| [nvim-dap](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/extras/test/core.lua#L126) | n | `SPC td` Debug Nearest (126) |
| [nvim-dap-python](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/extras/lang/python.lua#L87) | n · python | `SPC dPt` Debug Method (87) · `SPC dPc` Debug Class (88) |
| [nvim-dap-ui](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/extras/dap/core.lua#L86) | n | `SPC du` Dap UI (86) |
| [nvim-dap-ui](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/extras/dap/core.lua#L87) | n x | `SPC de` Eval (87) |
| [octo.nvim](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/extras/util/octo.lua#L28) | n | `SPC gi` List Issues (28) · `SPC gI` Search Issues (29) · `SPC gp` List PRs (30) · `SPC gP` Search PRs (31) · `SPC gr` List Repos (32) |
| [persistence.nvim](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/util.lua#L49) | n | `SPC qs` Restore Session (49) · `SPC qS` Select Session (50) · `SPC ql` Restore Last Session (51) · `SPC qd` Don't Save Current Session (52) |
| [snacks.nvim](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/extras/editor/snacks_explorer.lua#L8) | n | `SPC fe` Explorer Snacks (root dir) (8) · `SPC fE` Explorer Snacks (cwd) (15) · `SPC e` Explorer Snacks (root dir) (21) · `SPC E` Explorer Snacks (cwd) (22) |
| [snacks.nvim](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/extras/editor/snacks_picker.lua#L59) | n | `SPC ,` Buffers (59) · `SPC /` Grep (Root Dir) (60) · `SPC :` Command History (61) · `SPC Space` Find Files (Root Dir) (62) · `SPC n` Notification History (63) |
| [snacks.nvim](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/extras/editor/snacks_picker.lua#L65) | n | `SPC fb` Buffers (65) · `SPC fB` Buffers (all) (66) · `SPC fc` Find Config File (67) · `SPC ff` Find Files (Root Dir) (68) · `SPC fF` Find Files (cwd) (69) |
| [snacks.nvim](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/extras/editor/snacks_picker.lua#L70) | n | `SPC fg` Find Files (git-files) (70) · `SPC fr` Recent (71) · `SPC fR` Recent (cwd) (72) · `SPC fp` Projects (73) · `SPC gD` Git Diff (origin) (76) |
| [snacks.nvim](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/extras/editor/snacks_picker.lua#L77) | n | `SPC gs` Git Status (77) · `SPC gS` Git Stash (78) · `SPC sb` Buffer Lines (84) · `SPC sB` Grep Open Buffers (85) · `SPC sg` Grep (Root Dir) (86) |
| [snacks.nvim](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/extras/editor/snacks_picker.lua#L87) | n | `SPC sG` Grep (cwd) (87) · `SPC sp` Search for Plugin Spec (88) |
| [snacks.nvim](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/extras/editor/snacks_picker.lua#L89) | n x | `SPC sw` Visual selection or word (Root Dir) (89) · `SPC sW` Visual selection or word (cwd) (90) |
| [snacks.nvim](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/extras/editor/snacks_picker.lua#L92) | n | `SPC s"` Registers (92) · `SPC s/` Search History (93) · `SPC sa` Autocmds (94) · `SPC sc` Command History (95) · `SPC sC` Commands (96) |
| [snacks.nvim](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/extras/editor/snacks_picker.lua#L97) | n | `SPC sd` Diagnostics (97) · `SPC sD` Buffer Diagnostics (98) · `SPC sh` Help Pages (99) · `SPC sH` Highlights (100) · `SPC si` Icons (101) |
| [snacks.nvim](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/extras/editor/snacks_picker.lua#L102) | n | `SPC sj` Jumps (102) · `SPC sk` Keymaps (103) · `SPC sl` Location List (104) · `SPC sM` Man Pages (105) · `SPC sm` Marks (106) |
| [snacks.nvim](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/extras/editor/snacks_picker.lua#L107) | n | `SPC sR` Resume (107) · `SPC sq` Quickfix List (108) · `SPC uC` Colorschemes (111) |
| [snacks.nvim](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/ui.lua#L293) | n | `SPC un` Dismiss All Notifications (293) |
| [snacks.nvim](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/util.lua#L34) | n | `SPC .` Toggle Scratch Buffer (34) · `SPC S` Select Scratch Buffer (35) · `SPC dps` Profiler Scratch Buffer (36) |
| [todo-comments.nvim](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/editor.lua#L263) | n | `]t` Next Todo Comment (263) · `[t` Previous Todo Comment (264) · `SPC xt` Todo (265) · `SPC xT` Todo/Fix/Fixme (266) |
| [todo-comments.nvim](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/extras/editor/snacks_picker.lua#L165) | n | `SPC st` Todo (165) · `SPC sT` Todo/Fix/Fixme (166) |
| [trouble.nvim](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/editor.lua#L217) | n | `SPC xx` Diagnostics (217) · `SPC xX` Buffer Diagnostics (218) · `SPC cs` Symbols (219) · `SPC cS` LSP references/definitions/... (220) · `SPC xL` Location List (221) |
| [trouble.nvim](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/editor.lua#L222) | n | `SPC xQ` Quickfix List (222) · `[q` Previous Trouble/Quickfix Item (224) · `]q` Next Trouble/Quickfix Item (238) |
| [venv-selector.nvim](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/extras/lang/python.lua#L107) | n · python | `SPC cv` Select VirtualEnv (107) |
| [vim-dadbod-ui](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/extras/lang/sql.lua#L81) | n | `SPC D` Toggle DBUI (81) |
| [which-key.nvim](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/editor.lua#L106) | n | `SPC ?` Buffer Keymaps (which-key) (106) · `<c-w><space>` Window Hydra Mode (which-key) (113) |
| [yanky.nvim](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/extras/coding/yanky.lua#L15) | n x | `SPC p` Open Yank History (15) · `y` Yank Text (29) · `p` Put Text After Cursor (30) · `P` Put Text Before Cursor (31) · `gp` Put Text After Selection (32) |
| [yanky.nvim](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/extras/coding/yanky.lua#L33) | n x | `gP` Put Text Before Selection (33) |
| [yanky.nvim](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/extras/coding/yanky.lua#L34) | n | `[y` Cycle Forward Through Yank History (34) · `]y` Cycle Backward Through Yank History (35) · `]p` Put Indented After Cursor (Linewise) (36) · `[p` Put Indented Before Cursor (Linewise) (37) · `]P` Put Indented After Cursor (Linewise) (38) |
| [yanky.nvim](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/extras/coding/yanky.lua#L39) | n | `[P` Put Indented Before Cursor (Linewise) (39) · `>p` Put and Indent Right (40) · `<p` Put and Indent Left (41) · `>P` Put Before and Indent Right (42) · `<P` Put Before and Indent Left (43) |
| [yanky.nvim](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/extras/coding/yanky.lua#L44) | n | `=p` Put After Applying a Filter (44) · `=P` Put Before Applying a Filter (45) |

</details>

## Git

Use `SPC gg` for Lazygit at the Git root. Review the current changes with Diffview or choose a hunk with the Snacks picker. Gitsigns shows current-line blame and installs its maps only in attached buffers.

| Keys | Action | Definition |
| --- | --- | --- |
| `SPC gS` / `SPC goS` | Browse Git stashes / search GitHub | [Snacks](https://github.com/LazyVim/LazyVim/blob/0fa4a847929fc6beae40a3063615a58115678c34/lua/lazyvim/plugins/extras/editor/snacks_picker.lua#L78), [Octo](lua/plugins/git.lua#L2-L9) |
| `SPC gd` / `SPC gH` | Open Diffview / pick Git hunks | [Diffview](lua/plugins/git.lua#L82), [Snacks override](lua/plugins/ui.lua#L60-L68) |
| `SPC gv` / `SPC gV` | Repository / file history. In V, `SPC gv` shows selection history. | [History](lua/plugins/git.lua#L83-L85) |
| `SPC gc` / `SPC gC` / `SPC g2` | Compare revisions / file history over a range / diff two paths in a new tab | [Prompts](lua/plugins/git.lua#L87-L146) |
| `[h` / `]h` / `[H` / `]H` | Previous / next / first / last hunk. Lowercase uses native changes in diff windows. | [Gitsigns](lua/plugins/git.lua#L36-L57) |
| `SPC ghs` / `SPC ghr` | Stage / reset hunk or selection (also V) | [Hunk edits](lua/plugins/git.lua#L59-L60) |
| `SPC ghS` / `SPC ghu` / `SPC ghR` | Stage buffer / undo last hunk stage / reset buffer | [Buffer edits](lua/plugins/git.lua#L61-L63) |
| `SPC ghp` / `SPC ghb` / `SPC ghB` | Inline preview / full line blame / buffer blame | [Inspection](lua/plugins/git.lua#L64-L68) |
| `SPC ghd` / `SPC ghD` / `ih` | Diff against index / previous revision / select hunk (X and O only for `ih`) | [Diff and text object](lua/plugins/git.lua#L69-L74) |
| `q` / `[c` / `]c` / `SPC b` | In a Diffview view, close / previous file / next file / toggle file panel | [View](lua/plugins/git.lua#L201-L227) |
| `q` / `Enter` / `-` | In the file panel, close / open diff / toggle staging | [Panel](lua/plugins/git.lua#L229-L245) |

Resetting hunks or a buffer discards unstaged changes. `SPC ghu` undoes the most recent hunk staging in this buffer during the current session. The pinned Gitsigns release deprecates this operation. Toggling the hunk under the cursor with `SPC ghs` has different semantics.

## Workspaces

See [workspace mappings](lua/config/workspaces.lua#L189-L195). `SPC uWp` opens the workspace picker. Which-key groups these actions under `SPC uW` and the visual controls under `SPC ur`.

| Shortcut | Workspace | What changes |
| --- | --- | --- |
| `<Space>uWs` | Studio | Open the project tree and bring breadcrumbs back. |
| `<Space>uWf` | Focus | Center the current buffer and dim code outside the active scope. |
| `<Space>uWd` | Debug | Open DAP panels and follow the amber execution line in Monokai Pro. |
| `<Space>uWg` | Git | Review changes in Diffview. |
| `<Space>uWm` | Docs | Wrap text at word boundaries and enable Markdown rendering. |
| `<Space>uWr` | Reset | Close workspace panels and restore reading options. |

### Debugging and tests

Build C or C++ with debug symbols. For CMake, use `-DCMAKE_EXPORT_COMPILE_COMMANDS=ON` so clangd can see project flags. Set a breakpoint with `SPC db`, use `SPC dc` to run or continue, then select the executable for a launch. `SPC du` toggles DAP UI. The Debug workspace opens panels without launching a program.

Neotest maps `SPC tr` to the nearest test, `SPC tt` to the file, `SPC ts` to the summary and `SPC td` to debugging the nearest test where supported. Adapters cover Go, Python, Rust, Pest and PHPUnit. Keep project-specific tests in the terminal when there is no adapter.

Helios is a small example project used for these recordings. Six voltage readings go into a C function. CodeLLDB stops just before the first `printf`. The watch panel shows a mean of 42 mV, with a minimum of 18 and a maximum of 76.

[![Neovim paused at line 37 with three evaluated C variables in the watch panel](assets/screens/debug.png)](assets/screens/debug.png)

Open the full-resolution views to compare [Focus on the C loop](assets/screens/focus.png), [TypeScript with vtsls](assets/screens/typescript.png) and [Docs with a Markdown table](assets/screens/docs.png).

### Motion and profiles

[![Removing a printf line in C, putting it back, undoing and redoing the edit, then opening the header in a split](assets/demo/motion.gif)](assets/demo/motion.gif)

[Rice controls](lua/config/rice.lua#L186-L327) apply to the current session. `SPC ua` replaces LazyVim’s animation toggle. `SPC ur` opens the Rice group in Which-key. Use `SPC uR` for redraw.

| Keys | Action |
| --- | --- |
| `SPC ua` / `SPC urM` | Toggle animations / cycle Full → Subtle → Reduced |
| `SPC urp` / `SPC urg` | Switch Full and Lightweight profiles / toggle edit feedback outside Reduced mode |
| `SPC urb` / `SPC urs` / `SPC urr` | Breadcrumbs / scope and indent guides / rainbow delimiters |
| `SPC urc` / `SPC urv` / `SPC urm` | Sticky context / scrollbar / Markdown rendering |
| `SPC urk` / `SPC urd` / `SPC urh` | Color swatches / inline diagnostics / mode highlights |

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

For the isolated install, add `NVIM_APPNAME=nvim-monokai` before the command. Standalone mode uses Monokai Pro. Omarchy mode imports the readable `lua/plugins/theme.lua` symlink at startup. In the standard layout it points to `~/.local/state/omarchy/current/theme/neovim.lua`. Only use this mode with a trusted theme. [Transparency](plugin/after/transparency.lua) clears selected backgrounds in this mode outside Monokai Pro. The terminal’s own opacity and Obsidian Blade desktop styling remain independent. Restart to pick up a changed theme spec. A dangling link is expected on a standalone install. To try a light background in the running editor, use `:colorscheme flexoki-light`. Return with `:colorscheme monokai-pro`.

## Language tools

LazyVim uses `vim.lsp.config` and `vim.lsp.enable` with nvim-lspconfig and mason-lspconfig. LazyVim looks for an LSP root, then a `.git` or `lua` ancestor, then the working directory. Each server has its own rules. Open a representative file and check `:checkhealth vim.lsp` for clients, roots and capabilities. Mason can enable additional installed servers such as ESLint and Emmet unless excluded. Check for overlapping ESLint and Oxc diagnostics in projects with both configurations. Installing a server alone does not confirm attachment.

| Files | Server or integration | Formatting, linting and project tools |
| --- | --- | --- |
| Lua | `lua_ls`, LazyDev | StyLua |
| JavaScript, TypeScript, React, Next.js | `vtsls`, `oxlint` with an Oxc lint config | `oxfmt`. Use local TypeScript and the project's check scripts. |
| Vue, Svelte | `vue_ls`, `svelte`, TypeScript integration | `oxfmt`, project-dependent Oxc diagnostics |
| HTML, CSS, Tailwind | HTML and CSS parsers, `tailwindcss` in matching projects | No dedicated HTML or CSS server in the default extras |
| Python | Pyright and Ruff, `SPC cv` selects an environment | Ruff via LSP, debugpy. Run `python -m unittest` or `python -m pytest` in the chosen environment. |
| Go | `gopls` with semantic tokens, `unusedparams` off | `goimports` then `gofumpt`, `golangci-lint`, Delve. Try `go test ./...`, `go test -race ./...` or `go vet ./...`. |
| Rust, Cargo | Rustaceanvim manages `rust-analyzer`. crates.nvim handles Cargo dependencies. | Toolchain `rustfmt`, CodeLLDB, `cargo check`, `cargo test`, `cargo clippy` |
| C, C++ | `clangd` with clang-tidy checks | clangd formatting, CodeLLDB |
| PHP | PHPActor | `php-cs-fixer` and `phpcs` |
| JSON, JSONC, YAML | `jsonls` and `yamlls` with SchemaStore | `oxfmt` for JSON and JSONC |
| TOML, Prisma | `taplo` and `prismals` | Server formatting where supported |
| Markdown, MDX | Marksman for Markdown, rendered documents, browser preview | Conditional Markdown chain below |
| Bash, sh | `bashls` only when `bash-language-server` is executable | `shfmt`. [Shell rules](lua/plugins/shell.lua) use ShellCheck directly for `sh` only if the server is absent and `shellcheck` exists. |
| Fish | Fish itself | `fish_indent` and Fish linting |
| Dockerfile, Compose | `dockerls` and `docker_compose_language_service` | `hadolint` for Dockerfiles |
| SQL, MySQL, PL/SQL | Dadbod, `SPC D` for DBUI | SQLFluff lint and format. The formatter specifies ANSI dialect. |
| HTTP, REST | Kulala, `SPC Rb` for a scratchpad | Review the target and environment before sending a request. Keep credentials out of Git. |

### LSP and completion

- In attached buffers use `gd`, `gr`, `gI` and `gy` for definition, references, implementation and type definition. Use `K` for hover and `gK` for signatures. `SPC ca` opens code actions, `SPC cr` renames and `SPC ss` picks document symbols. `SPC sS` is the workspace symbol picker when available.
- Inlay hints are enabled except for Vue. `SPC uh` toggles hints. [Tiny Inline Diagnostic](lua/plugins/editor-ux.lua#L102-L128) replaces ordinary virtual text on LSP attach.
- Blink uses LSP, paths, buffer words, native snippets, friendly-snippets, Copilot, Dadbod and Lua-specific LazyDev. In Insert mode use `Ctrl-Space` for completion or docs, `Ctrl-n/p` to move, `Enter` to accept, `Ctrl-y` to select and accept, `Ctrl-e` to cancel and `Ctrl-k` for signatures. `Tab` tries snippet and AI actions before fallback. `Shift-Tab` goes back through snippet fields.
- Command-line completion uses Blink's command-line preset with automatic menus for `:`. Left and Right remain available for editing. Use `:verbose imap <Tab>` or `:verbose cmap <Tab>` to inspect the active mapping.

### What happens on save

LazyVim owns format on save. `SPC uf` toggles it globally and `SPC uF` overrides it for the buffer. `SPC cf` formats the file or Visual selection. Conform has priority over the LSP formatter when an external formatter is available. Its default synchronous timeout is three seconds. Use `:ConformInfo` to see the resolved tools.

Go intentionally runs two steps. Markdown and MDX try `prettier`, then `markdownlint-cli2` when matching diagnostics exist, then `markdown-toc` when a TOC marker exists. The [Markdown override](lua/plugins/markdownlint.lua) clears the normal Markdown nvim-lint list. A project-local `prettier` can work even when it is absent from the shell. `prettierd` alone does not provide that command. For reproducible formatting, use the project's pinned Prettier version and configuration. Check the diff before saving generated content or SQL with dialect-specific syntax.

### Treesitter and large files

The pinned `main` branch uses native highlighting, indentation and fold expressions. LazyVim requests 47 parsers, including TSX, Vue, SQL, GraphQL and HTTP. Parser binaries and query links live under `stdpath("data")/site`. JSONC uses the JSON grammar. Flash provides incremental selection with `Ctrl-Space` and `Backspace` to shrink it. With text-object queries, `[f` and `]f` jump between function starts, `[c` and `]c` between classes, and `[a` and `]a` between parameters. Uppercase targets the ends. Diff windows give change navigation priority.

[Fold setup](lua/config/folding.lua#L73-L106) prefers Treesitter and falls back to indent folds. Folds start open. Above 512 KiB, the local guards skip Dropbar and disable Snacks indent and scrolling. Other work, including LSP processing, may still run.

## Terminal and desktop

| Use | Dependencies and behavior |
| --- | --- |
| Search and Git | `rg` and `fd` for search, `git` for history, optional `lazygit` and `gh` for Lazygit and Octo respectively |
| Project tools | Node.js and npm, Python and pip, Go, Rust or PHP as needed. Mason normally prepends its `bin` directory. Project-local tools and shell version managers can change the final selection. |
| Images and external files | Snacks image previews need compatible terminal graphics and ImageMagick. Kitty supports the graphics protocol. For tmux check `allow-passthrough`. External browser, PDF and file handlers follow desktop settings. |
| Clipboard | For Wayland use `wl-copy` and `wl-paste`. Native X11 providers include `xclip` and `xsel`. The custom provider activates under tmux, SSH or Herdr. |
| tmux | Load vim-tmux-navigator on both sides for pane crossing. Enable RGB support and check extended keys if modified arrows collapse into ordinary arrows. |

`Ctrl-/` focuses the root terminal in Normal mode and can hide it in a Snacks terminal. In a Snacks terminal split, `Ctrl-h/j/k/l` navigate windows. In the float, Snacks passes those keys to the shell. Shell functions are available only when the shell loads them. On the reference Fish setup, `n` opens `nvim .` and `n path` passes the path through. Use bare `nvim` for Orbit.

The [remote clipboard](lua/config/remote_clipboard.lua) can send copies to Wayland and the attached terminal via tmux or OSC 52. Reads use Wayland, a tmux buffer or the last local copy. It never queries the terminal via OSC 52. Use terminal paste for host text when there is no readable clipboard. Review tmux clipboard sharing before copying sensitive text.

### AI assistance

Copilot loads on `BufReadPost` or `:Copilot` and offers candidates through Blink. The local spec disables the sign-in build step. The server may still download on first use. Use `:Copilot auth` only when you intend to sign in. Octo uses separate GitHub CLI authentication via `gh auth login`.

Codex, Antigravity and OpenCode are external shell tools. This configuration has no dedicated launcher, account switcher, MCP configuration or skill routing for them. Use the intended shell wrapper in a terminal. A generic command inherits that shell's routing.

## Plugin inventory

The reference spec resolves 90 plugins. This count describes the merged configuration, not plugins loaded at startup. [lazy-lock.json](lazy-lock.json) also pins [nvim-navic](https://github.com/SmiteshP/nvim-navic) and [mini.hipatterns](https://github.com/nvim-mini/mini.hipatterns), disabled in favor of Dropbar and nvim-highlight-colors. Snacks provides both Explorer and the picker. The [explicit Explorer selection](lua/config/options.lua#L6) and the extras seed both use Snacks. Existing installations keep their own extras file.

<details>
<summary>Plugin sources, pinned commits, roles and loading</summary>

Each row shows one load path and direct dependencies declared in the merged spec. Modules can load earlier through a call to `require`. Colorschemes load on selection. See `:Lazy` for actual load times and [LazyVim's keymaps](https://www.lazyvim.org/keymaps) for inherited bindings.

| Plugin | Pin | Role | Load path | Direct dependencies |
| --- | --- | --- | --- | --- |
| [bamboo.nvim](https://github.com/ribru17/bamboo.nvim) | `1309bc88` | Theme | on demand | – |
| [blink-copilot](https://github.com/fang2hou/blink-copilot) | `7ad8209b` | Copilot source | on demand | – |
| [blink.cmp](https://github.com/saghen/blink.cmp) | `78336bc8` | Completion | InsertEnter | friendly-snippets, blink-copilot, vim-dadbod-completion |
| [bufferline.nvim](https://github.com/akinsho/bufferline.nvim) | `655133c3` | Buffer tabs | VeryLazy | – |
| [catppuccin](https://github.com/catppuccin/nvim) | `edefef77` | Theme | on demand | – |
| [clangd_extensions.nvim](https://github.com/p00f/clangd_extensions.nvim) | `78c2ecd6` | C and C++ extensions | ft c | – |
| [conform.nvim](https://github.com/stevearc/conform.nvim) | `016802de` | Formatting | :ConformInfo | mason.nvim |
| [copilot.lua](https://github.com/zbirenbaum/copilot.lua) | `ba6c1c7e` | AI suggestions | BufReadPost | – |
| [crates.nvim](https://github.com/Saecki/crates.nvim) | `7039bc1d` | Cargo dependencies | BufRead | – |
| [dial.nvim](https://github.com/monaqa/dial.nvim) | `f2634758` | Increment and decrement | key | – |
| [diffview.nvim](https://github.com/sindrets/diffview.nvim) | `4516612f` | Diffs and history | :DiffviewOpen | – |
| [dropbar.nvim](https://github.com/Bekaboo/dropbar.nvim) | `3b82a6fe` | Breadcrumbs | BufReadPost | – |
| [ethereal.nvim](https://github.com/bjarneo/ethereal.nvim) | `a0ec7333` | Theme | on demand | – |
| [everforest](https://github.com/sainnhe/everforest) | `85a86eb6` | Theme | on demand | – |
| [flash.nvim](https://github.com/folke/flash.nvim) | `5f0f270f` | Jump labels | VeryLazy | – |
| [flexoki-neovim](https://github.com/kepano/flexoki-neovim) | `c3e2251e` | Theme | on demand | – |
| [friendly-snippets](https://github.com/rafamadriz/friendly-snippets) | `7a1c9f78` | Snippets | on demand | – |
| [gitsigns.nvim](https://github.com/lewis6991/gitsigns.nvim) | `c0862d38` | Hunks and blame | LazyFile | – |
| [grug-far.nvim](https://github.com/MagicDuck/grug-far.nvim) | `91b7e58b` | Search and replace | :GrugFar | – |
| [gruvbox.nvim](https://github.com/ellisonleao/gruvbox.nvim) | `48262cda` | Theme | on demand | – |
| [hackerman.nvim](https://github.com/bjarneo/hackerman.nvim) | `d7699ce7` | Theme | on demand | – |
| [harpoon](https://github.com/ThePrimeagen/harpoon) | `87b1a350` | File marks | key | – |
| [inc-rename.nvim](https://github.com/smjonas/inc-rename.nvim) | `ddff8bd3` | Rename preview | :IncRename | – |
| [kanagawa.nvim](https://github.com/rebelot/kanagawa.nvim) | `bb85e4bf` | Theme | on demand | – |
| [kulala.nvim](https://github.com/mistweaverco/kulala.nvim) | `de0e6370` | HTTP requests | SessionLoadPost | – |
| [lazy.nvim](https://github.com/folke/lazy.nvim) | `85c7ff37` | Plugin manager | startup | – |
| [lazydev.nvim](https://github.com/folke/lazydev.nvim) | `ff2cbcba` | Lua workspace types | ft lua | – |
| [LazyVim](https://github.com/LazyVim/LazyVim) | `0fa4a847` | Framework | startup | – |
| [lualine.nvim](https://github.com/nvim-lualine/lualine.nvim) | `221ce6b2` | Status line | VeryLazy | – |
| [markdown-preview.nvim](https://github.com/iamcco/markdown-preview.nvim) | `a923f5fc` | Browser preview | :MarkdownPreviewToggle | – |
| [mason-lspconfig.nvim](https://github.com/mason-org/mason-lspconfig.nvim) | `761d376b` | Server management | on demand | – |
| [mason-nvim-dap.nvim](https://github.com/jay-babu/mason-nvim-dap.nvim) | `9a10e096` | Adapter management | :DapInstall | mason.nvim |
| [mason.nvim](https://github.com/mason-org/mason.nvim) | `2a6940af` | Tool installer | :Mason | – |
| [matteblack.nvim](https://github.com/tahayvr/matteblack.nvim) | `a8a039f5` | Theme | on demand | – |
| [mini.ai](https://github.com/nvim-mini/mini.ai) | `813d10a4` | Text objects | VeryLazy | – |
| [mini.animate](https://github.com/nvim-mini/mini.animate) | `e9c962aa` | Motion | LazyFile | – |
| [mini.icons](https://github.com/nvim-mini/mini.icons) | `5d58117d` | Icons | on demand | – |
| [mini.pairs](https://github.com/nvim-mini/mini.pairs) | `e3322618` | Auto-pairing | VeryLazy | – |
| [mini.surround](https://github.com/nvim-mini/mini.surround) | `77f376bd` | Surround edits | key | – |
| [monokai-pro.nvim](https://github.com/loctvl842/monokai-pro.nvim) | `a68e38b8` | Default theme | on demand | – |
| [neogen](https://github.com/danymat/neogen) | `23e7e9f8` | Documentation generation | :Neogen | – |
| [neotest](https://github.com/nvim-neotest/neotest) | `27bf9214` | Test runner | key | nvim-nio, neotest-golang, neotest-pest, neotest-phpunit, neotest-python |
| [neotest-golang](https://github.com/fredrikaverpil/neotest-golang) | `65b2be63` | Go tests | on demand | – |
| [neotest-pest](https://github.com/V13Axel/neotest-pest) | `3388a5f0` | PHP Pest tests | on demand | – |
| [neotest-phpunit](https://github.com/olimorris/neotest-phpunit) | `40e53c42` | PHPUnit tests | on demand | – |
| [neotest-python](https://github.com/nvim-neotest/neotest-python) | `1b56ca4b` | Python tests | on demand | – |
| [noice.nvim](https://github.com/folke/noice.nvim) | `7bfd9424` | Messages and command line | VeryLazy | – |
| [nord.nvim](https://github.com/shaunsingh/nord.nvim) | `80c1e532` | Theme | on demand | – |
| [nui.nvim](https://github.com/MunifTanjim/nui.nvim) | `10fc3618` | UI library | on demand | – |
| [nvim-dap](https://github.com/mfussenegger/nvim-dap) | `cfa2d58f` | Debugger | key | nvim-dap-ui, nvim-dap-virtual-text, mason.nvim, nvim-dap-go, nvim-dap-python |
| [nvim-dap-go](https://github.com/leoluz/nvim-dap-go) | `b4421153` | Go debugging | on demand | – |
| [nvim-dap-python](https://github.com/mfussenegger/nvim-dap-python) | `1808458e` | Python debugging | key | – |
| [nvim-dap-ui](https://github.com/rcarriga/nvim-dap-ui) | `cc9dd33a` | Debug panels | key | nvim-nio |
| [nvim-dap-virtual-text](https://github.com/theHamsta/nvim-dap-virtual-text) | `fbdb48c2` | Inline debug values | on demand | – |
| [nvim-highlight-colors](https://github.com/brenoprata10/nvim-highlight-colors) | `e4c7af02` | Color swatches | BufReadPost | – |
| [nvim-lint](https://github.com/mfussenegger/nvim-lint) | `6bf29b9d` | Linters | LazyFile | mason.nvim |
| [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig) | `4648fd8b` | Server definitions | BufReadPre | mason.nvim, mason-lspconfig.nvim |
| [nvim-nio](https://github.com/nvim-neotest/nvim-nio) | `edcc181a` | Async library | on demand | – |
| [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter) | `52773f0d` | Parsers and queries | LazyFile | – |
| [nvim-treesitter-context](https://github.com/nvim-treesitter/nvim-treesitter-context) | `8decd734` | Sticky context | LazyFile | – |
| [nvim-treesitter-textobjects](https://github.com/nvim-treesitter/nvim-treesitter-textobjects) | `5c7b0263` | Syntax text objects | VeryLazy | – |
| [nvim-ts-autotag](https://github.com/windwp/nvim-ts-autotag) | `d7220b55` | Tag pairs | LazyFile | – |
| [octo.nvim](https://github.com/pwntester/octo.nvim) | `0ddca04c` | GitHub issues and PRs | BufReadCmd | – |
| [onedarkpro.nvim](https://github.com/olimorris/onedarkpro.nvim) | `24c806cb` | Theme | on demand | – |
| [persistence.nvim](https://github.com/folke/persistence.nvim) | `b20b2a78` | Sessions | BufReadPre | – |
| [plenary.nvim](https://github.com/nvim-lua/plenary.nvim) | `74b06c6c` | Lua utilities | on demand | – |
| [rainbow-delimiters.nvim](https://github.com/HiPhish/rainbow-delimiters.nvim) | `65734f76` | Delimiter colors | BufReadPost | – |
| [render-markdown.nvim](https://github.com/MeanderingProgrammer/render-markdown.nvim) | `a67f8261` | Markdown display | ft markdown | – |
| [rose-pine](https://github.com/rose-pine/neovim) | `ff483051` | Theme | on demand | – |
| [rustaceanvim](https://github.com/mrcjkb/rustaceanvim) | `e505aada` | Rust tools and tests | ft rust | – |
| [satellite.nvim](https://github.com/lewis6991/satellite.nvim) | `fc48d8b7` | Scrollbar | BufReadPost | – |
| [SchemaStore.nvim](https://github.com/b0o/SchemaStore.nvim) | `abc95e13` | JSON and YAML schemas | on demand | – |
| [smear-cursor.nvim](https://github.com/sphamba/smear-cursor.nvim) | `f6cb57c3` | Cursor motion | VeryLazy | – |
| [snacks.nvim](https://github.com/folke/snacks.nvim) | `882c996c` | Orbit, Explorer, pickers, terminals | startup | – |
| [tiny-code-action.nvim](https://github.com/rachartier/tiny-code-action.nvim) | `91a9c322` | Action previews | LspAttach | snacks.nvim |
| [tiny-glimmer.nvim](https://github.com/rachartier/tiny-glimmer.nvim) | `b35d4f7b` | Edit highlights | VeryLazy | – |
| [tiny-inline-diagnostic.nvim](https://github.com/rachartier/tiny-inline-diagnostic.nvim) | `02804864` | Inline messages | LspAttach | – |
| [todo-comments.nvim](https://github.com/folke/todo-comments.nvim) | `31e3c38c` | TODO markers | LazyFile | – |
| [tokyonight.nvim](https://github.com/folke/tokyonight.nvim) | `cdc07ac7` | Theme | on demand | – |
| [treewalker.nvim](https://github.com/aaronik/treewalker.nvim) | `ed8c5ec9` | Syntax navigation | :Treewalker | – |
| [trouble.nvim](https://github.com/folke/trouble.nvim) | `bd67efe4` | Diagnostics list | :Trouble | – |
| [ts-comments.nvim](https://github.com/folke/ts-comments.nvim) | `a59d6092` | Comment syntax | VeryLazy | – |
| [venv-selector.nvim](https://github.com/linux-cultist/venv-selector.nvim) | `cc4bb397` | Python environments | ft python | – |
| [vim-dadbod](https://github.com/tpope/vim-dadbod) | `6d1d41da` | Database queries | :DB | – |
| [vim-dadbod-completion](https://github.com/kristijanhusak/vim-dadbod-completion) | `8c65c6b0` | SQL completion | ft sql | vim-dadbod |
| [vim-dadbod-ui](https://github.com/kristijanhusak/vim-dadbod-ui) | `afd07819` | Database panel | :DBUI | vim-dadbod |
| [vim-tmux-navigator](https://github.com/christoomey/vim-tmux-navigator) | `fb217852` | Pane navigation | :TmuxNavigateLeft | – |
| [visual-whitespace.nvim](https://github.com/mcauley-penney/visual-whitespace.nvim) | `d1f8889d` | Selection whitespace | ModeChanged | – |
| [which-key.nvim](https://github.com/folke/which-key.nvim) | `3aab2147` | Key hints | VeryLazy | – |
| [yanky.nvim](https://github.com/gbprod/yanky.nvim) | `edcbe0f6` | Yank history | LazyFile | – |

</details>

## Troubleshooting

- **A shortcut does something else.** Check `:verbose nmap <Space>cA` or `:verbose nmap <Space>gS` in the affected buffer. For an intercepted key check the compositor first, then the terminal and tmux. On the reference Hyprland setup, global `Ctrl-O` switches audio output before Neovim can jump back. Use `:jumps` to inspect the list. Hyprland and tmux also share some `Ctrl-Alt-Arrow` bindings. Resolve these in the desktop configuration.
- **A tool is missing.** Compare `:echo exepath('clangd')` with the shell path, then check `:Mason`. Check the project root, interpreter and local dependencies before changing global settings. A language server does not install `tsc` or pytest.
- **The UI looks different.** Check `:echo g:colors_name`, the app name and the active extras. Verify Nerd Font selection if icons are missing. Use the Lightweight profile to narrow down rendering problems.
- **Startup differs by directory.** Inspect trusted project settings. lazy.nvim can read a project `.lazy.lua` after a trust decision. Review the code before granting trust.

## Updates and recovery

Save local work and inspect `git status` before a fast-forward update. Review changes to the lockfile and the extras seed. Run `:Lazy restore` to restore plugin revisions and restart. Check parser compatibility separately after changing Treesitter. Mason tools and language runtimes have their own versions.

For rollback, restore the saved configuration together with its lockfile and matching local extras, then repeat `:Lazy restore`. The historical V2 baseline is `430dcb1`.

## Credits and license

Built on LazyVim and its starter, with clipboard and theme integration adapted from Omarchy. See the [Apache-2.0 license](LICENSE) and [third-party notices](THIRD_PARTY_NOTICES.md).
