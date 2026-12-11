
## Layout
```
.
├── dock               # MacOS dock configuration
├── casks.nix          # List of homebrew casks
├── default.nix        # Defines module, system-level config
├── files.nix          # Non-Nix, static configuration files (now immutable!)
├── home-manager.nix   # Defines user programs
├── packages.nix       # List of packages to install for MacOS
```

## OmniWM and Karabiner

- `../shared/config/karabiner/karabiner.edn` is the Goku source. Home Manager
  compiles it after linking the configuration, so rebuilding keeps the Hyper
  mapping rather than replacing it with the old AeroSpace-only rules.
- Right Command supplies Shiftless Hyper (Control + Option + Command); the
  mapping excludes Parallels. OmniWM's `init.luau` binds the workspace grid of
  the tpx1 Hyprland setup: Hyper + `qwert`/`asdfg`/`zxcvb` switches to 1–15,
  `yuiop` to 16–20 and `;` to 25, all on the Main display. Hyper + `1`…`0`
  opens parking workspaces 99…90 on the Secondary display, or 11…20 when only
  one display is connected. Adding either Shift moves the focused window there
  and follows it. Hyper + M toggles the workspace bar.
- Left Option + H/J/K/L moves focus left/down/up/right (tpx1: Super +
  H/J/K/L), crossing to the adjacent display at a layout edge.
- Left Option + Command + L cycles the current workspace through Dwindle →
  Floating → Niri, like Omarchy's Super + Alt + L. On a Floating workspace,
  windows that are there, open there or move there float; leaving the mode or
  the workspace tiles again the windows `init.luau` floated. Floating
  workspaces are remembered in OmniWM's script store
  (`~/.local/state/omniwm/script-store.json`); the Niri/Dwindle choice is
  saved into `settings.luau` by OmniWM.
- An OmniWM app rule passes these Left Option keys through to Parallels.
- `../shared/config/karabiner/mistel-devices.json` supplies left/right
  Option ↔ Command simple modifications for both Mistel Air One Wireless
  interfaces (`1241:1360`). They are merged into the Default profile after Goku,
  preserving other devices. With this swap, physical Right Alt supplies Hyper.
- `../shared/config/omniwm/` holds `settings.luau`, `init.luau` and the shell
  assets. `settings.luau` ranks the DELL U4021QW above the built-in display, so
  the external display is Main while connected. Activation backs up the
  existing directory before copying changes. A running OmniWM is quit before
  copying and reopened afterward to prevent it from writing its old settings
  over the restored files.
- OmniWM is the `omniwm` cask and updates itself; IPC stays enabled for
  `omniwmctl`. macOS accessibility permissions remain machine-local.

Validate Goku output without changing the active configuration:

```sh
GOKU_EDN_CONFIG_FILE="$PWD/modules/shared/config/karabiner/karabiner.edn" goku -A
```

## SKK input-source guard

`tools/ime-guard/main.swift` is a per-user, event-driven macOS helper. It
restores ABC to the most recently selected SKK mode, for whichever engine is in
use: AquaSKK (`jp.sourceforge.inputmethod.aquaskk.*`) or macSKK
(`net.mtgto.inputmethod.macSKK.*`), whose modes both appear as separate TIS
input sources. It leaves other input sources alone. On first use, with no
remembered mode and ABC selected, it selects macSKK hiragana, falling back to
AquaSKK Hiragana when macSKK is not enabled.

Install/update from the repository root (Python 3 and Apple Command Line Tools
required; at least one SKK engine must already be enabled in System Settings):

```sh
python3 tools/ime-guard/install.py
~/.local/bin/ime-guard --status
```

The installer compiles and ad-hoc signs `~/.local/bin/ime-guard`, registers
`~/Library/LaunchAgents/local.reoring.ime-guard.plist`, and starts it.
It runs at GUI login without an Accessibility permission request. This is an
explicit installer, not part of `darwin-rebuild`; rerun it after source changes.

The helper observes input-source and app activation notifications. It defers
while macOS Secure Input is enabled or the session is inactive/locked, checking
once per second only while deferred. Password-field protection relies on the
application enabling Secure Input; it does not inspect field contents.
It logs source IDs, frontmost app bundle IDs, notification reasons and selection
results, never keystrokes or document contents.

A failed selection is not retried until another app is activated or a SKK mode
is selected manually. Three restoration attempts in 30 seconds pause
restoration until an app switch (the rolling limit still applies). This
prevents fighting an app that repeatedly forces ABC. A disabled/missing
remembered mode is not silently replaced, not even with the other engine's
mode: select an available SKK mode manually to recover.
Deliberately selecting ABC is also overridden; stop the agent if ABC is needed.

```sh
# Recent transition logs:
log show --last 10m --info --predicate 'subsystem == "local.reoring.ime-guard"'
# Stop until next login:
launchctl bootout "gui/$(id -u)/local.reoring.ime-guard"
# Start again:
launchctl bootstrap "gui/$(id -u)" "$HOME/Library/LaunchAgents/local.reoring.ime-guard.plist"
# Disable across logins (installer re-enables it):
launchctl disable "gui/$(id -u)/local.reoring.ime-guard"
```

To uninstall, stop the agent, then remove its LaunchAgent plist and
`~/.local/bin/ime-guard`. Remembered mode preferences are in
`local.reoring.ime-guard`.

Live smoke verification covered ABC restoration to Hiragana and AquaSKK ASCII,
deferral during a real Secure Input session, restoration after its release,
and the three-attempt circuit breaker. Login/lock-screen and application-specific
password fields were not exercised. The macSKK branch is untested live: its five
mode IDs (`net.mtgto.inputmethod.macSKK.hiragana` and friends) do exist as TIS
input sources, but on this host the parent `net.mtgto.inputmethod.macSKK` still
reports `enabled=false selectable=false`, so the guard cannot select a macSKK
mode until macSKK is turned on under System Settings → Keyboard → Input Sources.
After the first ABC drop while macSKK is selected, check the log:

```sh
log show --last 10m --info --predicate 'subsystem == "local.reoring.ime-guard"'
```
