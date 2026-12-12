# Profile Configuration

Personal shell, terminal, editor, and command-line tooling for macOS and Linux.
The configuration follows XDG paths, uses Zsh as the interactive shell, and is
bootstrapped from declarative JSON manifests.

The story behind it, on my blog:
[My zsh profile is ridiculously overbuilt](https://danielwhicker.com/2026/09/zsh-profile-overbuilt/).

## Highlights

- **Prompt:** Starship with Catppuccin Mocha styling, Git context, runtime
  indicators, and a distinct SSH hostname segment.
- **Terminal:** iTerm2 shell integration, gated on `TERM_PROGRAM` so other
  terminals skip the probe. Ghostty configuration is retained, including
  automatic remote `xterm-ghostty` terminfo installation.
- **Repo utilities:** the `repo-*` family of one-line multi-repo dashboards
  (`repo-status`, `repo-actions`, `repo-fetch`, `repo-pull`, `repo-branches`),
  `mdopen` markdown rendering via pandoc, and `git-remote-toggle` for
  switching origins between SSH and HTTPS.
- **Completion:** Native Zsh completions, Carapace fallback coverage, Bash
  completion compatibility, and fzf-tab.
- **History and navigation:** Atuin, Zoxide, fzf, fd, and ripgrep.
- **Disk:** `dfx` aliased over `df`, which reports true per-volume APFS usage
  on macOS where `statfs(2)` reports container-wide figures for every volume,
  plus gdu for interactive usage analysis.
- **Editors:** Vim and Neovim configurations. Neovim includes Catppuccin,
  lualine, Gitsigns, fzf-lua, LSP support, Blink completion, and Conform
  formatting.
- **Containers and Kubernetes:** Docker, lazydocker, kubectl, kubecolor, k9s,
  Helm, Helmfile, kubectx, kubens, and optional Tanzu/Carvel tools.
- **Security:** 1Password CLI integration, Gitleaks, Trivy, Grype, Vault, and
  Smallstep CLI support.

## Requirements

- Git
- Python 3.8 or newer
- Zsh
- A Nerd Font for prompt and editor icons

Homebrew is optional. On macOS, the tool installer prefers available Homebrew
formulae; otherwise it downloads public release binaries.

## Installation

Clone the repository and run the profile bootstrap:

```sh
git clone https://github.com/dewab-org/profile.git ~/.profile.d
cd ~/.profile.d
python3 setup.py
```

`setup.py` reads `manifest.json` and:

- creates required XDG directories;
- links tracked configuration into `$HOME` and `$XDG_CONFIG_HOME`;
- copies files that should not be linked;
- clones or updates Zsh and Neovim plugins;
- honors pinned plugin branches, such as Blink's stable `v1` branch.

Useful options:

```sh
python3 setup.py --dry-run
python3 setup.py --force
python3 setup.py --debug
python3 setup.py --override-home /alternate/home
```

`--force` replaces existing link targets. For copied files, the existing file
is preserved with an `.orig` suffix.

## Command-Line Tool Installer

`tools/install.py` installs current release binaries into `~/.local/bin`.
It supports macOS and Linux on AMD64 and ARM64.

```sh
tools/install.py
tools/install.py --groups
tools/install.py +k8s
tools/install.py +k8s +tanzu
tools/install.py +all
tools/install.py +all -tanzu
tools/install.py -k8s
tools/install.py --list
tools/install.py --only fzf bat atuin
tools/install.py --prefer-binary
tools/install.py --no-brew
tools/install.py --dest ~/bin
```

Tools are organized into manifest groups. Only `general` installs by default;
`+NAME` selects a group (and any `+` makes the selection explicit, so
`+k8s +tanzu` installs only those two), `+all` selects every group, while
`-NAME` deselects a group **and removes its installed binaries and man
pages**. Removal only touches tools
this installer recorded in its state file. See `tools/README.md` for details.

GitHub release metadata and assets are public and are fetched anonymously; the
installer does not use `GITHUB_TOKEN` or the GitHub CLI.

The manifest groups are:

- **general** (default): Starship, Carapace, Atuin, Zoxide, Direnv, ASSH, fzf,
  ripgrep, fd, eza, bat, vivid, glow, tldr, jless, fx, xh, gdu, dfx, jq, and yq
- **git** (opt-in): gh, delta, lazygit, and Gitleaks
- **docker** (opt-in): lazydocker and the docker-compose CLI plugin (skipped
  when Docker Desktop manages it)
- **k8s** (opt-in): kubectl, kubecolor, k9s, Helm, Helmfile, kubectx, kubens,
  and switcher
- **security** (opt-in): Smallstep CLI
- **tanzu** (opt-in): Tanzu CLI, Velero, Cluster API, and the Carvel tools
  (ytt, imgpkg, kbld, kapp, kwt, kctrl, vendir)

## Repository Layout

```text
.
├── config/                    Tracked application configuration
│   ├── ghostty/               Ghostty terminal configuration
│   ├── git/                   Git configuration
│   ├── nvim/                  Neovim Lua configuration
│   ├── vim/                   Vim configuration
│   └── zsh/
│       ├── .zshenv            XDG and non-interactive environment setup
│       ├── .zshrc             Interactive shell initialization
│       └── zshrc.d/
│           ├── applications/  Conditional application integrations
│           ├── functions/     Autoloaded Zsh functions
│           ├── global/        Prompt and shared configuration
│           ├── hosts/         Host-specific configuration
│           └── platform/      OS-specific configuration
├── bin/                       First-party scripts linked into ~/.local/bin
│   ├── repo-status            One-line git status for repos under CWD (-r recursive)
│   ├── repo-actions           Latest GitHub Actions status per repo (--legend)
│   ├── repo-fetch             Parallel git fetch across repos (-j concurrency)
│   ├── repo-pull              Fast-forward clean, behind-only repos; skip the rest
│   ├── repo-branches          Branch audit: gone upstreams, local-only (--prune-gone)
│   └── repo-lib               Shared plumbing sourced by the repo-* scripts
├── manifest.json              Dotfile and plugin bootstrap manifest
├── setup.py                   Profile bootstrap
└── tools/
    ├── README.md              Installer and manifest reference
    ├── install.py             Release binary installer
    └── manifest.json          Grouped tool manifest
```

## Zsh

Application files guard themselves with helpers such as `is-executable`, so
the same profile can run on systems with different tool sets.

`zz-selections.zshrc` applies preferences after application integrations load.
For example, command history uses Atuin when available and falls back to fzf's
history widget otherwise.

Completion files generated by commands are cached under
`$XDG_CACHE_HOME/zsh/completions`. The `command-completion` helper refreshes
them periodically, writes them atomically, and compiles larger definitions.
Rich native completers are preferred; Carapace fills remaining coverage. Tools
that ship no completion generator and have no Carapace spec (e.g. Claude Code)
vendor a static completer under `config/zsh/completions/` instead.

Atuin provides Catppuccin-themed, framed interactive history search capped at
10 terminal lines, while Zoxide replaces `cd` with ranked directory navigation.
fzf supplies file, history, and completion interfaces. fx uses its closest
purple built-in theme because it does not expose custom Catppuccin themes; xh
uses its dark `monokai` output style because its supported styles are fixed.

To add an application integration:

```zsh
is-executable example || return

export EXAMPLE_CONFIG="${XDG_CONFIG_HOME}/example/config"
alias ex="example"
```

Save it as `config/zsh/zshrc.d/applications/example.zshrc`.

## Neovim

Neovim plugins use its native `pack/*/start` layout and are installed by
`setup.py`; Neovim does not download plugins during startup.

Configured capabilities include:

- Catppuccin Mocha colors
- colorful lualine status line
- Git signs and status
- fzf-lua file, buffer, Git, help, and grep pickers
- Blink LSP, path, snippet, and buffer completion
- native Neovim LSP configurations for installed language servers
- Conform formatting and format-on-save

Language servers are enabled only when their executables are available.
Configured formatters include Ruff, Prettier, Terraform, and jq.

## Remote Hosts

When Ghostty is the terminal, its `ssh-terminfo` shell integration installs
the `xterm-ghostty` terminfo entry on SSH hosts when needed. This preserves
Backspace, cursor keys, colors, and other terminal capabilities.

The Starship hostname segment changes color during SSH sessions to make remote
shells visually distinct.

## Validation

Install the pre-commit hooks:

```sh
pre-commit install
```

Run all repository checks:

```sh
pre-commit run --all-files
```

The checks cover whitespace, JSON, YAML, Markdown, Python formatting and lint,
ShellCheck, secrets, spelling, merge conflicts, and file safety.

Additional useful checks:

```sh
zsh -n config/zsh/.zshrc config/zsh/zshrc.d/**/*.zshrc
python3 setup.py --dry-run
tools/install.py --list
nvim --headless '+checkhealth' +qa
```

## License

Private configuration.
