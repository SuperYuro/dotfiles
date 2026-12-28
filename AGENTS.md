# Agent guide

## Repository overview

This is a declarative NixOS and Home Manager configuration for the `hinotori`
host (`x86_64-linux`) and user `yuro`. It is not a conventional application
repository: there is no Makefile, package manifest, development server, CI
workflow, or automated repository test suite.

`flake.nix` is the entry point and `flake.lock` contains the authoritative input
pins. The current desktop is **labwc + ly**; older niri/regreet instructions in
`MIGRATION.md` are historical. The NixOS configuration enables the `nix-command`
and `flakes` experimental features.

## Commands

Run commands from the repository root.

```bash
# Update all flake inputs intentionally; review flake.lock afterward.
nix flake update

# Evaluate one part of the system configuration without building it.
nix eval .#nixosConfigurations.hinotori.config.fileSystems

# Build only the NixVim wrapper/package for a focused editor change.
nix build --no-link '.#nixosConfigurations.hinotori.config.home-manager.users.yuro.programs.nixvim.build.package'

# Check the complete configuration without activating it.
sudo nixos-rebuild dry-build --flake .#hinotori

# Activate the complete configuration, after the safety checks below.
sudo nixos-rebuild switch --flake .#hinotori
```

After a switch, start a new login session for graphical/session changes (or use
`exec zsh` for shell-only changes). fcitx5 also requires a session
restart/logout-login. There is no app server to start; `nvim`, `emacs`, `zsh`,
and `fish` are user applications managed by Home Manager.

### Tests and focused validation

There is no `test` script, test runner, or single-test command for this
repository. `home/nixvim/test.nix` configures Neotest for editor use; it does not
provide tests for the dotfiles themselves. In Neovim, `<F6>` runs the current
file through Neotest, but only for projects using the configured Go/.NET
adapters.

For a focused configuration change, evaluate or build the relevant attribute,
as in the `nix eval` and NixVim `nix build` commands above. For generated NixVim
initialization, follow the complete headless `initSource` procedure in
`MIGRATION.md` under “検証方法 (switch 前)”; do not substitute the live
`~/.config/nvim` directory. The post-switch checklist in `MIGRATION.md` is the
manual session validation.

If hardware detection needs regenerating, the repository specifies:

```bash
sudo nixos-generate-config --no-filesystems
```

Copy the resulting hardware configuration into `hosts/nixos/` as described in
`hosts/nixos/configuration.nix`. Do not add filesystem definitions to that
generated file; disko supplies them.

## Architecture

The main composition is:

```text
flake.nix
└── nixosConfigurations.hinotori
    ├── hosts/nixos/configuration.nix
    │   ├── hardware-configuration.nix  (generated hardware details)
    │   ├── disko.nix                   (disk and btrfs subvolumes)
    │   └── impermanence.nix            (persistent state/root reset)
    ├── home-manager.nixosModules.home-manager
    │   └── home/home.nix
    │       ├── packages.nix
    │       ├── programs/*.nix          (user applications)
    │       ├── files/                  (raw configuration files)
    │       └── scripts/                (installed helper executables)
    └── nixvim.homeModules.nixvim
        └── home/programs/nixvim.nix -> home/nixvim/*.nix
```

- **NixOS scope:** system packages, labwc/ly, input method, Docker,
  PostgreSQL, Ollama, the user account, and system services live under
  `hosts/nixos/`.
- **Home Manager scope:** user programs, packages, XDG files, and session user
  services live under `home/`. Raw files are linked with `xdg.configFile` or
  `xdg.dataFile`; helpers in `home/scripts/` are installed as executable files
  under `~/.local/bin` by `home.file`.
- **Session interaction:** labwc starts `graphical-session.target`. Waybar,
  mako, cliphist, swayidle, and tray helpers are attached to that target, so
  changing one without the others can leave services inactive or exiting.
- **Input pins/overlays:** Home Manager uses the global NixOS `pkgs`. The Pi
  overlay is also global, while the global overlay takes only
  `llama-cpp-rocm` and `ollama-rocm` from `nixpkgs-unstable`. NixVim
  deliberately keeps its own pinned nixpkgs; do not “fix” that separation by
  making all inputs follow one revision.
