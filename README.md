# Neovim Config V2

My personal [LazyVim](https://github.com/LazyVim/LazyVim) setup. It uses deep-dark Monokai Pro, the original LazyVim dashboard artwork, and Snacks for Explorer, Picker, and terminals. Running `nvim .` opens the dashboard beside Explorer.

## Install

Use Neovim 0.12+, Git, ripgrep, fd, and a true-color terminal. A Nerd Font is recommended for icons. Treesitter parser installations need Tree-sitter CLI 0.26.1+ and a C compiler.

Back up any existing config before cloning.

```sh
git clone https://github.com/Adibayuluthfiansyah/nvim-config.git "${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
nvim
```

Lazy.nvim installs plugins from the lockfile. Use `:Lazy restore` to restore those revisions. The first launch seeds local extras from `lazyvim.defaults.json`. Use `:LazyExtras` to customize them and `:Mason` to review language tools.

The defaults include Blink completion, Conform formatting, Neotest, and DAP, with language extras for Rust, Python, Go, C/C++, JavaScript, TypeScript, Lua, shell, JSON, YAML, TOML, and Markdown. Some Mason tools need a language runtime or package manager. Octo uses GitHub CLI authentication, Copilot requires its own sign-in, and Kulala requires a Kulala Core license token to send requests.

## Shortcuts

Space is the leader. The dashboard shows its own shortcuts.

| Keys | Action |
| --- | --- |
| `<leader>e` | Explorer |
| `<leader>ff` / `<leader>sg` | Find files / search text |
| `[b` / `]b` / `<leader>bd` | Previous / next / close buffer |
| `<leader>gd` / `<leader>gH` | Diffview / Git hunks |
| `<leader>ft` / `<leader>fT` / `<leader>fS` | Project split / current-directory split / floating terminal |
| `<leader>ua` | Toggle cursor trails, smooth scrolling, and split animations |

Smear Cursor draws the green trail, Snacks handles scrolling and indent scope, and Mini Animate handles split transitions. Start with `NVIM_REDUCED_MOTION=1 nvim` to disable motion.

## Omarchy and troubleshooting

`NVIM_THEME=omarchy nvim` follows the theme linked from `lua/plugins/theme.lua`. Restart Neovim after changing the desktop theme. A missing theme target falls back to Monokai Pro.

Use `:checkhealth` for setup issues. If the diff query reports a missing `change` node, rebuild that parser with `:TSUpdate diff`. If Snacks health fails while reading `fd --version`, retry from a shell with quiet startup output.

## Credits

Based on [LazyVim](https://github.com/LazyVim/LazyVim) and its [starter](https://github.com/LazyVim/starter), including the original dashboard artwork. Theme inspiration comes from [Sampsn's config](https://github.com/sampsn/nvim) and [Monokai Pro](https://github.com/loctvl842/monokai-pro.nvim). Theme linkage and remote clipboard support come from [Omarchy](https://github.com/omacom/omarchy-pkgs/tree/master/pkgbuilds/omarchy-nvim).

[Apache-2.0](LICENSE) · [Third-party notices](THIRD_PARTY_NOTICES.md)
