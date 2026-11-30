# Diagnostics

Print the same text the menu bar shows, every 2 seconds, without opening the GUI. Useful for comparing readings with Activity Monitor:

```sh
build/StatusMonitor.app/Contents/MacOS/StatusMonitor --dump-samples 10
```

Run one speed test and print the result. It contacts Cloudflare, as described in [PRIVACY.md](PRIVACY.md):

```sh
build/StatusMonitor.app/Contents/MacOS/StatusMonitor --speed-test
```

Re-render the screenshots in [SCREENSHOTS.md](SCREENSHOTS.md) offscreen, without opening the status item or any window:

```sh
build/StatusMonitor.app/Contents/MacOS/StatusMonitor --snapshot docs/images
```
