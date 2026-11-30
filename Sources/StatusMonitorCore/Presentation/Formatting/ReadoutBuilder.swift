import Foundation

/**
 Builds the popover rows.

 A row exists only when its value exists, so nothing is shown as zero or N/A.
 */
public enum ReadoutBuilder {
    /// Shown in place of a value before the first sample.
    public static let emptyValue = "--"

    /**
     Returns the popover readout rows for a snapshot, in display order.

     Each battery row is filtered by its own detail toggle in `settings`.

     - Parameters:
       - snapshot: The latest system snapshot.
       - settings: The user's settings, which decide which sections and battery rows are shown.
       - physicalMemoryBytes: Physical RAM, in bytes, used to colour the used RAM row.
     - Returns: The rows, in display order.
     */
    public static func rows(
        for snapshot: SystemSnapshot,
        settings: MetricSettings,
        physicalMemoryBytes: UInt64
    ) -> [ReadoutRow] {
        var rows: [ReadoutRow] = []
        let sampled = snapshot.isSampled

        if settings.showCPU {
            rows.append(ReadoutRow(
                id: "cpu", symbol: MetricSymbol.cpu, label: "CPU",
                value: sampled ? Format.percent(snapshot.cpuPercent) : emptyValue))
            rows.append(ReadoutRow(
                id: "ram", symbol: MetricSymbol.memory, label: "Used RAM",
                value: sampled ? Format.gibOrEmpty(snapshot.memoryUsedBytes) : emptyValue,
                accent: ramAccent(snapshot, settings: settings, physicalMemoryBytes: physicalMemoryBytes)
            ))
        }
        if settings.showNetwork {
            rows.append(contentsOf: networkRows(snapshot, settings: settings))
        }

        if let gpu = snapshot.gpu {
            rows.append(contentsOf: gpuRows(gpu))
        }

        if let level = snapshot.memoryPressure {
            rows.append(ReadoutRow(
                id: "pressure", collector: .memoryPressure, symbol: MetricSymbol.memoryPressure,
                label: "Memory pressure", value: level.label, accent: accent(for: level)
            ))
        }

        if let disk = snapshot.disk {
            rows.append(ReadoutRow(
                id: "diskRead", collector: .disk, symbol: MetricSymbol.diskRead, label: "Read",
                value: Format.rate(disk.readBps)))
            rows.append(ReadoutRow(
                id: "diskWrite", collector: .disk, symbol: MetricSymbol.diskWrite, label: "Write",
                value: Format.rate(disk.writeBps)))
        }

        if let battery = snapshot.battery {
            rows.append(contentsOf: batteryRows(battery).filter { row in
                guard let detail = batteryDetail(forRowID: row.id) else { return true }
                return settings.isBatteryDetailShown(detail)
            })
        }

        if let thermal = snapshot.thermal {
            rows.append(contentsOf: thermalRows(thermal))
        }

        return rows
    }

    /// The download and upload rows, limited to the directions the user has switched on.
    private static func networkRows(_ snapshot: SystemSnapshot, settings: MetricSettings) -> [ReadoutRow] {
        let directions = NetworkDirection.shown(in: settings)
        var rows: [ReadoutRow] = []
        if directions.contains(.download) {
            rows.append(ReadoutRow(
                id: "down", symbol: MetricSymbol.download, label: "Download",
                value: snapshot.isSampled ? Format.rate(snapshot.downBps) : emptyValue))
        }
        if directions.contains(.upload) {
            rows.append(ReadoutRow(
                id: "up", symbol: MetricSymbol.upload, label: "Upload",
                value: snapshot.isSampled ? Format.rate(snapshot.upBps) : emptyValue))
        }
        return rows
    }

    private static func gpuRows(_ gpu: GPUReading) -> [ReadoutRow] {
        var rows = [ReadoutRow(
            id: "gpu", collector: .gpu, symbol: MetricSymbol.gpu, label: "GPU",
            value: Format.percent(gpu.utilizationPercent)
        )]
        if let used = gpu.vramUsedBytes, let total = gpu.vramTotalBytes, total > 0 {
            rows.append(ReadoutRow(
                id: "vram", collector: .gpu, symbol: MetricSymbol.memory, label: "VRAM",
                value: "\(Format.gib(used)) / \(Format.gib(total))"
            ))
        }
        return rows
    }

