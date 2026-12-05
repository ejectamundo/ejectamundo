# Ejectamundo

A tiny macOS menu bar app that shows an eject icon only while something ejectable is mounted (external drives, SD cards, mounted disk images). Click the icon to eject a volume. When nothing is mounted, the icon gets out of your way entirely.

![Ejectamundo in the menu bar: clicking the eject icon shows the mounted drive, and choosing it ejects the drive and hides the icon](assets/demo.gif)

## Requirements

- macOS 13 (Ventura) or later
- The Swift toolchain, which comes with the Xcode Command Line Tools:

  ```bash
  xcode-select --install
  ```

  A full Xcode install works too, but isn't needed.

## Install

There are two ways to install Ejectamundo. Pick one: using both would start two copies at login, and two eject icons is one too many.

### Option 1: Homebrew

```bash
brew tap ejectamundo/tap
brew trust ejectamundo/tap
brew install ejectamundo
brew services start ejectamundo
```

Homebrew requires third-party taps to be trusted before it will install from them, which is what `brew trust` does. Homebrew then builds the app from source, and `brew services` starts it now and at every login. To upgrade, run `brew upgrade ejectamundo`.

### Option 2: Install script

```bash
git clone https://github.com/ejectamundo/ejectamundo.git
cd ejectamundo
./install.sh
```

The script will:

1. Build the app from source.
2. Copy `Ejectamundo.app` to `~/Applications`.
3. Register a LaunchAgent (`~/Library/LaunchAgents/com.mikemabey.ejectamundo.plist`) so it starts at login, then start it.

No `sudo` is needed. To upgrade, pull the latest changes and run `./install.sh` again.

## Uninstall

If you installed with Homebrew:

```bash
brew services stop ejectamundo
brew uninstall ejectamundo
```

If you used the install script, run this from the cloned folder:

```bash
./uninstall.sh
```

This stops the app and removes the app bundle, the LaunchAgent, and the log file.

## Running without installing

To try it out without making it start at login:

```bash
git clone https://github.com/ejectamundo/ejectamundo.git
cd ejectamundo
./build-app.sh
open Ejectamundo.app
```

Use "Quit Ejectamundo" from the menu to stop it.

## Why there's no prebuilt download

The app is ad-hoc signed rather than signed and notarized with an Apple Developer ID. A downloaded copy would be quarantined by Gatekeeper, and macOS would refuse to open it without some workarounds. Building from source sidesteps that, and it's about 150 lines of Swift you can read before running.

## What counts as "ejectable"

Any mounted volume that macOS reports as ejectable or removable, excluding the boot volume and hidden volumes. The icon also disappears when a drive is unplugged without being ejected first, though your filesystem would appreciate an eject next time.

## Logs

- Homebrew: `$(brew --prefix)/var/log/ejectamundo.log`
- Install script: `~/Library/Logs/Ejectamundo.log`

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[MIT](LICENSE)
