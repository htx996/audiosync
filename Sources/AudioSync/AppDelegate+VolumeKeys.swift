import AppKit
import ApplicationServices

/// The keyboard's volume keys moving the master while AudioSync streams (S429).
extension AppDelegate {
    /// From every model update: the tap runs exactly while the keys are taken
    /// and macOS allows it. True while the switch waits on Accessibility access.
    func followVolumeKeys() -> Bool {
        followSystemOutputVolume()
        let trusted = volumeKeyTap != nil || AXIsProcessTrusted()
        let wanted = VolumeKeys.taken(switchOn: volumeKeys, streaming: engine.isRunning) && trusted
        if wanted, volumeKeyTap == nil, !volumeKeyTapRefused {
            volumeKeyTap = VolumeKeyTap(deliver: { [weak self] key in self?.volumeKeyPressed(key) },
                                        observe: { [weak self] key in self?.appModel.pressTrack(key.direction) })
            volumeKeyTapRefused = volumeKeyTap == nil
            DebugTrace.log("[AudioSync] volume keys: "
                           + (volumeKeyTapRefused ? "macOS refused the event tap" : "the event tap takes the volume keys"))
        } else if !wanted {
            volumeKeyTapRefused = false
            if let tap = volumeKeyTap {
                tap.stop()
                volumeKeyTap = nil
                DebugTrace.log("[AudioSync] volume keys: the event tap gave the volume keys back")
            }
        }
        return volumeKeys && !trusted
    }

    /// Follow Control Center and other changes to the default output even
    /// when the keyboard event tap is unavailable. Establish a baseline on
    /// start/device change; never overwrite the user's saved master at launch.
    private func followSystemOutputVolume() {
        guard volumeKeys, engine.isRunning else {
            systemVolumeFollowTimer?.invalidate()
            systemVolumeFollowTimer = nil
            systemVolumeSample = nil
            return
        }
        guard systemVolumeFollowTimer == nil else { return }
        sampleSystemOutputVolume(apply: false)
        let timer = Timer(timeInterval: 0.25, repeats: true) { [weak self] _ in
            self?.sampleSystemOutputVolume(apply: true)
        }
        RunLoop.main.add(timer, forMode: .common)
        systemVolumeFollowTimer = timer
    }

    func sampleSystemOutputVolume(apply: Bool) {
        guard volumeKeys, engine.isRunning, let device = devices.defaultOutputDevice() else {
            systemVolumeSample = nil
            return
        }
        let reading = deviceVolumes.read(device.id)
        guard let volume = reading.volume, volume.isFinite else {
            systemVolumeSample = nil
            return
        }
        let muted = reading.muted == true
        let previous = systemVolumeSample
        systemVolumeSample = (device.uid, volume, muted)
        guard apply, let previous, previous.uid == device.uid,
              abs(previous.volume - volume) > 0.0001 || previous.muted != muted else { return }
        setMasterVolume(muted ? 0 : volume * 100, by: .system)
    }

    func setVolumeKeys(_ on: Bool) {
        guard on != volumeKeys else { return }
        volumeKeys = on
        DebugTrace.log("[AudioSync] volume keys: Volume Keys Control AudioSync turned \(on ? "on" : "off")")
        pushModel()
    }

    /// At a stream start with the switch on: the Accessibility explanation,
    /// offered in the window and the panel rather than as an alert, since
    /// the stream is already playing.
    func offerVolumeKeysAccess() {
        guard volumeKeys, !permissions.explained.contains(.accessibility), !AXIsProcessTrusted() else { return }
        _ = permissionAllows(.accessibility, state: .notAsked, origin: .automatic)
    }

    /// macOS's own prompt, which leads to the Accessibility pane.
    func askAccessibility() {
        _ = AXIsProcessTrustedWithOptions(["AXTrustedCheckOptionPrompt": true] as CFDictionary)
    }

    private func volumeKeyPressed(_ key: VolumeKeys.Key) {
        guard volumeKeyTap != nil else { return }   // queued before the keys went back
        appModel.volumeKey(key)
        levelPopup.show(masterVolume)
    }
}
