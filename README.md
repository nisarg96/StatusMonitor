# StatusMonitor

**Free, native macOS menu bar monitor for CPU, RAM, and network throughput. Written in Swift, with no third-party dependencies.**

![Platform: macOS 13+](https://img.shields.io/badge/platform-macOS%2013%2B-blue)
![Language: Swift](https://img.shields.io/badge/language-Swift-orange)
![License: MIT](https://img.shields.io/github/license/nisarg96/StatusMonitor)
![Dependencies: none](https://img.shields.io/badge/dependencies-none-brightgreen)

**StatusMonitor** is a free, native macOS menu bar app that shows your Mac's **CPU usage, RAM usage, network speed, disk I/O, GPU load, memory pressure, battery, and temperature** live in the menu bar. Choose which metrics appear and how they are formatted, and free inactive memory with one click.

It is written in pure Swift with AppKit and SwiftUI. It has **no third-party packages**, does not shell out to `top` or `ps`, and asks for **no privacy permissions**.

```
CPU 8%  ↓ 2.1 MB/s  ↑ 0.4 MB/s
```

| Light menu bar | Dark menu bar |
|---|---|
| ![StatusMonitor menu bar items, light](docs/images/menu-bar-light.png) | ![StatusMonitor menu bar items, dark](docs/images/menu-bar-dark.png) |

## Quick Start

You need macOS 13 or later and the Xcode Command Line Tools (`xcode-select --install`).

**Homebrew.** The app is built on your Mac, so no Apple developer account is needed:

```sh
brew tap nisarg96/statusmonitor https://github.com/nisarg96/StatusMonitor
brew trust nisarg96/statusmonitor    # recent Homebrew refuses formulas from untrusted taps
brew install nisarg96/statusmonitor/statusmonitor
statusmonitor                        # launches into the menu bar
```

`brew trust` tells Homebrew to load this tap's formula, so read it first. [docs/HOMEBREW.md](docs/HOMEBREW.md) shows how to check the formula and the source it builds, and how to update or remove the app. If your Homebrew has no `brew trust` command, skip that line.

**From source:**

```sh
git clone https://github.com/nisarg96/StatusMonitor.git
cd StatusMonitor
./compile.sh && open build/StatusMonitor.app   # release build → build/StatusMonitor.app
```

For a debug build, run `CONFIG=debug ./compile.sh`. To quit, open the popover and choose **Quit** (⌘Q).

## Features

- **Live menu bar readouts** for CPU, RAM, network, disk, GPU, memory pressure, battery, and temperature. Only metrics your Mac can provide are shown.
- **Popover with live details.** One card per metric your Mac supports: CPU and memory, GPU, memory pressure, disk I/O, battery, network, and temperature and fans. The CPU and Network cards have a switch that shows the item in the menu bar. The other cards have a switch that turns the metric on or off, which collapses the card and removes the item from the menu bar. Hiding an item in Settings leaves its card in place.
- **Speed test** on demand: press Run to measure download and upload in Mbit/s, latency and jitter. Nothing runs on its own. Packet loss is not measured yet.
- **Battery details** on request: charge, health, cycle count, power source, Low Power Mode, and time remaining.
- **Memory Clean** frees inactive memory using macOS's built-in `purge` command. It can run a Standard Clean or an Extreme Clean, and an **Auto Clean** can run it when used RAM passes a threshold you set.
- **Settings window** for the menu bar layout, General options, and Memory Clean.
- **Open at login** from the General settings.
- **Light and dark mode** support, following the system appearance.
- **Lightweight:** no Dock icon, refreshes every 2 seconds while the popover is open and every 5 seconds while it is closed.

## Privacy

- StatusMonitor requests **no** Accessibility, Screen Recording, Location, or other privacy permissions.
- Metrics are read locally. The only network request is the optional speed test, which contacts `speed.cloudflare.com` and only runs when you press **Run speed test**.
- The only privileged action is the optional Memory Clean rule, a sudoers rule that allows `/usr/sbin/purge` only.

Details are in [docs/PRIVACY.md](docs/PRIVACY.md).

## Documentation

- [Homebrew install](docs/HOMEBREW.md): check the formula first, update, and remove
- [Screenshots](docs/SCREENSHOTS.md): every card and Settings pane, in light and dark
- [Configuration](docs/CONFIGURATION.md): every setting, its default, and where it is stored
- [Memory Clean](docs/MEMORY_CLEAN.md): the privilege mechanism, the commands, and Auto Clean
- [Diagnostics](docs/DIAGNOSTICS.md): `--dump-samples`, `--speed-test`, and `--snapshot`
- [FAQ](docs/FAQ.md) and [limitations](docs/LIMITATIONS.md)
- [Contributing](CONTRIBUTING.md): tests, lint, architecture, and the project layout

## License

Copyright © 2026 Nisarg Shah. Released under the [MIT License](LICENSE).
