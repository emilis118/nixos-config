# nixos-config

NixOS + home-manager flake for seven machines, all x86_64. Four of them are
mine and run X11 + i3; `desktop` is Ieva's, `laptop` is Dad's and
`daq-laptop` is the lab's, and those run Plasma on Wayland.

| host          | hostname     | what it is                                    |
| ------------- | ------------ | --------------------------------------------- |
| `desktop`     | `desktop`    | Ieva's NVIDIA gaming desktop, KDE, autologin (Chrome, Steam, Spotify, OnlyOffice) |
| `amd-desktop` | `amd-desktop`| NVIDIA gaming desktop (Steam, CS2, blocky DNS), on a Ryzen 9 3900X + GTX 1070; its failing core 10 (CPUs 10+22) is taken offline at boot |
| `laptop`      | `tetis-laptop`| Dad's laptop (i5-8250U), KDE, Firefox + OnlyOffice, admin over Tailscale |
| `personal-laptop` | `personal-laptop` | my personal laptop, same setup `laptop` had before it became Dad's |
| `work_pc`     | `pcte276928` | CERN desktop, two monitors, `/mnt/lab` sshfs  |
| `work_laptop` | `lapte277203`| CERN laptop, fingerprint reader, `/mnt/lab`   |
| `daq-laptop`  | `lapte234119`| cryo lab DAQ laptop, KDE, shared, reachable remotely |

## Rebuilding

```sh
# with nh (installed by features/cli), from anywhere
nh os switch ~/00_projects/nixos-config -H <host>

# or plain nixos-rebuild, from the repo root
sudo nixos-rebuild switch --flake .#<host>
```

Check a change without applying it:

```sh
nix flake check          # evaluates every host + checks formatting (builds nothing big)
nix fmt                  # alejandra over the tree (nix fmt -- --check . only reports)
sudo nixos-rebuild build --flake .#<host>
```

## Layout

```
flake.nix                     inputs, overlays, mkHost (one line per host)
hosts/
  <host>/configuration.nix    only what is unique to that machine
  <host>/hardware-configuration.nix
  shared/global/              imported by every host (boot, nix, locale, fonts, zsh)
  shared/optional/            opt-in per host (i3, kde, nvidia, steam, razer,
                              blocky, laptop, cern-lab, remote-access, tailscale)
  shared/users/<user>/        the accounts (emilis everywhere, ieva on desktop,
                              tetis on laptop, cryolab on daq-laptop)
home-manager/
  <host>.nix                  per-host home profile: a role + what sets the host apart
  <host>-<user>.nix           second profile on a host that isn't only mine
  roles/                      personal.nix / work.nix — the shared feature set of
                              each kind of machine, on top of global/
  global/                     imported by every profile
  features/                   one file per program/feature (features/laptop.nix is
                              the battery/backlight/brightness-key toggles)
  features/cli/               shell-side features (zsh, neovim, tmux, git, ...)
dotfiles/
  .zshrc .tmux.conf           read into the nix config with builtins.readFile
  rofi/ wallpaper/            assets referenced from the nix store
```

Anything under `hosts/shared/optional/` or `home-manager/features/` is opt-in:
a host gets it by importing it. The desktop session is one of these choices —
every host imports exactly one of `optional/i3.nix` (which brings thunar) or
`optional/kde.nix`, since both set `services.displayManager.defaultSession`. Cross-cutting toggles use options instead of
imports, so a profile reads as a list of switches:

- `i3Profile.{personal,work,laptopKeys}` — workspace names, window
  assignments and extra keybindings (`home-manager/features/i3-profile.nix`)
- `polybarModules.{gpu,battery,backlight,lhc,marketplace,vpn,dnd}` — which
  polybar modules a host shows (`home-manager/features/polybar.nix`)
- `rofiModes.{remote,passwords}` — extra rofi tabs (`home-manager/features/rofi.nix`)
- `secrets.enable` / `secrets.sshKeys` — sops-nix (`hosts/shared/global/secrets.nix`).
  `sshKeys` defaults to every key in `secrets/common.yaml`, and
  `home-manager/features/cli/ssh.nix` turns that list into the `~/.ssh/config`
  blocks (`lab`, `github.com`, `gitlab.cern.ch`) that say which key goes where
