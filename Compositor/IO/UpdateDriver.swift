import AppKit

/// Local Chinese build updater stub (replaces Sparkle so auto-updates do not overwrite this localized build).
@MainActor final class LocalUpdater {
    func start() throws {}
    func checkForUpdates() {
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.7.2"
        let alert = NSAlert()
        alert.icon = NSApp.applicationIconImage
        alert.messageText = "当前为本地汉化版 Compositor \(version)"
        alert.informativeText = "为避免自动更新覆盖本地中文界面，已禁用 Sparkle 自动更新。如需升级，可基于最新官方源码重新编译汉化。"
        alert.addButton(withTitle: "好")
        alert.runModal()
    }
}
