# Installing with Homebrew

The formula, [`HomebrewFormula/statusmonitor.rb`](../HomebrewFormula/statusmonitor.rb), builds StatusMonitor on your Mac from a fixed commit of this repository. The app is compiled locally, so macOS does not quarantine it, and no Apple developer account or notarization is needed. You need macOS 13 or later and the Xcode Command Line Tools (`xcode-select --install`).

## Check before you tap

1. **Read the formula** on GitHub. It runs `./compile.sh` from the pinned source and copies the app into the Homebrew Cellar.
2. **Check the pinned source.** The formula's `url` line names one commit. Open `https://github.com/nisarg96/StatusMonitor/commit/<that commit>` and confirm it is the code you expect. Then check that the archive matches the formula's `sha256` line. This should print the same value:

   ```sh
   curl -sSL <the url from the formula> | shasum -a 256
   ```

If either check does not match, stop and open an issue on this repository.

## Install

```sh
brew tap nisarg96/statusmonitor https://github.com/nisarg96/StatusMonitor
brew trust nisarg96/statusmonitor    # recent Homebrew refuses formulas from untrusted taps
brew install nisarg96/statusmonitor/statusmonitor
statusmonitor                        # launches into the menu bar
```

Adding the tap copies this repository into Homebrew's tap folder, which is how Homebrew reads the formula. You can read the local copy with `cat "$(brew --repo nisarg96/statusmonitor)/HomebrewFormula/statusmonitor.rb"`.

`brew trust` marks the tap as trusted. Recent Homebrew versions refuse to load a formula from a third-party tap until you do this, so run it only after the checks above. If your Homebrew has no `brew trust` command, skip that line.

To find the app in Spotlight and Launchpad, link it into Applications once:

```sh
ln -sfn "$(brew --prefix statusmonitor)/StatusMonitor.app" /Applications/StatusMonitor.app
```

## Update and remove

The formula is pinned to one commit, so the app only changes when the formula is updated in this repository. After that, run:

```sh
brew update && brew upgrade statusmonitor
```

To remove it:

```sh
brew uninstall statusmonitor
brew untap nisarg96/statusmonitor
```

## For maintainers

When you move the pin, change `url`, `sha256`, and `version` together. Homebrew compares versions to decide whether to upgrade, so a new commit under the same `version` is not picked up by `brew upgrade`. Compute the checksum with:

```sh
curl -sSL https://github.com/nisarg96/StatusMonitor/archive/<commit>.tar.gz | shasum -a 256
```