- **Data layout:** disko subvolumes back `/`, `/home`, `/nix`, `/var/log`,
  Docker, PostgreSQL, Ollama, and `/persistent`. Service `after` ordering and
  persistence declarations depend on those mount points staying aligned.

## Code conventions

- Nix modules use function arguments such as `{ config, pkgs, ... }:` and
  explicit `imports` lists. Follow the surrounding module’s scope: files in
  `home/programs/` use Home Manager options, while files imported by
  `home/programs/nixvim.nix` use NixVim options without adding another
  `programs.nixvim` prefix.
- The repository’s existing modules and raw configuration files are the
  authoritative style examples. There is no separately configured formatter or
  linter. Match the existing two-space Nix indentation, semicolons, nested
  attribute sets, and Japanese/English comments.
- A representative module looks like:

  ```nix
  { pkgs, ... }:
  {
    home.packages = with pkgs; [
      ripgrep
      fd
    ];
  }
  ```

- NixVim uses `opts` (not NixOS’s `options`), `plugins.lsp.servers.*`, and
  `options.desc` for keymap descriptions. Use `lib.nixvim.mkRaw` or
  `extraConfigLuaPre`/`extraConfigLuaPost` only where the declarative module
  cannot express the behavior. In Nix indented strings, shell interpolation
  must be escaped as `''${...}`.
- Keep raw TOML/XML/CSS/Elisp files in `home/files/` and reference them from
  modules rather than editing generated files under `~/.config`.
- Shell helpers use Bash with strict error handling (`set -euo pipefail` in the
  screenshot/clipboard/power helpers), quoted variables, and explicit usage
  errors. Install new helpers through `home.file` with `executable = true`.

## Gotchas and safety

- **Do not treat a rebuild as a formatting test.** `hosts/nixos/disko.nix`
  contains a hard-coded NVMe `/dev/disk/by-id/...` path. `destroy,format,mount`
  erases the disk, including `/home` and service data. Verify the device with
  `lsblk -d -o NAME,MODEL,SIZE,ID` and follow the live-USB procedure in
  `MIGRATION.md`; ordinary `nixos-rebuild switch` does not reformat an already
  mounted disk. The migration notes warn against switching an ext4 system to
  this btrfs configuration.
- **Impermanence is staged.** `wipe-root.enable` is currently `false`. Enabling
  it resets `/` on boot and preserves only declared state under `/persistent`
  plus the independent data subvolumes. Follow the staged verification in
  `MIGRATION.md`; the kernel argument `impermanence=off` skips the wipe for
  emergency booting.
- **Protect the password bootstrap.** The account reads
  `/persistent/etc/yuro-pass-hash` at activation. That file must be a
  root-owned `0600` hash file; if it is missing, the user can be locked out.
  `initialPassword` is only a bootstrap fallback and should be removed after
  the hash file is in place. Never commit a plaintext password or password
  hash.
- **Current session names matter.** Use labwc’s NixOS module and raw Home
  Manager files, Waybar’s `wlr/*` modules, and `graphical-session.target`.
  fcitx5 is started through XDG autostart; do not add a duplicate manual user
  service. `wlopm` needs an output name, so use the `monitor-power` helper for
  all outputs. labwc `Execute` does not invoke a shell and expands only `~`
  (not `$HOME`); helper commands use the tilde form `~/.local/bin/...`.
- **NixVim has intentional exceptions.** Its input has a separate nixpkgs pin,
  and the two unfree plugins are explicitly allowed in
  `home/programs/nixvim.nix`. LSP servers and formatters come from nixpkgs
  rather than Mason/runtime downloads; rust-analyzer expects cargo/rustc from
  the user’s PATH (mise).
- **State versions are fixed.** Keep `home.stateVersion` and
  `system.stateVersion` at `26.11` unless doing an explicit migration.
- **Home Manager backups:** `home.backupFileExtension = "bak"` handles file
  collisions. The old symlink cleanup in `MIGRATION.md` is only for migrating
  from the former Makefile/symlink setup, not routine maintenance.