- `nordvpn.enable` + `favourites` (and the `endpoint`/`publicKey` fallback) —
  WireGuard VPN (`hosts/shared/global/nordvpn.nix`)

## Secrets

Encrypted with [sops-nix](https://github.com/Mic92/sops-nix) into
`secrets/*.yaml`, which are committed; the age keys that open them are not.
`.sops.yaml` holds one slot for the admin key and one per machine.

- `secrets/common.yaml` — ssh private keys, the NordLynx key. Read by NixOS at
  activation on every host.
- `secrets/passwords.yaml` — the password store behind `pw` and the rofi **pw**
  tab. Admin key only; no machine can read it.

Bootstrapping needs key material that can't be committed — the checklist for
that is in `SOPS-SETUP.md` (gitignored).

## VPN

NordVPN over plain WireGuard (NordLynx), no Nord client. `vpn up|down|toggle|
status`, the shield in polybar (left-click toggles, right-click opens the menu),
or the launcher. Off at boot unless `nordvpn.autoStart = true`.

The server is picked at runtime, so changing it never needs a rebuild:

- `vpn up France` / `vpn up Paris` / `vpn up fr1178` — a country, a city or one
  named server. `vpn fastest` takes the fastest anywhere, `vpn list [where]`
  shows what's on offer with each server's load
- the rofi menu does the same with `nordvpn.favourites` as one-click entries,
  a country → city → server drill-down, and a live server list
- the pick lives in `/var/lib/nordlynx/current` and survives reboots; wg-quick's
  postUp points the interface at it, `vpn default` forgets it again

`vpn up` also checks with Nord that traffic is really going through the tunnel,
and picks a fresh server in the same country if it isn't — which is what a
"connected" tunnel that gets nowhere means: Nord retired the server. The
`nordvpn.endpoint`/`publicKey` pair in the config is only the fallback used
before anything is picked; `nordvpn-pick [where]` prints a current one for it.

## Clipboard

X11 gives you two selections and no history. `clipmenud` records every copy
(`clipboard.maxClips`, default 400, cleared on reboot):

- **mod+p** or `clip` — history in its own rofi window
- rofi **clip** tab — the same list inside the launcher; picking an entry
  restores it to *both* PRIMARY and CLIPBOARD, which also un-desyncs them

Alacritty copies on selection (`save_to_clipboard`), so the terminal needs no
copy keystroke — that's the habit that makes Ctrl+Shift+C open Firefox's
inspector. Ctrl+Shift+C/V still work, as do Ctrl+Insert/Shift+Insert. In
Firefox, plain **Ctrl+C** copies; flip `disableDevtools` in
`home-manager/features/firefox.nix` if you'd rather lose devtools than have
the inspector pop up.

`pw` pauses clipmenud around its copy, so passwords never reach the history.

## Cheat sheets

**mod+/** (or the rofi **cheat** tab, or `cheat` in a terminal). Curated
entries live in `home-manager/features/cheatsheet/data.nix` — shell operators
and redirection, parameter expansion, tests, vim, this neovim config's own
keymaps, zsh, nix, tmux, i3, and the commands this repo adds. Picking a row
copies its example.

Your own entries go in `~/.local/share/cheatsheet/mine.tsv`, outside the nix
store, so they need no rebuild: `cheat add "syntax" "what it does"`,
`cheat edit`, or the *add an entry of your own* row at the bottom of the rofi
tab.

## Do not disturb

`dnd toggle`, **mod+shift+n**, or the bell in polybar: pauses dunst, blocks
blocky's `social` group where blocky runs, and stops the marketplace poller.
Clears itself at login.

## Neovim

`nvim` is built with [nixvim](https://github.com/nix-community/nixvim) in
`home-manager/features/cli/neovim.nix` — plugins, LSP and keymaps are all in
that file, there is no lua to keep in sync outside the flake.

## laptop

Dad's machine, formerly my personal laptop; it stays at his home. `tetis` is
his account: autologin into Plasma made to look like Windows, with no lock
screen (`home-manager/laptop-tetis.nix`), Firefox (uBlock Origin
force-installed, also the PDF viewer) and OnlyOffice and not much else. My
account is admin only, shell profile, and hidden from the login screen. The
host carries no sops secrets and isn't a recipient in `.sops.yaml`.

Reaching it (`hosts/laptop/configuration.nix`, `hosts/shared/optional/tailscale.nix`):

- **Tailscale** — on both ends (the laptop and amd-desktop), so it gets
  through his router with nothing set up on it. Join each machine with
  `sudo tailscale up --accept-dns=false`, and *disable key expiry* for the
  laptop in the Tailscale admin console, or it falls off the tailnet after
  180 days. With DNS left alone, peers are reached by address
  (`tailscale ip -4 tetis-laptop`), which the `tetis` ssh alias looks up on
  its own.
- **ssh** — `ssh tetis`. Only on the tailscale interface, only as `emilis`,
  with the `ssh/tetis_laptop` key from `secrets/common.yaml` (installed on my
  machines like the other keys). Key-only once its public half is in
  `adminKeys` at the top of the host file; until then it takes my account
  password. Making the key:

  ```sh
  d=$(mktemp -d -p "$XDG_RUNTIME_DIR")    # tmpfs, never touches the disk
  ssh-keygen -t ed25519 -N "" -C "emilis -> tetis-laptop" -f "$d/tetis_laptop"
  sops set secrets/common.yaml '["ssh"]["tetis_laptop"]' \
    "$(python3 -c 'import json,sys; print(json.dumps(sys.stdin.read()))' < "$d/tetis_laptop")"
  cat "$d/tetis_laptop.pub"               # -> adminKeys
  rm -rf "$d"
  ```

  Do it before rebuilding anything: once `tetis_laptop` is in
  `secrets.sshKeys`, sops-nix fails the build of every host with secrets
  until the key exists in the file.
- **rebuilding** — from my own machine, which builds much faster than the
  laptop and needs no repo checkout there:

  ```sh
  nixos-rebuild switch --flake .#laptop --target-host tetis --sudo --ask-sudo-password
  ```

## personal-laptop

My laptop, set up the way `laptop` was before it went to Dad. Two things can
only be done on the machine:

1. **hardware** — the committed `hardware-configuration.nix` is a placeholder.
   From the installer, with the partitions (including swap, for hibernation)
   mounted under `/mnt`:

   ```sh
   nixos-generate-config --root /mnt --show-hardware-config \
     > hosts/personal-laptop/hardware-configuration.nix
   ```

2. **secrets** — off at first, and the VPN with them. After the first boot:

   ```sh
   # on the laptop: make its key, print the public half
   sudo mkdir -p /var/lib/sops-nix
   sudo nix shell nixpkgs#age -c age-keygen -o /var/lib/sops-nix/key.txt
   # where the admin key lives, once the public half is in .sops.yaml (a
   # `&personal-laptop` key, and `*personal-laptop` under common.yaml)
   sops updatekeys secrets/common.yaml
   ```

   Then set `secrets.enable = true` in `hosts/personal-laptop/configuration.nix`
   and rebuild.

## daq-laptop

The one machine here that other people use. `cryolab` is the lab's shared
account — autologin into Plasma at boot, so the laptop comes back by itself
after a power cut; my account is only there to administer it. The lid switch
and every sleep target are disabled: it is supposed to keep running with the
lid shut.

Reaching it (`hosts/shared/optional/remote-access.nix`):

- **ssh** — `ssh cryolab@lapte234119.local`. Passwords are accepted, because
  not everyone who needs it will have put a key on it first. mdns (avahi) is
  what makes the `.local` name work.
- **RDP** — port 3389 is open, but KRDP itself is per-user: on the machine,
  *System Settings → Remote Desktop*, switch it on and set a password there.
  Then connect with remmina (`home-manager/features/remote.nix`) or any other
  RDP client. This is why the host runs the Wayland session — KRDP does not
  work under X11.

There is no DAQ software in the config yet; when there is, it belongs in its
own `hosts/shared/optional/` module.

## Adding a host

1. `hosts/<name>/configuration.nix` + `hardware-configuration.nix`
2. `home-manager/<name>.nix` — import `roles/personal.nix` or `roles/work.nix`
   (plus `features/laptop.nix` on a laptop) and add only what differs
3. add `<name> = {};` to the `hosts` attrset in `flake.nix` — or
   `<name> = {extraHomeUsers = ["someone"];};` if the machine has other
   users, which then need `hosts/shared/users/someone/` and
   `home-manager/<name>-someone.nix`
