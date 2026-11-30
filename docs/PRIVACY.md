# Permissions and privacy

- StatusMonitor requests **no** Accessibility, Screen Recording, Location, or other privacy permissions.
- Metrics come from `host_statistics(64)`, `getifaddrs`, IOKit, and the System Management Controller, all read locally. The speed test is the only feature that makes a network request.
- Nothing leaves the Mac unless you press **Run speed test**.
- When you press Run, the app contacts `speed.cloudflare.com`. It also sends small test requests to the same host. Packet loss is not measured yet.
- Cloudflare receives your IP address, the time, and the amount of traffic. Cloudflare's privacy policy applies to that data.
- The payloads are random bytes. The app does not upload your results or any identifiers.
- Speed-test traffic counts toward the network readout and the daily traffic total, because the system counters cannot tell it apart.
- The app never starts a test on its own.
- The only privileged action is the optional Memory Clean rule described in [MEMORY_CLEAN.md](MEMORY_CLEAN.md).
