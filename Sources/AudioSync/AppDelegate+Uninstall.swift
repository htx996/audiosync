import AppKit
import ServiceManagement
import Darwin

extension AppDelegate {
    /// No helper, privilege escalation, shell deletion, or writes to other apps.
    /// The running app bundle and its own data are the only removal targets.
    @objc func uninstallAudioSync(_ sender: Any?) {
        let fm = FileManager.default
        let bundle = Bundle.main
        let app = bundle.bundleURL.standardizedFileURL
        let id = "io.github.yassersutojoyo.audiosync"
        let home = fm.homeDirectoryForCurrentUser.standardizedFileURL
        let allowedParents = [URL(fileURLWithPath: "/Applications", isDirectory: true),
                              home.appendingPathComponent("Applications", isDirectory: true)]
        guard bundle.bundleIdentifier == id, app.pathExtension == "app",
              allowedParents.contains(where: { app.deletingLastPathComponent().path == $0.path }),
              app.resolvingSymlinksInPath().path == app.path else {
            let alert = NSAlert()
            alert.messageText = text.uninstallTitle
            alert.informativeText = text.uninstallInstallFirst
            alert.runModal()
            return
        }
        let confirm = NSAlert()
        confirm.alertStyle = .warning
        confirm.messageText = text.uninstallApp
        confirm.informativeText = text.uninstallConfirm
        confirm.addButton(withTitle: text.cancel)
        confirm.addButton(withTitle: text.uninstallProceed)
        guard confirm.runModal() == .alertSecondButtonReturn else { return }

        var failures: [String] = []
        if SMAppService.mainApp.status == .enabled || SMAppService.mainApp.status == .requiresApproval {
            do { try SMAppService.mainApp.unregister() }
            catch { failures.append(text.uninstallLoginFailed + " " + error.localizedDescription) }
        }
        // Quit first: teardown restores local device volume and closes stores.
        runQuitSteps()
        DebugTrace.flush()

        // Do not touch other apps, even when the media provider reads their caches.
        let library = home.appendingPathComponent("Library", isDirectory: true)
        let paths = [
            library.appendingPathComponent("Application Support/AudioSync"),
            library.appendingPathComponent("Caches/" + id),
            library.appendingPathComponent("Saved Application State/" + id + ".savedState"),
            library.appendingPathComponent("HTTPStorages/" + id),
            library.appendingPathComponent("WebKit/" + id),
            library.appendingPathComponent("Logs/AudioSync")
        ]
        UserDefaults.standard.removePersistentDomain(forName: id)
        _ = UserDefaults.standard.synchronize()
        for url in paths where fm.fileExists(atPath: url.path) {
            // Refuse an unexpected symlink in an ancestor; moving a symlink
            // itself is safe but following its parent could affect another app.
            let parent = url.deletingLastPathComponent()
            guard parent.resolvingSymlinksInPath().path == parent.path else {
                failures.append(url.path)
                continue
            }
            do { try fm.trashItem(at: url, resultingItemURL: nil) }
            catch { failures.append(url.path + ": " + error.localizedDescription) }
        }
        let log = URL(fileURLWithPath: DebugTrace.path)
        if let attrs = try? fm.attributesOfItem(atPath: log.path),
           (attrs[.ownerAccountID] as? NSNumber)?.uint32Value == getuid(),
           attrs[.type] as? FileAttributeType == .typeRegular {
            do { try fm.removeItem(at: log) }
            catch { failures.append(log.path + ": " + error.localizedDescription) }
        }
        do { try fm.trashItem(at: app, resultingItemURL: nil) }
        catch { failures.append(app.path + ": " + error.localizedDescription) }
        if !failures.isEmpty {
            let alert = NSAlert()
            alert.alertStyle = .warning
            alert.messageText = text.uninstallFailed
            alert.informativeText = failures.joined(separator: "\n")
            alert.runModal()
        }
        NSApp.terminate(nil)
    }
}
