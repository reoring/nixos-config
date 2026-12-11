# reoring's Nix Configuration (macOS + NixOS)

## Overview
Hey, you made it! Welcome. 🤓

Nix is a powerful package manager for Linux and Unix systems that ensures reproducible, declarative, and reliable software management. 

This repository contains configuration for a general-purpose development environment that runs Nix on macOS, NixOS, or both simultaneously.

I use it daily on my 🧑🏻‍💻 Macbook Pro and an x86 PC in my home office. It also runs as a VM on your Mac. Many others have reported that it's working for them too.

Check out the step-by-step commands below to get started!


## Table of Contents

- [reoring's Nix Configuration (macOS + NixOS)](#reorings-nix-configuration-macos--nixos)
  - [Overview](#overview)
  - [Table of Contents](#table-of-contents)
  - [Features](#features)
  - [Disclaimer](#disclaimer)
  - [Layout](#layout)
  - [Installing](#installing)
    - [For macOS (February 2025)](#for-macos-feburary-2025)
      - [1. Install dependencies](#1-install-dependencies)
      - [2. Install Nix](#2-install-nix)
      - [3. Clone this repository](#3-clone-this-repository)
      - [4. Apps are already executable](#4-apps-are-already-executable)
      - [5. Apply your current user info](#5-apply-your-current-user-info)
      - [6. Decide what packages to install](#6-decide-what-packages-to-install)
      - [7. Review your shell configuration](#7-review-your-shell-configuration)
      - [8. Optional: Setup secrets](#8-optional-setup-secrets)
      - [9. Install configuration](#9-install-configuration)
      - [10. Make changes](#10-make-changes)
    - [For NixOS](#for-nixos)
      - [1. Burn and use the latest ISO](#1-burn-and-use-the-latest-iso)
      - [2. Optional: Setup secrets](#2-optional-setup-secrets)
      - [3. Install configuration](#3-install-configuration)
      - [4. Set user password](#4-set-user-password)
  - [How to Create Secrets](#how-to-create-secrets)
  - [Making Changes](#making-changes)
      - [Development workflow](#development-workflow)
      - [Trying packages](#trying-packages)
  - [Compatibility and Feedback](#compatibility-and-feedback)
    - [Platforms](#platforms)
    - [Contributing](#contributing)
    - [Feedback and Questions](#feedback-and-questions)
    - [License](#license)
  - [Appendix](#appendix)
    - [Why Nix Flakes](#why-nix-flakes)
    - [NixOS Components](#nixos-components)





## Features
- **Nix Flakes**: No confusing `configuration.nix` entry point, [no Nix channels](#why-nix-flakes)─ just `flake.nix`
- **Same Environment Everywhere**: Easily share config across Linux and macOS (both Nix and Home Manager)
- **macOS Dream Setup**: Fully declarative macOS (Apple / Intel) w/ UI, dock and macOS App Store apps
- **Simple Bootstrap**: Simple Nix commands to start from zero, both x86 and macOS platforms
- **Managed Homebrew**: Zero maintenance homebrew environment with `nix-darwin` and `nix-homebrew`
- **Disk Management**: Declarative disk management with `disko`, say goodbye to disk utils
- **Secrets Management**: Declarative secrets with `agenix` for SSH, PGP, syncthing, and other tools
- **Super Fast Emacs**: Bleeding edge Emacs that fixes itself, thanks to a [community overlay](https://github.com/nix-community/emacs-overlay)
- **Built In Home Manager**: `home-manager` module for seamless configuration (no extra clunky CLI steps)
- **NixOS Environment**: Extensively configured NixOS including clean aesthetic + window animations
- **Nix Overlays**: [Auto-loading of local overlays](../overlays): drop a file in a dir and it runs _(great for patches!)_
- **Declarative Sync**: No-fuss Syncthing: managed keys, certs, and configuration across all platforms
- **Emacs Literate Configuration**: [Large Emacs literate configuration](../modules/shared/config/emacs/config.org) to explore (if that's your thing)
- **Simplicity and Readability**: Optimized for simplicity and readability in all cases, not small files everywhere

## Disclaimer
Installing Nix on macOS will create an entirely separate volume. It may exceed many gigabytes in size. 

Some folks don't like this. If this is you, turn back now!

> [!NOTE]
> Don't worry, you can always [uninstall](https://github.com/DeterminateSystems/nix-installer#uninstalling) Nix later.

## Layout
```
.
├── apps         # Nix commands used to bootstrap and build configuration
├── hosts        # Host-specific configuration
├── modules      # macOS and nix-darwin, NixOS, and shared configuration
├── overlays     # Drop a local overlay file in this dir, and it runs (input-derived overlays live in flake.nix)
├── tools        # Standalone helpers (AquaSKK guard, Herdr IME updater)
```

## Installing
## For macOS (February 2025)
This configuration supports both Intel and Apple Silicon Macs.

### 1. Install dependencies
```sh
xcode-select --install
```

### 2. Install Nix
Use the [official installer](https://nixos.org/download) (multi-user, with the nix-daemon):
```sh
sh <(curl --proto '=https' --tlsv1.2 -L https://nixos.org/nix/install)
```

After installation, open a new terminal session to make the `nix` executable available in your `$PATH`. You'll need this in the steps ahead.

> [!IMPORTANT]
>
> Do **not** use the Determinate Systems installer. Recent versions install Determinate Nix even when you
> answer _No_ to its prompt or set `NIX_INSTALLER_DETERMINATE=false`, and Determinate Nix
> [conflicts](https://github.com/dustinlyons/nixos-config/issues/146) with this config, which has
> `nix-darwin` manage `/etc/nix/nix.conf`, the daemon and `nix.gc`.
> If `nix --version` prints `Determinate Nix`, uninstall it with `sudo /nix/nix-installer uninstall` and use the command above.

> [!IMPORTANT]
>
> The official installer does not enable [`flakes`](https://nixos.wiki/wiki/Flakes) and [`nix-command`](https://nixos.wiki/wiki/Nix_command) by default (this config turns them on after the first `darwin-rebuild switch`).
>
> You'll need to enable them.
> 
> **Add this line to your `/etc/nix/nix.conf` file**
> ```
> experimental-features = nix-command flakes
> ```
> 
> **_OR_**
>
> **Specify experimental features when using `nix run` below**
> ```
> nix --extra-experimental-features 'nix-command flakes' run .#<command>
> ```

> [!IMPORTANT]
>
> If you haven't upgraded to macOS Sequioa yet, read this article: [Nix Support for macOS Sequioa](https://determinate.systems/posts/nix-support-for-macos-sequoia/).

### 3. Clone this repository
```sh
git clone https://github.com/reoring/nixos-config.git nixos-config
cd nixos-config
```
Secrets management (`nix-secrets`) is already wired in, so there is no
"without secrets" variant to choose.

### 4. Apps are already executable
The scripts under `apps/` are committed with the executable bit set (mode 755).
If you add a new one, `chmod +x` it and `git add` the mode change.

### 5. Apply your current user info
Run this Nix command to replace stub values with your system properties, username, full name, and email.
> Your email is only used in the `git` configuration.
```sh
nix run .#apply
```
> [!NOTE]
> If you're using a git repository, only files in the working tree will be copied to the [Nix Store](https://zero-to-nix.com/concepts/nix-store).
>
> You must run `git add .` first.

### 6. Decide what packages to install
You can search for packages on the [official NixOS website](https://search.nixos.org/packages).

**Review these files**

* [`modules/darwin/casks.nix`](../modules/darwin/casks.nix)
* [`modules/darwin/packages.nix`](../modules/darwin/packages.nix)
* [`modules/shared/packages.nix`](../modules/shared/packages.nix)

### 7. Review your shell configuration
Add anything from your existing `~/.zshrc`, or just review the new configuration.

**Review these files**

* [`modules/darwin/home-manager.nix`](../modules/darwin/home-manager.nix)
* [`modules/shared/home-manager.nix`](../modules/shared/home-manager.nix)

### 8. Optional: Setup secrets
If you are using the starter with secrets, there are a few additional steps.

#### 8a. Create a private Github repo to hold your secrets
In Github, create a private [`nix-secrets`](https://github.com/dustinlyons/nix-secrets-example) repository with at least one file (like a `README`). You'll enter this name during installation.

#### 8b. Install keys
Before generating your first build, these keys must exist in your `~/.ssh` directory. Don't worry, I provide a few commands to help you.

| Key Name            | Platform         | Description                                                                              | 
|---------------------|------------------|------------------------------------------------------------------------------------------|
| id_ed25519          | macOS / NixOS    | Github key with access to `nix-secrets`. Not copied to host, used only during bootstrap. |
| id_ed25519_agenix   | macOS / NixOS    | Primary key for encrypting and decrypting secrets. Copied over to host as `id_ed25519`.  |

Run one of these commands:

##### Copy keys from USB drive
This command auto-detects a USB drive connected to the current system.
> Keys must be named `id_ed25519` and `id_ed25519_agenix`.
```sh
nix run .#copy-keys
```

##### Create new keys
```sh
nix run .#create-keys
```
> [!NOTE]
> If you choose this option, make sure to [save the value](https://docs.github.com/en/authentication/connecting-to-github-with-ssh/adding-a-new-ssh-key-to-your-github-account) of `id_ed25519.pub` to Github.
> 
> ```sh
> cat /Users/$USER/.ssh/id_ed25519.pub | pbcopy # Copy key to clipboard
> ```

##### Check existing keys
If you're rolling your own, just check they are installed correctly.
```sh
nix run .#check-keys
```

### 9. Install configuration
Ensure the build works before deploying the configuration, run:
```sh
nix run .#build
```
> [!NOTE]
> If you're using a git repository, only files in the working tree will be copied to the [Nix Store](https://zero-to-nix.com/concepts/nix-store).
>
> You must run `git add .` first.

> [!WARNING]
> You may encounter `error: Unexpected files in /etc, aborting activation` if `nix-darwin` detects it will overwrite
> an existing `/etc/` file. The error will list the files like this:
> 
> ```
> The following files have unrecognized content and would be overwritten:
> 
>   /etc/nix/nix.conf
>   /etc/bashrc
> 
> Please check there is nothing critical in these files, rename them by adding .before-nix-darwin to the end, and then try again.
> ```
> Backup and move the files out of the way and/or edit your Nix configuration before continuing.

> [!WARNING]
> You may encounter `error: Build user group has mismatching GID, aborting activation` if you have already upgraded to Sequoia but had not [prepared Nix](https://determinate.systems/posts/nix-support-for-macos-sequoia/) before that.
> The error will list the files like this:
> 
> ```
> error: Build user group has mismatching GID, aborting activation
> The default Nix build user group ID was changed from 30000 to 350.
> You are currently managing Nix build users with nix-darwin, but your
> nixbld group has GID 350, whereas we expected 30000.
> ```
>
> You will have to [uninstall Nix](https://zero-to-nix.com/start/uninstall/), and [install Nix](https://zero-to-nix.com/start/install/) again with `--nix-build-group-id 30000` flag. See more here:
> * [Nix Suppport for macOS Sequoia](https://determinate.systems/posts/nix-support-for-macos-sequoia/)
> * [macOS 15 Sequoia clobbers _nixbld1-4 users](https://github.com/NixOS/nix/issues/10892)
> * [macOS Sequoia replaces _nixbld{1,2,3,4} with system users causing darwin-rebuild to fail](https://github.com/LnL7/nix-darwin/issues/970)

### 10. Make changes
Finally, alter your system with this command:
```sh
nix run .#build-switch
```
> [!CAUTION]
> `~/.zshrc` will be replaced with the [`zsh` configuration](../modules/shared/home-manager.nix) from this repository. Make sure this is what you want.

AquaSKK's Japanese-input shortcut is configured in `modules/shared/config/aquaskk/keymap.conf`.
Both `Ctrl+J` and `Ctrl+;` activate Japanese input. Home Manager installs this file
at `~/Library/Application Support/AquaSKK/keymap.conf`; restart AquaSKK after changing it.

macSKK comes from the `macskk` cask and is configured through its own settings
window (入力メニュー → 設定…), which stores a plist inside
`~/Library/Containers/net.mtgto.inputmethod.macSKK/`; nothing here manages it, unlike
AquaSKK's `keymap.conf`. Enable it under System Settings → Keyboard → Input Sources:
its modes are ordinary input sources (`net.mtgto.inputmethod.macSKK.hiragana`,
`.katakana`, `.hankaku`, `.eisu`, `.ascii`), so `tools/ime-guard` restores whichever
engine's mode you used last. Its default `Ctrl+J` mode switch needs the terminal to
hand Control keys to the input method, which is what
`tools/herdr-ime-updater/ime-control.patch` does for Herdr.

#### Updating `omp` (the oh-my-pi coding agent)

`omp` is built from the `oh-my-pi` flake input and installed through
`modules/darwin/packages.nix`. The binary detects that it lives in the Nix store,
so `omp update` refuses to run and prints this config's path instead:

```
This installation is managed by Nix and cannot update itself.
Update the flake input or profile that provides omp, then rebuild.
```

The input is pinned to a release tag (`github:can1357/oh-my-pi/<tag>`, see the
`oh-my-pi` input in `flake.nix`), so upgrading is an explicit two-step change in
this repository:

```sh
$EDITOR flake.nix                              # bump the tag, e.g. oh-my-pi/v18.23.0
nix flake update oh-my-pi && nix run .#build-switch
```

Pinning by tag is deliberate: upstream releases almost daily and the default
branch carries unreleased commits, so `nix flake update` (all inputs) leaves the
`omp` version untouched. Check [releases](https://github.com/can1357/oh-my-pi/releases)
for the current tag, and confirm after activation with `omp --version`.

#### Updating Herdr with the IME Control-key fix (Apple Silicon macOS)

`tools/herdr-ime-updater/` contains the source patch, updater, and replacement
regression tests. The updater builds an official release tag with the IME fix;
it does not modify a downloaded executable. Run it when you want to update:

```sh
herdr-ime-update                 # latest version from releases.herdr.dev
herdr-ime-update 0.1.14          # a specific release
herdr-ime-update --check         # check latest patch applicability, no install
```

The command is a symlink to this checkout. To install it on another machine:

```sh
mkdir -p ~/.local/bin
ln -s ~/nixos-config/tools/herdr-ime-updater/update.py ~/.local/bin/herdr-ime-update
```

Requires Python 3.11+, Git, Xcode, Rust 1.95.0 (via rustup), and Zig 0.16.0
(the profile's `zig` is newer; use `ZIG=$(nix build --no-link --print-out-paths
--inputs-from . nixpkgs#zig_0_16)/bin/zig`).
Use `--toolchain VERSION` or the `ZIG` environment variable if a future release
requires newer tools. `--app PATH` selects an existing bundle instead of
`/Applications/Herdr.app`. Do not run with sudo.

Before replacing anything, the command checks the patch, builds with the locked
dependencies, runs the IME regression test, and verifies the locally signed
bundle. Patch conflicts or build/test failures stop the update. It never
silently drops the fix, including when upstream changes or incorporates it;
review and retire/update the patch in that case.

Installation briefly quits Herdr, but leaves herdr-core and terminals running.
Previous bundles remain in `/Applications/.herdr-ime-backups/<timestamp>/Herdr.app`
(relative to the selected app's parent with `--app`). A failed startup restores
the previous bundle. Successful startup is checked through Herdr's status API;
actual IME input still needs a manual check after upgrading. Local builds do not
auto-update, and no scheduled updater is installed.

Sources/build caches live in `~/Library/Caches/herdr-ime-updater`. Run the
replacement safety tests without opening or changing the real app:

```sh
python3 -B -m unittest discover -s ~/nixos-config/tools/herdr-ime-updater -p 'test_*.py'
```

## For NixOS
This configuration supports both `x86_64` and `aarch64` platforms.

### 1. Burn and use the latest ISO
Download and burn [the minimal ISO image](https://nixos.org/download.html) to a USB, or create a new VM with the ISO as base. Boot the installer.
> If you're building a VM on an Apple Silicon Mac, choose [64-bit ARM](https://channels.nixos.org/nixos-23.05/latest-nixos-minimal-aarch64-linux.iso).

**Quick Links**

* [64-bit Intel/AMD](https://channels.nixos.org/nixos-23.05/latest-nixos-minimal-x86_64-linux.iso)
* [64-bit ARM](https://channels.nixos.org/nixos-23.05/latest-nixos-minimal-aarch64-linux.iso)

### 2. Optional: Setup secrets
If you are using the starter with secrets, there are a few additional steps.

#### 2a. Create a private Github repo to hold your secrets
In Github, create a private [`nix-secrets`](https://github.com/dustinlyons/nix-secrets-example) repository with at least one file (like a `README`). You'll enter this name during installation.

#### 2b. Install keys
Before generating your first build, these keys must exist in your `~/.ssh` directory. Don't worry, I provide a few commands to help you.

| Key Name            | Platform         | Description                                                                              | 
|---------------------|------------------|------------------------------------------------------------------------------------------|
| id_ed25519          | macOS / NixOS    | Github key with access to `nix-secrets`. Not copied to host, used only during bootstrap. |
| id_ed25519_agenix   | macOS / NixOS    | Primary key for encrypting and decrypting secrets. Copied over to host as `id_ed25519`.  |

Run one of these commands:

Keys must be named `id_ed25519` and `id_ed25519_agenix`. macOS has key helpers
(`nix run .#copy-keys`, `.#create-keys`, `.#check-keys`); on NixOS place both
files in `~/.ssh` manually.

### 3. Install configuration
> [!IMPORTANT]
> For Nvidia cards, select the second option, `nomodeset`, when booting the installer, or you will see a blank screen.

> [!WARNING]
> The NixOS host is a working template, not a deployed machine: it defaults to
> hostname `nixos` and install target `/dev/vdb` (a VM disk). Change the device in
> `modules/nixos/disk-config.nix` (bare metal: `/dev/nvme0n1`, `/dev/sda`) and the
> hostname in `hosts/nixos/default.nix` before installing.

> [!CAUTION]
> `disko` reformats the target drive to `ext4`.

```sh
# from a NixOS installer with disko:
sudo SSH_AUTH_SOCK=$SSH_AUTH_SOCK nix run .#build-switch
```

### 4. Set user password
On first boot at the login screen:
- Use shortcut `Ctrl-Alt-F2` (or `Fn-Ctrl-Option-F2` if on a Mac) to move to a terminal session
- Login as `root` using the password created during installation
- Set the user password with `passwd <user>`
- Go back to the login screen: `Ctrl-Alt-F7`

## How to create secrets
To create a new secret `secret.age`, first [create a `secrets.nix` file](https://github.com/ryantm/agenix#tutorial) at the root of your [`nix-secrets`](https://github.com/dustinlyons/nix-secrets-example) repository. Use this code:

> [!NOTE]
> `secrets.nix` is interpreted by the imperative `agenix` commands to pick the "right" keys for your secrets.
>
> Think of this file as the config file for `agenix`. It's not part of your system configuration.

**secrets.nix**
```nix
let
  user1 = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIL0idNvgGiucWgup/mP78zyC23uFjYq0evcWdjGQUaBH";
  users = [ user1 ];

  system1 = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPJDyIr/FSz1cJdcoW69R+NrWzwGK/+3gJpqD1t8L2zE";
  systems = [ system1 ];
in
{
  "secret.age".publicKeys = [ user1 system1 ];
}
```
Values for `user1` should be your public key, or if you prefer to have keys attached to hosts, use the `system1` declaration. 

Now that we've configured `agenix` with our `secrets.nix`, it's time to create our first secret. 

Run the command below. 

```
EDITOR=vim nix run github:ryantm/agenix -- -e secret.age
```

This opens an editor to accept, encrypt, and write your secret to disk. 

The command will look up the public key for `secret.age`, defined in your `secrets.nix`, and check for its private key in `~/.ssh/.`

> To override the SSH path, provide the `-i` flag with a path to your `id_ed25519` key.

Write your secret in the editor, save, and commit the file to your [`nix-secrets`](https://github.com/dustinlyons/nix-secrets-example) repo. 

Now we have two files: `secrets.nix` and our `secret.age`. 

Here's a more step-by-step example:

## Secrets Example
Let's say I wanted to create a new secret to hold my Github SSH key. 

I would `cd` into my [`nix-secrets`](https://github.com/dustinlyons/nix-secrets-example) repo directory, verify the `agenix` configuration (named `secrets.nix`) exists, then run 
```
EDITOR=vim nix run github:ryantm/agenix -- -e github-ssh-key.age
```

This would start a `vim` session.

I would enter insert mode `:i`, copy+paste the key, hit Esc and then type `:w` to save it, resulting in the creation of a new file, `github-ssh-key.age`.

Then, I would edit `secrets.nix` to include a line specifying the public key to use for my new secret. I specify a user key, but I could just as easily specify a host key.

**secrets.nix**
```nix
let
  dustin = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIL0idNvgGiucWgup/mP78zyC23uFjYq0evcWdjGQUaBH";
  users = [ dustin ];
  systems = [ ];
in
{
  "github-ssh-key.age".publicKeys = [ dustin ];
}
```

Finally, I'd commit all changes to the [`nix-secrets`](https://github.com/dustinlyons/nix-secrets-example) repository, go back to my `nixos-config` and run `nix flake update` to update the lock file.

The secret is now ready to use. `modules/darwin/secrets.nix` and
`modules/nixos/secrets.nix` show how this repository references an `.age` file.
In the end, this creates a symlink to a decrypted file in the Nix Store that
reflects your original file.

## Making changes
With Nix, changes to your system are made by 
- editing your system configuration
- building the [system closure](https://zero-to-nix.com/concepts/closures)
- creating [a new generation](https://nixos.wiki/wiki/Terms_and_Definitions_in_Nix_Project#generation) based on this closure and switching to it

This is all wrapped up in the `build-switch` run command.

### Development workflow
So, in general, the workflow for managing your environment will look like
- make changes to the configuration
- run `nix run .#build-switch` (or `make switch`, a wrapper for the same command)
- watch Nix, `nix-darwin`, `home-manager`, etc do their thing
- go about your way and benefit from a declarative environment
  
### Trying packages
For quickly trying a package without installing it, I usually run
```sh
nix shell nixpkgs#hello
```

where `hello` is the package name from [nixpkgs](https://search.nixos.org/packages).

## Compatibility and Feedback
### Platforms
This configuration has been tested and confirmed to work on the following platforms:
- Newer M1/M2/M3 Apple Silicon Macs
- Older x86_64 (Intel) Macs
- Bare metal x86_64 PCs
- NixOS VMs inside VMWare on macOS
- macOS Sonoma VMs inside Parallels on macOS

### Feedback and Questions
Open an issue at <https://github.com/reoring/nixos-config/issues>.

### Contributing
Interested in contributing to this project? Here's how you can help:

- **Code Contributions**: If you're interested in contributing code, please start by looking at open issues or feature requests. Fork the repository, make your changes, and submit a pull request. Make sure your code adheres to the existing style. For significant changes, consider opening an issue for discussion before starting work.

- **Reporting Bugs**: If you encounter bugs or issues, please help by reporting them. Open a GitHub Issue and include as much detail as possible: what you were doing when the bug occurred, steps to reproduce the issue, and any relevant logs or error messages.

## Appendix
### Why Nix Flakes
**Reasons to jump into flakes and skip `nix-env`, Nix channels, etc**
- Flakes work just like other package managers you already know: `npm`, `cargo`, `poetry`, `composer`, etc. Channels work more like traditional Linux distributions (like Ubuntu), which most devs don't know.
- Flakes encapsulate not just project dependencies, but Nix expressions, Nix apps, and other configurations in a single file. It's all there in a single file. This is nice.
- Channels lock all packages to one big global `nixpkgs` version. Flakes lock each individual package to a version, which is more precise and makes it much easier to manage overall.
- Flakes have a growing ecosystem (see [Flake Hub](https://flakehub.com/) or [Dev Env](https://devenv.sh/)), so you're future-proofing yourself.
  
### NixOS Components

| Component                   | Description                                     | 
| --------------------------- | :---------------------------------------------  |
| **Window Manager**          | Xorg + bspwm                                    |
| **Terminal Emulator**       | alacritty                                       |
| **Bar**                     | polybar                                         |
| **Application Launcher**    | rofi                                            |
| **Notification Daemon**     | dunst                                           |
| **Display Manager**         | lightdm                                         |
| **File Manager**            | thunar                                          |
| **Text Editor**             | emacs daemon mode                               |
| **Media Player**            | cider                                           |
| **Image Viewer**            | feh                                             |
| **Screenshot Software**     | flameshot                                       |

### License
Derived from [dustinlyons/nixos-config](https://github.com/dustinlyons/nixos-config), BSD-3-Clause. This repository ships no LICENSE file of its own.

