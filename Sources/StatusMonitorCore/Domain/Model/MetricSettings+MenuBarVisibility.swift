import Foundation

extension MetricSettings {
    /**
     Returns the priority for an item.

     - Parameter item: The item to get the priority for.
     - Returns: The priority the user chose, or the default when the user has not chosen one.
     */
    public func priority(for item: MetricItemID) -> MenuBarPriority {
        menuBarPriorities[item] ?? MenuBarPriorities.defaultPriority(for: item)
    }

    /**
     Reports whether an item should be shown in the menu bar now.

     Items whose collector the Mac lacks, or the user switched off, are never shown. Showing is separate from having a
     value yet: an item with no value shows its icon alone. RAM is merged into the CPU item, so it is never shown on its
     own. Its value appears on the CPU item when the user picks RAM.

     - Parameters:
       - item: The item to check.
       - capabilities: What the Mac supports.
     - Returns: True when the item should be shown.
     */
    public func isMenuBarItemVisible(_ item: MetricItemID, capabilities: MetricCapabilities) -> Bool {
        switch item {
        case .cpu:
            return showCPU
        case .ram:
            return false
        case .network:
            return showNetwork
        case .gpu:
            return isCollectorEnabled(.gpu, capabilities: capabilities) && !hiddenMenuBarItems.contains(.gpu)
        case .memoryPressure:
            return isCollectorEnabled(.memoryPressure, capabilities: capabilities)
                && !hiddenMenuBarItems.contains(.memoryPressure)
        case .disk:
            return isCollectorEnabled(.disk, capabilities: capabilities) && !hiddenMenuBarItems.contains(.disk)
        case .battery:
            return isCollectorEnabled(.battery, capabilities: capabilities)
                && !hiddenMenuBarItems.contains(.battery)
                && isBatteryDetailShown(.menuBarCharge)
        case .thermal:
            return isCollectorEnabled(.thermal, capabilities: capabilities) && !hiddenMenuBarItems.contains(.thermal)
        }
    }
}