    private static func thermalRows(_ thermal: ThermalReading) -> [ReadoutRow] {
        var rows: [ReadoutRow] = []
        if let temperature = thermal.cpuTemperatureC {
            rows.append(ReadoutRow(
                id: "temp", collector: .thermal, symbol: MetricSymbol.thermal,
                label: "CPU temp", value: Format.celsius(temperature)
            ))
        }
        for fan in thermal.fans {
            rows.append(ReadoutRow(
                id: "fan\(fan.index)", collector: .thermal, symbol: MetricSymbol.fan,
                label: "Fan \(fan.index + 1)", value: "\(fan.rpm) RPM"
            ))
        }
        return rows
    }

    /**
     Returns the colour for used RAM, from the RAM threshold.

     Nil when total RAM is unknown, so no colour is guessed.

     - Parameters:
       - snapshot: The latest system snapshot.
       - settings: The user's settings, which hold the RAM threshold.
       - physicalMemoryBytes: Physical RAM, in bytes.
     - Returns: The accent for used RAM, or nil when it cannot be computed.
     */
    static func ramAccent(
        _ snapshot: SystemSnapshot,
        settings: MetricSettings,
        physicalMemoryBytes: UInt64
    ) -> ReadoutAccent? {
        guard snapshot.isSampled, let usedBytes = snapshot.memoryUsedBytes,
              let percent = RAMAlertLevel.usedPercent(
            usedBytes: usedBytes,
            physicalBytes: physicalMemoryBytes
        ) else { return nil }
        return RAMAlertLevel.level(usedPercent: percent, thresholdPercent: settings.autoCleanThresholdPercent)
    }

    /**
     Maps a battery row id to the detail toggle that controls it.

     - Parameters:
       - id: The row's identifier, such as "batt" or "lpm".
     - Returns: The detail that controls the row, or nil when no toggle controls it.
     */
    static func batteryDetail(forRowID id: String) -> BatteryDetail? {
        ReadoutRowID(rawValue: id)?.batteryDetail
    }

    private static func batteryRows(_ battery: BatteryReading) -> [ReadoutRow] {
        var rows: [ReadoutRow] = []
        if let percent = battery.currentPercent {
            rows.append(ReadoutRow(
                id: ReadoutRowID.charge.rawValue, collector: .battery,
                symbol: MetricSymbol.battery(percent: percent, charging: battery.isCharging),
                label: "Charge", value: "\(percent)%"
            ))
        }
        if let health = battery.healthPercent {
            rows.append(ReadoutRow(
                id: ReadoutRowID.health.rawValue, collector: .battery, symbol: "heart.fill",
                label: "Health", value: Format.roundedInt(health).map { "\($0)%" } ?? emptyValue
            ))
        }
        if let cycles = battery.cycleCount {
            rows.append(ReadoutRow(
                id: ReadoutRowID.cycles.rawValue, collector: .battery, symbol: "arrow.triangle.2.circlepath",
                label: "Cycles", value: "\(cycles)"
            ))
        }
        rows.append(ReadoutRow(
            id: ReadoutRowID.power.rawValue, collector: .battery,
            symbol: battery.isCharging ? "bolt.fill" : (battery.isOnACPower ? "powerplug.fill" : "battery.0percent"),
            label: "Power",
            value: battery.isCharging ? "Charging" : (battery.isOnACPower ? "AC power" : "On battery")
        ))
        rows.append(ReadoutRow(
            id: ReadoutRowID.lowPowerMode.rawValue, collector: .battery, symbol: "leaf.fill",
            label: "Low Power Mode", value: battery.isLowPowerMode ? "On" : "Off"
        ))
        if let watts = battery.powerWatts {
            rows.append(ReadoutRow(
                id: ReadoutRowID.flow.rawValue, collector: .battery,
                symbol: watts >= 0 ? "arrow.up.circle" : "arrow.down.circle",
                label: watts >= 0 ? "Charging" : "Discharging",
                value: Format.watts(watts)
            ))
        }
        if let minutes = battery.minutesRemaining {
            rows.append(ReadoutRow(
                id: ReadoutRowID.time.rawValue, collector: .battery, symbol: "clock",
                label: battery.isCharging ? "Time to full" : "Time left",
                value: Format.duration(minutes: minutes)
            ))
        }
        return rows
    }

    private static func accent(for level: MemoryPressureLevel) -> ReadoutAccent {
        switch level {
        case .normal: return .normal
        case .warning: return .warning
        case .critical: return .critical
        }
    }
}
