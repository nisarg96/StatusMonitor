# Frequently asked questions

**Does it work on Apple Silicon and Intel Macs?**
Yes. It runs on both. GPU and temperature readings depend on what your Mac exposes, so those items appear only when they are available.

**Does it use a lot of CPU or battery?**
It samples at a low rate and only reads counters, so the impact is small. The refresh rate slows down while the popover is closed.

**Why does a menu bar item sometimes not appear?**
StatusMonitor never shows an item your Mac cannot measure, and it never displays "N/A". Before its first sample an item shows its icon alone; CPU reads 0% for one interval after launch.

**Is it safe to clear memory with Memory Clean?**
It runs the standard macOS `purge` command, which releases inactive file-backed memory, and `memory_pressure -l warn`, which makes macOS compress or swap idle app memory. It does not delete files or close apps.
