import Foundation

extension MetricSettings {
    /**
     Returns the config for an item.

     - Parameter item: The item to get the config for.
     - Returns: The user's config for the item, or its default when the user has not set one. A stored style that the
       item does not allow is replaced by the item's default style.
     */
    public func itemConfig(for item: MetricItemID) -> MenuBarItemConfig {
        guard var config = menuBarItemConfigs[item] else { return MenuBarItemConfig.defaults(for: item) }
        if !MenuBarItemConfig.allowedStyles(for: item).contains(config.style) {
            config.style = MenuBarItemConfig.defaults(for: item).style
        }
        return config
    }
}
