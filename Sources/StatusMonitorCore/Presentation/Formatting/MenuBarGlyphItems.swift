import Foundation

/// Glyph builders for the CPU, RAM, GPU, memory pressure, temperature and battery items.
enum MenuBarGlyphItems {
    /**
     Builds the glyph for the CPU item in CPU percent mode.

     - Parameters:
       - inputs: The renderer inputs.
     - Returns: The glyph for the current style.
     */
    static func cpu(_ inputs: MenuBarGlyphInputs) -> MenuBarGlyph? {
        let used = inputs.snapshot.cpuPercent
        let alert = inputs.isAlert(used)
        let shown = inputs.cpuBasis.percent(fromUsed: used)
        let text = Format.percent(shown)
        switch inputs.style {
        case .bars:
            return .bars(symbol: MetricSymbol.cpu, levels: inputs.shownLevels(.cpu, basis: inputs.cpuBasis),
                         alert: alert)
        case .sparkline:
            return .sparkline(symbol: MetricSymbol.cpu, levels: inputs.shownLevels(.cpu, basis: inputs.cpuBasis),
                              value: text, alert: alert)
        case .ring:
            return .ring(symbol: MetricSymbol.cpu, fraction: shown / 100, value: text, alert: alert)
        default:
            return .text(symbol: MetricSymbol.cpu, value: text, alert: alert)
        }
    }

    /**
     Builds the CPU item in RAM mode, showing RAM in the chosen unit and basis.

     The value is coloured by the RAM threshold. The CPU icon stays.

     - Parameters:
       - inputs: The renderer inputs.
     - Returns: The glyph, or nil until the Mac's physical memory is known.
     */
    static func cpuMemory(_ inputs: MenuBarGlyphInputs) -> MenuBarGlyph? {
        guard let usedBytes = inputs.snapshot.memoryUsedBytes else {
            return .level(symbol: MetricSymbol.cpu, value: ReadoutBuilder.emptyValue, accent: .normal)
        }
        guard let percent = inputs.ramUsedPercent else { return nil }
        let accent = RAMAlertLevel.level(usedPercent: percent, thresholdPercent: inputs.ramThresholdPercent)
        return .level(
            symbol: MetricSymbol.cpu,
            value: inputs.ramValueText(usedBytes: usedBytes, usedPercent: percent),
            accent: accent
        )
    }

    /**
     Builds the RAM item.

     The ring style shows a percentage. The other styles use the chosen RAM unit. Every style follows the RAM basis,
     used or free. Its colour follows the used-RAM threshold: orange within 10 points below it, red at it.

     - Parameters:
       - inputs: The renderer inputs.
     - Returns: The glyph for the current style, or nil until the Mac's physical memory is known.
     */
    static func ram(_ inputs: MenuBarGlyphInputs) -> MenuBarGlyph? {
        guard let usedBytes = inputs.snapshot.memoryUsedBytes else {
            return .level(symbol: MetricSymbol.memory, value: ReadoutBuilder.emptyValue, accent: .normal)
        }
        guard let percent = inputs.ramUsedPercent else { return nil }
        let alert = inputs.isAlert(percent)
        let text = inputs.ramValueText(usedBytes: usedBytes, usedPercent: percent)
        switch inputs.style {
        case .ring:
            return .ring(symbol: MetricSymbol.memory, fraction: inputs.ramBasis.percent(fromUsed: percent) / 100,
                         value: inputs.ramPercentText(usedPercent: percent), alert: alert)
        case .sparkline:
            return .sparkline(symbol: MetricSymbol.memory, levels: inputs.shownLevels(.ram, basis: inputs.ramBasis),
                              value: text, alert: alert)
        default:
            let accent = RAMAlertLevel.level(usedPercent: percent, thresholdPercent: inputs.ramThresholdPercent)
            return .level(symbol: MetricSymbol.memory, value: text, accent: accent)
        }
    }

    /**
     Builds the GPU item.

     - Parameters:
       - inputs: The renderer inputs.
     - Returns: The glyph for the current style, or nil when there is no GPU reading.
     */
    static func gpu(_ inputs: MenuBarGlyphInputs) -> MenuBarGlyph? {
        guard let gpu = inputs.snapshot.gpu else { return nil }
        let value = gpu.utilizationPercent
        let alert = inputs.isAlert(value)
        switch inputs.style {
        case .ring:
            return .ring(symbol: MetricSymbol.gpu, fraction: value / 100, value: Format.percent(value), alert: alert)
        case .sparkline:
            return .sparkline(symbol: MetricSymbol.gpu, levels: inputs.levels(.gpu, percentScale: true),
                              value: Format.percent(value), alert: alert)
        default:
            return .label(title: "GPU", value: Format.percent(value), alert: alert)
        }
    }

    /**
     Builds the memory pressure item.

     Icon only by default. Its value style shows the level's label.

     - Parameters:
       - inputs: The renderer inputs.
     - Returns: The glyph, or nil when there is no memory pressure reading.
     */
    static func memoryPressure(_ inputs: MenuBarGlyphInputs) -> MenuBarGlyph? {
        guard let level = inputs.snapshot.memoryPressure else { return nil }
        if inputs.style == .icon {
            return .pressure(symbol: MetricSymbol.memoryPressure, level: level)
        }
        return .text(symbol: MetricSymbol.memoryPressure, value: level.label, alert: level != .normal)
    }

    /**
     Builds the temperature item.

     - Parameters:
       - inputs: The renderer inputs.
     - Returns: The glyph for the current style, or nil when there is no CPU temperature.
     */
    static func thermal(_ inputs: MenuBarGlyphInputs) -> MenuBarGlyph? {
        guard let temperature = inputs.snapshot.thermal?.cpuTemperatureC else { return nil }
        let alert = inputs.isAlert(temperature)
        if inputs.style == .ring {
            return .ring(symbol: MetricSymbol.thermal, fraction: min(1, temperature / 110),
                         value: degrees(temperature), alert: alert)
        }
        return .text(symbol: MetricSymbol.thermal, value: degrees(temperature), alert: alert)
    }

    /**
     Formats a temperature as degrees with no unit letter, such as "54°".

     The popover keeps "°C".

     - Parameters:
       - celsius: The temperature, in degrees Celsius.
     - Returns: The temperature rounded to a whole degree, with the degree sign, or "--" when it is not finite.
     */
    static func degrees(_ celsius: Double) -> String {
        guard let whole = Format.roundedInt(celsius) else { return ReadoutBuilder.emptyValue }
        return "\(whole)°"
    }

    /**
     Builds the battery item.

     The battery never alerts, because the bar has no battery threshold.

     - Parameters:
       - inputs: The renderer inputs.
     - Returns: The glyph for the current style, or nil when there is no battery charge reading.
     */
    static func battery(_ inputs: MenuBarGlyphInputs) -> MenuBarGlyph? {
        guard let battery = inputs.snapshot.battery, let percent = battery.currentPercent else { return nil }
        let symbol = MetricSymbol.battery(percent: percent, charging: battery.isCharging)
        if inputs.style == .ring {
            return .ring(symbol: symbol, fraction: Double(percent) / 100, value: "\(percent)%", alert: false)
        }
        return .text(symbol: symbol, value: "\(percent)%", alert: false)
    }
}
