import AppKit

/// Menu-bar-only app: shows an eject icon when there's something ejectable
/// mounted (external volumes, mounted .dmg images), and hides itself otherwise.
final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private var statusItem: NSStatusItem!
    private var ejectableURLs: [URL] = []
    private var isMenuTracking = false

    private let volumeResourceKeys: [URLResourceKey] = [
        .volumeNameKey,
        .volumeIsEjectableKey,
        .volumeIsRemovableKey,
        .volumeIsRootFileSystemKey,
        .volumeIsInternalKey,
        .volumeIsLocalKey,
    ]

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        let icon = NSImage(systemSymbolName: "eject.fill", accessibilityDescription: "Eject")
        icon?.isTemplate = true
        statusItem.button?.image = icon

        let menu = NSMenu()
        menu.delegate = self
        statusItem.menu = menu

        let center = NSWorkspace.shared.notificationCenter
        center.addObserver(self, selector: #selector(volumesChanged), name: NSWorkspace.didMountNotification, object: nil)
        center.addObserver(self, selector: #selector(volumesChanged), name: NSWorkspace.didUnmountNotification, object: nil)
        center.addObserver(self, selector: #selector(volumesChanged), name: NSWorkspace.didRenameVolumeNotification, object: nil)

        refresh()
    }

    @objc private func volumesChanged(_ note: Notification) {
        guard note.name == NSWorkspace.didUnmountNotification else {
            refresh()
            return
        }

        // When a drive is unplugged without being ejected, this notification
        // can arrive before mountedVolumeURLs stops listing the volume, so a
        // plain refresh would still see it and leave the icon up. Drop the
        // unmounted volume explicitly, then re-check once the system's view
        // has had a moment to settle.
        let unmountedURL = note.userInfo?[NSWorkspace.volumeURLUserInfoKey] as? URL
        refresh(excluding: unmountedURL)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            self?.refresh()
        }
    }

    private func findEjectableVolumes() -> [URL] {
        guard let volumes = FileManager.default.mountedVolumeURLs(
            includingResourceValuesForKeys: volumeResourceKeys,
            options: [.skipHiddenVolumes]
        ) else {
            return []
        }

        return volumes.filter { url in
            guard let values = try? url.resourceValues(forKeys: Set(volumeResourceKeys)) else {
                return false
            }
            if values.volumeIsRootFileSystem == true {
                return false
            }
            // Ejectable/removable describe the media, so they're false for
            // external drives with fixed media (USB SSDs, NVMe enclosures).
            // Finder shows an eject button for those because the device is
            // external, so match that. Requiring local excludes network shares.
            return values.volumeIsEjectable == true
                || values.volumeIsRemovable == true
                || (values.volumeIsInternal == false && values.volumeIsLocal == true)
        }.sorted { lhs, rhs in
            volumeName(for: lhs) < volumeName(for: rhs)
        }
    }

    private func volumeName(for url: URL) -> String {
        (try? url.resourceValues(forKeys: [.volumeNameKey]).volumeName) ?? url.lastPathComponent
    }

    private func refresh(excluding excludedURL: URL? = nil) {
        ejectableURLs = findEjectableVolumes()
        if let excludedPath = excludedURL?.standardizedFileURL.path {
            ejectableURLs.removeAll { $0.standardizedFileURL.path == excludedPath }
        }
        // Changing isVisible while the button is mid-click (e.g. the menu it
        // owns is currently being tracked on screen) can leave the status
        // bar button's highlight state stuck, since its NSStatusBarButton
        // never gets a clean mouseUp/menu-close teardown. Defer the
        // visibility change until the menu closes; see menuDidClose below.
        guard !isMenuTracking else { return }
        statusItem.isVisible = !ejectableURLs.isEmpty
        statusItem.button?.isHighlighted = false
    }

    func menuWillOpen(_ menu: NSMenu) {
        isMenuTracking = true
    }

    func menuDidClose(_ menu: NSMenu) {
        isMenuTracking = false
        refresh()
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        ejectableURLs = findEjectableVolumes()
        menu.removeAllItems()

        for url in ejectableURLs {
            let item = NSMenuItem(title: volumeName(for: url), action: #selector(eject(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = url
            menu.addItem(item)
        }

        if !ejectableURLs.isEmpty {
            menu.addItem(NSMenuItem.separator())
        }
        // Shown disabled, purely informational (handy for bug reports).
        // Falls back to "dev" when run as a bare binary outside the .app.
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "dev"
        let versionItem = NSMenuItem(title: "Ejectamundo \(version)", action: nil, keyEquivalent: "")
        versionItem.isEnabled = false
        menu.addItem(versionItem)
        menu.addItem(NSMenuItem(title: "Quit Ejectamundo", action: #selector(quit), keyEquivalent: ""))
    }

    @objc private func eject(_ sender: NSMenuItem) {
        guard let url = sender.representedObject as? URL else { return }
        do {
            try NSWorkspace.shared.unmountAndEjectDevice(at: url)
        } catch {
            let alert = NSAlert(error: error)
            alert.messageText = "Couldn't eject \(volumeName(for: url))"
            alert.runModal()
        }
        refresh()
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }
}

let delegate = AppDelegate()
let app = NSApplication.shared
app.delegate = delegate
app.run()
