import Foundation
import CAudioSyncCore

/// Every user-facing string in one place, so a translation can be added later
/// without hunting through view code.
///
/// Fork localization: English is the fallback and zh-Hans resources are
/// bundled for the macOS app. Dynamic messages use the same selected language.
/// System permission descriptions use InfoPlist.strings.
///
/// Engine code never builds user-facing text: it reports typed reasons
/// (`SourceCapture.CaptureError`, `AirPlayPairing.Reason`) that are mapped
/// to messages here. Raw Swift errors and OSStatus codes go to the debug log only.
/// A speaker row's short status, its popover's title and text, and the
/// popover's secondary last line (ROW-STATUS-SET). No detail: no info button.
struct RowStatus: Equatable {
    let word: String
    let title: String
    let detail: String?
    let aside: String?
}

struct UIStrings {

    // A restart applies the selected language consistently to all windows and menus.
    static let launchLanguage: String = {
        let choice = UserDefaults.standard.string(forKey: "AudioSyncLanguage") ?? "system"
        return ["system", "zh-Hans", "en"].contains(choice) ? choice : "system"
    }()
    static func resolvedLanguage(selection: String, preferred: [String]) -> String {
        if selection == "zh-Hans" || selection == "en" { return selection }
        for identifier in preferred {
            let language = identifier.replacingOccurrences(of: "_", with: "-").lowercased()
            if language == "en" || language.hasPrefix("en-") { return "en" }
            if language == "zh" || language.hasPrefix("zh-hans") || language == "zh-cn" || language.hasPrefix("zh-cn-") || language == "zh-sg" || language.hasPrefix("zh-sg-") { return "zh-Hans" }
            if language.hasPrefix("zh-") { continue }
        }
        return "en"
    }
    private static let activeLanguage = resolvedLanguage(selection: launchLanguage, preferred: Locale.preferredLanguages)
    private static let chineseBundle: Bundle? = {
        guard activeLanguage == "zh-Hans", let path = Bundle.main.path(forResource: "zh-Hans", ofType: "lproj") else { return nil }
        return Bundle(path: path)
    }()
    // Overrides are only used by the localization regression suite; production
    // always uses the language selected at launch and the shipped resources.
    var languageOverride: String? = nil
    var localizationBundleOverride: Bundle? = nil
    var isSimplifiedChinese: Bool { (languageOverride ?? Self.activeLanguage) == "zh-Hans" }
    private func translated(_ english: @autoclosure () -> String, _ chinese: @autoclosure () -> String) -> String {
        isSimplifiedChinese ? chinese() : english()
    }
    private func localized(_ key: String, _ english: String) -> String {
        guard isSimplifiedChinese else { return english }
        return (localizationBundleOverride ?? Self.chineseBundle)?.localizedString(forKey: key, value: english, table: nil) ?? english
    }
    var languageTitle: String { localized("languageTitle", "Language") }
    var languageRestart: String { localized("languageRestart", "Quit and reopen AudioSync to apply the language.") }
    var languageSystem: String { localized("languageSystem", "Match System") }
    var languageQuitToApply: String { localized("languageQuitToApply", "Quit to Apply Language") }

    /// How numbers such as percentages are written: the user's locale (the
    /// logic suite fixes one).
    var locale = Locale.autoupdatingCurrent
    /// Whether this build checks for updates, so the Guide names Check for
    /// Updates… only when the app menu has it.
    var updatesOn = false

    // MARK: Main window

    let appName = "AudioSync"
    let mainWindowTitle = "AudioSync"
    var streamingSwitch: String { localized("streamingSwitch", "Streaming") }
    var turnOn: String { localized("turnOn", "Turn On") }
    var turnOff: String { localized("turnOff", "Turn Off") }
    var on: String { localized("on", "On") }
    var off: String { localized("off", "Off") }
    /// A speaker's accessibility value while it waits for streaming to start.
    var willPlay: String { localized("willPlay", "Will play") }
    /// Tooltip on a speaker that waits for streaming to start.
    var willPlayHelp: String { localized("willPlayHelp", "Plays when streaming starts. Click to start streaming.") }
    var statusOff: String { localized("statusOff", "Off") }
    var retry: String { localized("retry", "Retry") }
    var retryAirPlayHelp: String { localized("retryAirPlayHelp", "Start AirPlay again") }
    /// AudioSync's own AirPlay sender stopped after an internal error; shown
    /// in place of the AirPlay speakers, with Retry.
    var nativeAirPlayFailed: String { localized("nativeAirPlayFailed", "AirPlay stopped after an internal error. Click Retry to start it again. If it keeps happening, restart AudioSync.") }
    var alertOK: String { localized("alertOK", "OK") }
    var guideTitle: String { localized("guideTitle", "AudioSync Guide") }
    var refreshDevices: String { localized("refreshDevices", "Refresh Devices") }
    var showVirtualDevices: String { localized("showVirtualDevices", "Show Virtual Devices") }
    var volumeKeys: String { localized("volumeKeys", "Volume Keys Control AudioSync") }
    var volumeKeysOn: String { localized("volumeKeysOn", "While streaming is on, volume keys and changes to the Mac's default output volume control AudioSync's master volume.") }
    var volumeKeysOff: String { localized("volumeKeysOff", "When this is off, they change the Mac's volume as usual.") }
    var volumeKeysNeedAccess: String { localized("volumeKeysNeedAccess", "Keyboard interception needs Accessibility access. System output volume changes can still control the master.") }
    /// The label of the level pop-up a volume key shows.
    var volumePopupName: String { localized("volumePopupName", "AudioSync master volume") }
    func volumePopupLevel(_ level: Double) -> String { "\(Int(level.rounded()))%" }
    var appearance: String { localized("appearance", "Appearance") }
    func appearanceName(_ choice: AppAppearance) -> String {
        switch choice {
        case .system: return localized("appearanceSystem", "Match System")
        case .light: return localized("appearanceLight", "Light")
        case .dark: return localized("appearanceDark", "Dark")
        }
    }
    var masterVolumeTitle: String { localized("masterVolumeTitle", "Master Volume") }
    var moreOptions: String { localized("moreOptions", "Options") }
    /// VoiceOver hint of the gear, a plain button that opens an AppKit menu.
    var moreOptionsHint: String { localized("moreOptionsHint", "Opens a menu of options") }
    var dismissNotice: String { localized("dismissNotice", "Dismiss Notice") }
    /// VoiceOver name of a notice's close button: several notices can show at once.
    func dismissNotice(_ title: String) -> String { translated("Dismiss: \(title)", "关闭：\(title)") }
    /// A notice's `shortName`: Windows' words for the same notice, with the
    /// Mac's names for its settings.
    var noSpeakerNoticeName: String { localized("noSpeakerNoticeName", "no speaker on") }
    func sourceQuitNoticeName(_ app: String) -> String { translated("\(app) quit", "\(app) 已退出") }
    func switchFailedNoticeName(_ new: String) -> String { translated("\(new) didn't start", "\(new) 未能启动") }
    var microphoneNoticeName: String { localized("microphoneNoticeName", "microphone access blocked") }
    var waitingForAudioNoticeName: String { localized("waitingForAudioNoticeName", "waiting for audio") }
    func speakerFailedNoticeName(_ speaker: String) -> String { translated("\(speaker) didn't start, turned off", "\(speaker) 启动失败，已关闭") }
    func speakerLostNoticeName(_ speaker: String) -> String { translated("\(speaker) disconnected", "\(speaker) 已断开连接") }
    func speakerBusyNoticeName(_ speaker: String) -> String { translated("\(speaker) in use", "\(speaker) 正在使用中") }
    func speakerStrugglingNoticeName(_ speaker: String) -> String { translated("\(speaker) is struggling", "\(speaker) 连接不稳定") }
    func pairFirstNoticeName(_ speaker: String) -> String { translated("\(speaker) stayed off", "\(speaker) 保持关闭") }
    /// An AirPlay or Google Cast speaker that is off.
    func cantPlayNoticeName(_ speaker: String) -> String { translated("\(speaker) can't play", "\(speaker) 无法播放") }
    var airPlayStoppedNoticeName: String { localized("airPlayStoppedNoticeName", "AirPlay stopped") }
    var ptpPortsNoticeName: String { localized("ptpPortsNoticeName", "PTP ports in use") }
    var pairingsNotSavedNoticeName: String { localized("pairingsNotSavedNoticeName", "pairings not saved") }
    var pairingsIgnoredNoticeName: String { localized("pairingsIgnoredNoticeName", "pairings reset") }
    func airPlayAheadNoticeName(_ castSpeaker: String) -> String { translated("AirPlay ahead of \(castSpeaker)", "AirPlay 领先于 \(castSpeaker)") }
    var groupsBecameZonesNoticeName: String { localized("groupsBecameZonesNoticeName", "groups became zones") }
    var presetLeftOffNoticeName: String { localized("presetLeftOffNoticeName", "some speakers stayed off") }
    func launchAtLoginNoticeName(turningOn on: Bool) -> String {
        on ? translated("launch at login failed", "登录时启动失败") : translated("launch at login still on", "登录时启动仍开启")
    }
    var loginItemOffNoticeName: String { localized("loginItemOffNoticeName", "login item turned off") }
    /// `streamingStartMessage(for:input:)`'s; `input` names the input device.
    /// Nil where Windows has no such notice.
    func streamingStartNoticeName(for error: Error, input: String) -> String? {
        guard let reason = error as? SourceCapture.CaptureError else {
            return error is StreamEngine.StartError ? nil : captureFailedNoticeName
        }
        switch reason {
        case .appNotRunning(let bundleID): return "\(SourceApps.name(for: bundleID)) \(sourceNotRunningNote)"
        case .appsNotRunning(let bundleIDs): return "\(listed(bundleIDs.map(SourceApps.name(for:)))) \(sourceNotRunningNote)"
        case .inputNotFound, .inputDisconnected: return translated("\(input) not connected", "\(input) 未连接")
        case .inputHandsFree: return nil
        default: return captureFailedNoticeName
        }
    }
    /// `sourceStopped(_:input:)`'s, the same way.
    func sourceStoppedNoticeName(_ error: SourceCapture.CaptureError, input: String) -> String? {
        switch error {
        case .inputDisconnected, .inputNotFound: return translated("\(input) was disconnected, streaming stopped", "\(input) 已断开，串流已停止")
        case .inputHandsFree: return nil
        case .appNotRunning(let bundleID): return sourceQuitNoticeName(SourceApps.name(for: bundleID))
        default: return translated("capture stopped", "音频捕获已停止")
        }
    }
    private var captureFailedNoticeName: String { localized("captureFailedNoticeName", "capture didn't start") }
    var dismissAllNotices: String { localized("dismissAllNotices", "Dismiss All") }
    var previousTrack: String { localized("previousTrack", "Previous Track") }
    var nextTrack: String { localized("nextTrack", "Next Track") }
    var shuffle: String { localized("shuffle", "Shuffle") }
    var repeatMode: String { localized("repeatMode", "Repeat") }
    /// The repeat button's state when it repeats the one song.
    var repeatOne: String { localized("repeatOne", "One") }
    var play: String { localized("play", "Play") }
    var pause: String { localized("pause", "Pause") }
    /// What AirPlay speakers with a screen, such as a TV, show while AudioSync
    /// doesn't know what is playing: AudioSync's name as the title, the source's name as the source
    /// picker shows it as the artist (`receiverUnnamedSource` when there is no
    /// name to show) and `receiverAlbum` as the album. None of them may be
    /// blank: a TV may then show no text at all.
    var receiverUntitled: String { appName }
    var receiverUnnamedSource: String { localized("receiverUnnamedSource", "Live audio") }
    var receiverAlbum: String { localized("receiverAlbum", "From your Mac") }
    /// A delay field's placeholder while it is empty; its VoiceOver label
    /// (`delayFieldLabel`) says what the number is.
    let delayFieldPlaceholder = "0"
    /// `name`: the row's own delay label, such as "Kitchen delay".
    func delayFieldLabel(_ name: String) -> String { translated("\(name) in milliseconds", "\(name)（毫秒）") }
    /// Under a delay field while it holds typing not yet applied; also the
    /// field's VoiceOver hint then.
    var delayDraftHint: String { localized("delayDraftHint", "Press Return to apply") }
    /// Under a delay field, in place of `delayDraftHint`, while it holds a
    /// number out of the delay's range; also the field's VoiceOver hint then.
    func delayOutOfRange(lowest: String, highest: String, applies: String) -> String {
        translated("\(lowest) to \(highest) \(millisecondsUnit). Return sets \(applies).", "范围为 \(lowest) 至 \(highest) \(millisecondsUnit)。按回车键设置为 \(applies)。")
    }
    /// Under a delay field, for a moment, after it blocked a keystroke it
    /// can't take; VoiceOver announces it.
    var delayFieldTakes: String { localized("delayFieldTakes", "Digits only, + or − first") }
    func statusStreaming(speakers: Int) -> String {
        if isSimplifiedChinese { return speakers == 0 ? "正在串流" : "正在向 \(speakers) 个扬声器串流" }
        switch speakers {
        case 0: return "Streaming"
        case 1: return "Streaming to 1 speaker"
        default: return "Streaming to \(speakers) speakers"
        }
    }

    /// The link under the newest notice in the menu bar panel to the window
    /// that lists the others.
    func moreNotices(_ count: Int) -> String {
        if isSimplifiedChinese { return "另有 \(count) 条通知…" }; return count == 1 ? "1 more notice…" : "\(count) more notices…"
    }

    /// The menu bar icon's accessibility value while notices wait.
    func noticesWaiting(_ count: Int) -> String {
        if isSimplifiedChinese { return "\(count) 条通知" }; return count == 1 ? "1 notice" : "\(count) notices"
    }

    /// The menu bar icon's accessibility value: streaming on or off, the
    /// speakers switched on, then the notices waiting.
    func statusItemValue(running: Bool, speakers: Int, notices: Int) -> String {
        if isSimplifiedChinese { return "\(streamingSwitch) \(running ? on : off)，\(speakers) 个扬声器已开启" + (notices > 0 ? "，\(noticesWaiting(notices))" : "") }
        let streaming = streamingSwitch + " " + (running ? on : off).lowercased() + ", "
            + (speakers == 0 ? "no speaker on" : speakers == 1 ? "1 speaker on" : "\(speakers) speakers on")
        return notices > 0 ? streaming + ", " + noticesWaiting(notices) : streaming
    }

    /// The menu bar icon's tooltip: the app's name, then what VoiceOver reads
    /// as its value, as the Windows tray tooltip does.
    func statusItemTooltip(running: Bool, speakers: Int, notices: Int) -> String {
        appName + ": " + statusItemValue(running: running, speakers: speakers, notices: notices)
    }

    /// VoiceOver's action on the menu bar icon that opens its right-click menu.
    var statusItemShowMenu: String { localized("statusItemShowMenu", "Show Menu") }
    func speakerOptions(name: String) -> String { translated("Options for \(name)", "\(name) 的选项") }
    func presetOptions(name: String) -> String { translated("Options for \(name)", "\(name) 的选项") }

    /// A speaker's (or group's) accessibility value.
    func value(_ state: SpeakerState) -> String {
        switch state {
        case .off: return off
        case .willPlay: return willPlay
        case .playing: return on
        }
    }

    /// A speaker row's accessibility value: its state, then that it is off
    /// the network or that another device took it.
    func rowValue(_ state: SpeakerState, offline: Bool, taken: Bool = false) -> String {
        let read = offline ? value(state) + ", " + notOnNetwork : value(state)
        guard taken, case .playing = state else { return read }
        return read + ", " + inUseByAnotherDevice
    }

    /// What clicking a speaker (or group) does, as its tooltip.
    func help(_ state: SpeakerState) -> String {
        switch state {
        case .off: return turnOn
        case .willPlay: return willPlayHelp
        case .playing: return turnOff
        }
    }

    /// A speaker's (or group's) VoiceOver hint: its note, if any, then what a
    /// click does while it waits for streaming to start. Off the network is
    /// left out, since the row's value (`rowValue`) says it.
    func rowHint(_ state: SpeakerState, note: String?) -> String {
        [note == notOnNetwork ? nil : note, state == .willPlay ? willPlayHelp : nil]
            .compactMap { $0 }
            .joined(separator: ". ")
    }

    /// The note next to an AirPlay speaker that can't simply play; nil when it can.
    func availability(_ a: SpeakerAvailability) -> String? {
        switch a {
        case .open: return nil
        case .needsCode: return translated("Asks for a code", "需要配对码")
        case .codeEveryTime: return translated("Asks for a code every time", "每次连接都需要配对码")
        case .cantPlay(.needsPairing): return translated("Pairing not supported yet", "暂不支持配对")
        case .cantPlay(.airPlay2Only): return translated("AirPlay 2 is off", "AirPlay 2 已关闭")
        case .cantPlay: return translated("Not supported", "不支持")
        }
    }

    /// Tooltip for that note.
    func availabilityHelp(_ a: SpeakerAvailability) -> String? {
        switch a {
        case .open, .cantPlay: return nil
        case .needsCode:
            return translated("This speaker asks for a code or password. AudioSync asks you for it when you turn the speaker on.", "此扬声器需要配对码或密码。开启时 AudioSync 会提示输入。")
        case .codeEveryTime:
            return translated("Asks for a code each time, so auto-connect leaves it off.\nTurn it on to enter the code.", "每次连接都需要配对码，因此自动连接时保持关闭。\n开启后输入配对码。")
        }
    }
    func volume(of name: String) -> String { isSimplifiedChinese ? "\(name) 音量" : "\(name) volume" }
    /// A 0–100 volume as shown next to its slider and read by VoiceOver.
    func volumeValue(_ volume: Double) -> String { "\(Int(volume.rounded()))" }
    /// A delay in whole milliseconds, the unit the sync field and steps use.
    func delayValue(ms: Double) -> String { "\(Int(ms.rounded())) \(millisecondsUnit)" }
    /// An offset relative to the reference in whole ms, with its sign, as its
    /// field shows it: "+150", "−250", "0" (S181).
    func offsetNumber(_ ms: Double) -> String {
        let n = Int(ms.rounded())
        return n > 0 ? "+\(n)" : n < 0 ? "−\(-n)" : "0"
    }
    /// An offset as its speaker's row shows it and VoiceOver reads it: "+150 ms".
    func offsetValue(ms: Double) -> String { "\(offsetNumber(ms)) \(millisecondsUnit)" }
    func delay(of name: String) -> String { isSimplifiedChinese ? "\(name) 延迟" : "\(name) delay" }
    /// VoiceOver, as a delay applies while its panel is open: "Desk delay set to +150 ms".
    func delaySet(_ label: String, to value: String) -> String { translated("\(label) set to \(value)", "\(label) 已设为 \(value)") }
    /// The delay value's VoiceOver label, which says whether its controls are open.
    func showDelayControls(_ label: String) -> String { translated("Show controls for \(label)", "显示 \(label) 的控制项") }
    func hideDelayControls(_ label: String) -> String { translated("Hide controls for \(label)", "隐藏 \(label) 的控制项") }
    func delayStep(_ delta: Int) -> String { delta < 0 ? "−\(-delta)" : "+\(delta)" }
    /// Opens with the visible text, so Voice Control's "click −100" finds the button.
    func delayStepAccessibility(_ delta: Int) -> String {
        translated("\(delayStep(delta)) \(millisecondsUnit), \(delta < 0 ? "decrease" : "increase") delay", "\(delayStep(delta)) \(millisecondsUnit)，\(delta < 0 ? "减小" : "增加")延迟")
    }

    // MARK: Microphone calibration (S232)

    var calibrateWithMicrophone: String { localized("calibrateWithMicrophone", "Calibrate with Microphone") }
    func calibrateLabel(of name: String) -> String { "\(calibrateWithMicrophone), \(name)" }
    var calibrationHint: String { localized("calibrationHint", "Put the mic where you listen. A short sweep plays, then the delay is set.") }
    var calibrationCancel: String { localized("calibrationCancel", "Cancel") }
    func calibrationCancelLabel(of name: String) -> String { translated("Cancel calibrating \(name)", "取消校准 \(name)") }
    var openMicrophoneSettings: String { localized("openMicrophoneSettings", "Open Microphone Settings") }
    /// The calibrate button's tooltip and VoiceOver hint while it is off.
    func calibrationUnavailable(_ reason: CalibrationFailure) -> String {
        calibrationFailure(reason)
    }

    /// The calibrate button's tooltip and VoiceOver hint; empty while it reads Cancel.
    func calibrationButtonHint(running: Bool, unavailable: CalibrationFailure?, held: Bool) -> String {
        if running { return "" }
        if let unavailable { return calibrationUnavailable(unavailable) }
        return held ? calibrateAllUnavailable(.busy) : calibrationHint
    }

    /// The line under the calibrate button while it is off; nil while it can be pressed.
    func calibrationButtonReason(running: Bool, unavailable: CalibrationFailure?, held: Bool) -> String? {
        guard !running, unavailable != nil || held else { return nil }
        return calibrationButtonHint(running: running, unavailable: unavailable, held: held)
    }

    /// What a calibration needs that is off, in the order streaming, the
    /// speaker (`speaker`), the built-in speakers; all three when none is given.
    func calibrationNeeds(_ missing: CalibrationMissing, speaker: String = "this speaker") -> String {
        let missing = missing.isEmpty ? CalibrationMissing.all : missing
        var names: [String] = []
        if missing.contains(.streaming) { names.append(translated("streaming", "串流")) }
        if missing.contains(.speaker) { names.append(speaker == "this speaker" ? translated("this speaker", "此扬声器") : speaker == "another speaker" ? translated("another speaker", "其他扬声器") : speaker) }
        if missing.contains(.reference) { names.append(translated("the built-in speakers", "内置扬声器")) }
        guard let last = names.popLast() else { return "" }
        return names.isEmpty ? last : names.joined(separator: translated(", ", "、")) + translated(" and ", "和") + last
    }

    /// Why a calibration of one speaker, or of all of them, can't start.
    func calibrationTurnOn(_ missing: CalibrationMissing) -> String {
        let it = missing.isEmpty || missing.contains(.speaker) ? " it" : ""
        return translated("Turn on \(calibrationNeeds(missing)) to calibrate\(it).", "请开启\(calibrationNeeds(missing))以进行校准。")
    }

    /// What a running calibration is doing.
    func calibrationStep(_ step: CalibrationPhase.Step) -> String {
        switch step {
        case .preparing: translated("Fading the music out…", "正在淡出音乐…")
        case .measuring(.reference): translated("Listening to the built-in speakers…", "正在监听内置扬声器…")
        case .measuring(.chosen): translated("Listening to this speaker…", "正在监听此扬声器…")
        case .estimating: translated("Working out the delay…", "正在计算延迟…")
        }
    }

    /// The line under the button once a calibration ended; nil while none
    /// did or one runs, and for a failure while the button's off `reason` shows.
    func calibrationMessage(_ phase: CalibrationPhase, under reason: String? = nil) -> String? {
        switch phase {
        case .idle, .running:
            return nil
        case .done(let ms, let clamped):
            return clamped
                ? translated("Delay set to \(offsetValue(ms: ms)), the end of the range. This speaker stays a little out of sync.", "延迟已设为 \(offsetValue(ms: ms))，达到范围上限或下限。此扬声器仍略有不同步。")
                : translated("Delay set to \(offsetValue(ms: ms)).", "延迟已设为 \(offsetValue(ms: ms))。")
        case .failed(let failure):
            return reason == nil ? calibrationFailure(failure) + translated(" The delay wasn't changed.", " 延迟未更改。") : nil
        case .cancelled:
            return translated("Cancelled. Delay unchanged.", "已取消。延迟未更改。")
        }
    }

    func calibrationFailure(_ failure: CalibrationFailure) -> String {
        switch failure {
        case .noReference:
            return translated("Calibration measures against the Mac's built-in speakers, and they aren't listed.", "校准以内置扬声器为参考，但列表中没有内置扬声器。")
        case .notPlaying(let missing):
            return calibrationTurnOn(missing)
        case .referenceHeadphones:
            return calibrateAllUnavailable(.referenceHeadphones)
        case .microphoneDenied:
            return translated("AudioSync isn't allowed to use the microphone. Turn it on in System Settings → ", "AudioSync 无权使用麦克风。请在系统设置 → ")
                + translated("Privacy & Security → Microphone.", "隐私与安全性 → 麦克风中允许访问。")
        case .noMicrophone:
            return translated("AudioSync couldn't record from the microphone. Check the input in System Settings → Sound.", "AudioSync 无法通过麦克风录音。请检查系统设置 → 声音中的输入设备。")
        case .handsFreeMicrophone:
            return translated("The default input is a Bluetooth headset's call microphone. Choose another input in System Settings → Sound, then try again.", "默认输入是蓝牙耳机的通话麦克风。请在系统设置 → 声音中选择其他输入后重试。")
        case .unsupportedRate:
            return translated("The audio runs at a sample rate calibration can't use. ", "音频采样率不支持校准。")
                + translated("Set the Mac's output device, or the input you stream from, to 48 kHz in Audio MIDI Setup, ", "请在音频 MIDI 设置中将 Mac 输出设备或串流输入设备设为 48 kHz，")
                + translated("and try again.", "然后重试。")
        case .unsupportedMicrophoneRate:
            return translated("The microphone runs at a sample rate calibration can't use. ", "麦克风采样率不支持校准。")
                + translated("Set its format to 48 kHz in Audio MIDI Setup, and try again.", "请在音频 MIDI 设置中将其格式设为 48 kHz，然后重试。")
        case .sourceSilent:
            return translated("The test sound couldn't start because streaming stalled. ", "串流停滞，无法播放测试音。")
                + translated("Turn streaming off and on, and try again.", "请关闭并重新开启串流后重试。")
        case .interrupted:
            return translated("The speakers or delays changed while measuring.\nLeave them alone and try again.", "测量期间扬声器或延迟发生变化。\n请保持设置不变后重试。")
        case .delayChanged:
            return translated("This speaker's delay changed after it was measured. Calibrate All again.", "测量后此扬声器的延迟发生变化，请重新校准所有扬声器。")
        case .microphoneChanged:
            return translated("The microphone changed during the calibration. Keep one microphone as the default input, ", "校准期间麦克风发生变化。请保持默认输入设备不变，")
                + translated("and try again.", "然后重试。")
        case .microphoneSkipped:
            return translated("The microphone dropped audio during the measurement, so its timing can't be trusted. Try again.", "测量期间麦克风丢失音频，时间数据不可靠。请重试。")
        case .tooShort:
            return translated("The recording was too short. Try again.", "录音过短，请重试。")
        case .tooLong:
            return translated("The delays are too long to measure in one recording at the microphone's sample rate. ", "延迟过长，无法按当前麦克风采样率一次录完。")
                + translated("Lower the largest delay, or set the microphone to 48 kHz in Audio MIDI Setup, and try again.", "请减小最大延迟，或将麦克风设为 48 kHz 后重试。")
        case .clipped(let which):
            return translated("The microphone was overloaded while \(calibrationSubject(which)) played. ", "播放 \(calibrationSubject(which)) 时麦克风过载。")
                + translated("Turn the volume down or move the microphone farther away, and try again.", "请降低音量或将麦克风移远后重试。")
        case .tooQuiet(let which):
            return translated("The microphone barely heard \(calibrationSubject(which)). ", "麦克风几乎听不到 \(calibrationSubject(which))。")
                + translated("Turn the volume up or move the microphone closer, and try again.", "请提高音量或将麦克风移近后重试。")
        case .ambiguousEcho(let which):
            return translated("An echo or other sound was almost as loud as \(calibrationSubject(which)).\nGive the microphone a clear line to both speakers.", "回声或其他声音与 \(calibrationSubject(which)) 几乎一样响。\n请确保麦克风与两个扬声器之间无遮挡。")
        case .implausible:
            return translated("The two speakers were too far apart to measure. ", "两个扬声器距离过远，无法测量。")
                + translated("Make sure the microphone can hear both speakers, and try again.", "请确保麦克风能听到两个扬声器后重试。")
        case .nothingToMeasure(let zone):
            return translated("Nothing to measure in “\(zone)”. Turn on a speaker in this zone first.", "“\(zone)”中没有可测量的扬声器，请先开启此分区中的扬声器。")
        }
    }

    private func calibrationSubject(_ which: CalibrationRecording?) -> String {
        switch which {
        case .reference: translated("the built-in speakers", "内置扬声器")
        case .chosen: translated("this speaker", "此扬声器")
        case nil: translated("a speaker", "一个扬声器")
        }
    }

    // MARK: Calibrate All Speakers (S235 to S240)

    var calibrateAll: String { localized("calibrateAll", "Calibrate All Speakers") }
    var calibrateAllHint: String { localized("calibrateAllHint", "Put the microphone where you listen.\nAudioSync plays a sweep on each speaker that is on. Nothing changes until you click Apply.") }
    var calibrateBeforeStart: String { localized("calibrateBeforeStart", "Before you start") }
    var calibrateMicrophoneCheck: String { localized("calibrateMicrophoneCheck", "Microphone where you listen") }
    var calibrateMicrophoneCheckDetail: String { localized("calibrateMicrophoneCheckDetail", "Keep the room quiet. Nothing changes until you click Apply.") }
    var calibrateMusicFadesBack: String { localized("calibrateMusicFadesBack", "The music fades back in when it's done.") }
    var calibrateLeftOutTitle: String { localized("calibrateLeftOutTitle", "Left out") }
    /// The reference's row under "Before you start".
    func calibrateVolumeTitle(_ check: CalibrationVolumeCheck) -> String {
        switch check.warning {
        case .muted, .mutedAndLow: return translated("Your Mac is muted", "Mac 已静音")
        case .low(let n): return translated("Your Mac's volume is \(percent(n))", "Mac 音量为 \(percent(n))")
        case nil: return translated("Mac volume: \(percent(check.percent ?? 0))", "Mac 音量：\(percent(check.percent ?? 0))")
        }
    }

    func calibrateVolumeDetail(_ check: CalibrationVolumeCheck) -> String {
        switch check.warning {
        case .muted, .mutedAndLow:
            return translated("Calibration plays a sweep on the Mac's built-in speakers, ", "校准会在 Mac 内置扬声器上播放扫频音，")
                + translated("and the microphone can't hear them while they're muted.", "静音时麦克风无法听到。")
        case .low: return translated("The microphone may barely hear the sweep on the built-in speakers. Turn it up before you calibrate.", "麦克风可能无法清楚听到内置扬声器的扫频音。请先调高音量。")
        case nil: return translated("Loud enough for the microphone to hear the built-in speakers.", "音量足够，麦克风可以听到内置扬声器。")
        }
    }

    // MARK: Calibrate Zone (S255)

    /// In a zone's ⋯ menu; `calibrateZone` titles its sheet and button.
    var calibrateZoneItem: String { localized("calibrateZoneItem", "Calibrate Zone…") }
    var calibrateZone: String { localized("calibrateZone", "Calibrate Zone") }
    /// A zone member that was off when the run started (S255).
    var calibrateAllOff: String { localized("calibrateAllOff", "Off, so it wasn't measured. Turn it on and choose Measure Again.") }
    func calibrateZoneBring(_ name: String) -> String {
        translated("Bring the Mac into “\(name)”: the microphone and the built-in speakers stay on it. ", "请将 Mac 带入“\(name)”：麦克风和内置扬声器仍以它为参考。")
            + translated("Speakers outside the zone aren't measured.", "分区外的扬声器不会参与测量。")
    }

    /// Under a zone sheet's AirPlay line: the other places the shared delay moves.
    func calibrateZoneAirPlayMoves(_ moves: CalibrateZoneAirPlayMoves) -> String? {
        let zones = moves.zones.map { "“\($0)”" }
        let named: String? = zones.count < 2 ? zones.first
            : zones.dropLast().joined(separator: translated(", ", "、")) + translated(" and ", "和") + (zones.last ?? "")
        let places: String
        switch (named, moves.noZone) {
        case (nil, false): return nil
        case (nil, true): places = translated("the AirPlay speakers in no zone", "未分区的 AirPlay 扬声器")
        case (let named?, false): places = translated("the AirPlay speakers in \(named)", "\(named) 中的 AirPlay 扬声器")
        case (let named?, true): places = translated("the AirPlay speakers in \(named), and those in no zone", "\(named) 中和未分区的 AirPlay 扬声器")
        }
        return translated("AirPlay speakers share one delay, so this also moves \(places).", "AirPlay 扬声器共用一个延迟值，因此也会影响 \(places)。")
    }

    /// Why the button is off, under it and as its tooltip.
    func calibrateAllUnavailable(_ blocker: CalibrateAllBlocker) -> String {
        switch blocker {
        case .noReference: translated("Calibration measures against the Mac's built-in speakers, and they aren't listed.", "校准以内置扬声器为参考，但列表中没有内置扬声器。")
        case .notPlaying(let missing): calibrationTurnOn(missing)
        case .noOtherSpeaker: translated("Only the built-in speakers are on. Turn on another speaker to calibrate it.", "仅内置扬声器已开启。请开启其他扬声器以进行校准。")
        case .onlyLeftOut: translated("The microphone can't hear the other speakers that are on. Turn on another speaker, or choose Include Anyway in \(calibrateAll).", "麦克风无法听到其他已开启的扬声器。请开启其他扬声器，或在 \(calibrateAll) 中选择仍然包含。")
        case .referenceHeadphones: translated("Headphones are plugged into the Mac, so its built-in speakers are silent. ", "Mac 已接入耳机，因此内置扬声器没有声音。")
            + translated("Unplug them to calibrate.", "请拔下耳机后校准。")
        case .busy: translated("Another calibration is still running.", "另一项校准仍在进行。")
        }
    }

    /// The blocker as the sheet says it, where Include Anyway is right below.
    func calibrateAllSheetBlocker(_ blocker: CalibrateAllBlocker) -> String {
        guard blocker == .onlyLeftOut else { return calibrateAllUnavailable(blocker) }
        return translated("The microphone can't hear the other speakers that are on.\nTurn on another speaker, or choose Include Anyway below.", "麦克风无法听到其他已开启的扬声器。\n请开启其他扬声器，或在下方选择仍然包含。")
    }

    /// Why an output sits out of microphone calibration, under its row.
    func calibrationLeftOut(_ reason: CalibrationLeftOut) -> String {
        switch reason {
        case .headphones: translated("Left out of microphone calibration: the microphone can't hear headphones.", "不参与麦克风校准：麦克风无法听到耳机。")
        case .virtual: translated("Left out of microphone calibration: a virtual output has nothing for the microphone to hear.", "不参与麦克风校准：虚拟输出没有可供麦克风收听的声音。")
        }
    }

    var calibrateAllLeftOutIncluded: String { localized("calibrateAllLeftOutIncluded", "Included anyway: measured in this run.") }
    var includeAnyway: String { localized("includeAnyway", "Include Anyway") }
    func includeAnywayLabel(of name: String) -> String { "\(includeAnyway), \(name)" }
    func includeAnywayHelp(_ reason: CalibrationLeftOut) -> String {
        switch reason {
        case .headphones: translated("For a speaker that reports itself as headphones. It counts until you close this window.", "适用于被识别为耳机的扬声器。设置在此窗口关闭前有效。")
        case .virtual: translated("For a virtual output that passes the sound on to a speaker. ", "适用于将声音传递给扬声器的虚拟输出。")
            + translated("It counts until you close this window.", "设置在此窗口关闭前有效。")
        }
    }
    var leaveOut: String { localized("leaveOut", "Leave Out") }
    func leaveOutLabel(of name: String) -> String { "\(leaveOut), \(name)" }

    func calibrateAllProgress(_ progress: CalibrateAllProgress) -> String {
        switch progress {
        case .preparing: translated("Fading the music out…", "正在淡出音乐…")
        case .listening(let name, 0): translated("Listening to \(name)…", "正在监听 \(name)…")
        case .listening(let name, let sweep): translated("Listening to \(name), sweep \(sweep) of 2…", "正在监听 \(name)，第 \(sweep)/2 次扫频…")
        case .searching(let name): translated("Listening to \(name), sweep 1 of 2. This can take up to a minute.", "正在监听 \(name)，第 1/2 次扫频，可能需要一分钟。")
        }
    }

    var calibrateAllCurrentColumn: String { localized("calibrateAllCurrentColumn", "Current") }
    var calibrateAllNone: String { localized("calibrateAllNone", "None") }
    var calibrateAllApply: String { localized("calibrateAllApply", "Apply") }
    var calibrateAllApplyHelp: String { localized("calibrateAllApplyHelp", "Sets the new delays of the speakers that were measured clearly. Undo puts them all back.") }
    var calibrateAllUndo: String { localized("calibrateAllUndo", "Undo") }
    var calibrateAllUndoLabel: String { localized("calibrateAllUndoLabel", "Undo the new delays") }
    var calibrateAllUndoHelp: String { localized("calibrateAllUndoHelp", "Puts back every delay that Apply replaced.") }
    var calibrateAllClose: String { localized("calibrateAllClose", "Close") }
    var calibrateAllDone: String { localized("calibrateAllDone", "Done") }
    var measureAgain: String { localized("measureAgain", "Measure Again") }
    func measureAgainLabel(of name: String) -> String { "\(measureAgain), \(name)" }

    /// The kind line under a row's name.
    func calibrateAllKind(_ kind: CalibrateAllKind, reference: Bool) -> String {
        if reference { return translated("Reference", "参考") }
        switch kind {
        case .local: return translated("Local speaker", "本地扬声器")
        case .cast: return "Google Cast"
        case .airPlay: return "AirPlay"
        }
    }

    /// A stored delay in a row: signed for a local offset, plain for a
    /// Cast offset and the AirPlay delay.
    func calibrateAllValue(_ ms: Double, kind: CalibrateAllKind) -> String {
        kind == .local ? offsetValue(ms: ms) : delayValue(ms: ms)
    }

    /// A measured delay with its uncertainty: "+50 ms ± 3 ms".
    func calibrateAllMeasured(_ ms: Double, uncertaintyMs: Double, kind: CalibrateAllKind) -> String {
        "\(calibrateAllValue(ms, kind: kind)) \(calibrateAllUncertainty(uncertaintyMs))"
    }

    /// "± 3 ms", rounded up to whole milliseconds and at least 1, as on Windows.
    private func calibrateAllUncertainty(_ ms: Double) -> String {
        "± \(Int(max(ms.rounded(.up), 1))) \(millisecondsUnit)"
    }

    /// What the New column says about a row.
    func calibrateAllResult(_ row: CalibrateAllSheet.Row) -> String {
        if row.off { return calibrateAllOff }
        let kind = row.speaker.kind
        switch row.result {
        case .reference:
            return translated("The other speakers are measured against it.", "其他扬声器均以此为参考进行测量。")
        case .notMeasured:
            return translated("Not measured.", "未测量。")
        case .certain(let ms, let u, let clamped):
            let value = calibrateAllMeasured(ms, uncertaintyMs: u, kind: kind)
            return clamped ? value + ". " + calibrateAllClamped : value
        case .uncertain(let ms, let u):
            return calibrateAllMeasured(ms, uncertaintyMs: u, kind: kind) + ". " + calibrateAllUncertain
        case .refused(let failure):
            return calibrateAllRefusal(failure) + translated(" The delay stays.", " 延迟保持不变。")
        }
    }

    var calibrateAllClamped: String { localized("calibrateAllClamped", "The end of the range, so this speaker stays a little out of sync.") }
    var calibrateAllUncertain: String { localized("calibrateAllUncertain", "The two sweeps differ too much, so the delay stays. Click Measure Again.") }
    var calibrateAllMeasuredClearly: String { localized("calibrateAllMeasuredClearly", "Measured clearly") }
    var calibrateAllNotClear: String { localized("calibrateAllNotClear", "Not clear") }
    /// Under a result card's new delay: "± 2 ms · was +12 ms".
    func calibrateAllWas(uncertaintyMs: Double, was current: String) -> String {
        translated("\(calibrateAllUncertainty(uncertaintyMs)) · was \(current)", "\(calibrateAllUncertainty(uncertaintyMs)) · 原为 \(current)")
    }

    /// A card's note when nothing new was measured: "Not measured. · was +12 ms".
    func calibrateAllNote(_ note: String, was current: String) -> String {
        translated("\(note) · was \(current)", "\(note) · 原为 \(current)")
    }

    /// The line under a result card's new delay, nil for a plain clear one.
    func calibrateAllCardNote(_ row: CalibrateAllSheet.Row) -> String? {
        if row.off { return calibrateAllOff }
        switch row.result {
        case .certain(_, _, let clamped): return clamped ? calibrateAllClamped : nil
        case .uncertain: return calibrateAllUncertain
        default: return calibrateAllResult(row)
        }
    }

    /// Why a row's sweeps were refused, in a few words for the sheet.
    func calibrateAllRefusal(_ failure: CalibrationFailure) -> String {
        switch failure {
        case .tooQuiet(.reference): translated("The microphone barely heard the built-in speakers.", "麦克风几乎听不到内置扬声器。")
        case .tooQuiet: translated("The microphone barely heard this speaker. Turn it up or move the microphone closer.", "麦克风几乎听不到此扬声器。请提高音量或移近麦克风。")
        case .clipped: translated("The microphone was overloaded. Turn the volume down or move the microphone away.", "麦克风过载。请降低音量或移远麦克风。")
        case .ambiguousEcho: translated("An echo or another sound was almost as loud as the sweep.", "回声或其他声音几乎与扫频音一样响。")
        case .tooShort: translated("The recording was too short.", "录音过短。")
        case .tooLong: translated("The recording would be too long at the microphone's sample rate.", "按麦克风的采样率，录音将过长。")
        case .implausible: translated("Too far apart from the built-in speakers to measure.", "与内置扬声器相距过远，无法测量。")
        default: calibrationFailure(failure)
        }
    }

    /// The shared AirPlay delay under the rows (S237).
    func calibrateAllAirPlay(_ airPlay: CalibrateAllSheet.AirPlay) -> String {
        let current = airPlay.oldMs.map { delayValue(ms: $0) } ?? calibrateAllNone.lowercased()
        switch airPlay.state {
        case .noneCertain:
            return translated("No AirPlay speaker was measured clearly, so the AirPlay delay stays at \(current).", "没有清晰测量到 AirPlay 扬声器，因此 AirPlay 延迟保持为 \(current)。")
        case .certain, .spread:
            let source = airPlay.certainRows > 1
                ? translated(", the middle value of \(airPlay.certainRows) AirPlay speakers, ", "，取 \(airPlay.certainRows) 个 AirPlay 扬声器的中间值，")
                    + translated("which are \(delayValue(ms: airPlay.spreadMs)) apart", "最大差值为 \(delayValue(ms: airPlay.spreadMs))") : ""
            let line = translated("AirPlay delay: was \(current). New: \(delayValue(ms: airPlay.newMs))\(source).", "AirPlay 延迟：原为 \(current)。新值：\(delayValue(ms: airPlay.newMs))\(source)。")
            guard airPlay.state == .spread else { return line }
            return line + translated(" The AirPlay speakers differ by \(delayValue(ms: airPlay.spreadMs)). ", " AirPlay 扬声器相差 \(delayValue(ms: airPlay.spreadMs))。")
                + translated("They share one delay, so they can't all line up.", "它们共用一个延迟，因此无法全部对齐。")
        }
    }

    /// Why a run stopped, as a sentence of its own.
    func calibrateAllEndReason(_ end: CalibrateAllEnd) -> String {
        switch end {
        case .cancelled: translated("Calibration cancelled.", "校准已取消。")
        case .speakersChanged: translated("The speakers changed during the measurement.", "测量期间扬声器发生变化。")
        case .speakerOff: translated("A speaker was turned off during the measurement.", "测量期间有扬声器被关闭。")
        case .sourceChanged: translated("The source was switched during the measurement.", "测量期间音频来源被切换。")
        case .rateChanged: translated("The audio's sample rate changed during the measurement.", "测量期间音频采样率发生变化。")
        case .delaysChanged: translated("A delay changed during the measurement.", "测量期间延迟发生变化。")
        // A run over all speakers has no one speaker to call "this speaker".
        case .failed(.notPlaying(let missing)):
            translated("Turn on \(calibrationNeeds(missing, speaker: "another speaker")) to calibrate.", "请开启\(calibrationNeeds(missing, speaker: "another speaker"))以进行校准。")
        case .failed(let failure): calibrationFailure(failure)
        }
    }

    /// The sheet's status line.
    func calibrateAllLine(_ line: CalibrateAllLine) -> String {
        switch line {
        case .ended(let end):
            return calibrateAllEndReason(end) + translated(" No delay was changed.", " 未更改任何延迟。")
        case .againEnded(let name, let end):
            return calibrateAllEndReason(end) + translated(" The row for \(name) wasn't changed.", " \(name) 的设置未更改。")
        case .changedSinceMeasured:
            return translated("A delay changed after the measurement, so nothing was applied. Calibrate again.", "测量后延迟发生变化，因此未应用任何设置。请重新校准。")
        case .cannotMeasureAgain(let name, let missing):
            return translated("Turn on \(calibrationNeeds(missing, speaker: name)) to measure it again.", "请开启 \(calibrationNeeds(missing, speaker: name)) 后重新测量。")
        case .applied:
            return translated("New delays applied.", "已应用新延迟。")
        case .undone:
            return translated("The delays are back to what they were.", "已恢复原延迟。")
        }
    }

    var calibrateAllNothingCertain: String { localized("calibrateAllNothingCertain", "No speaker was measured clearly, so there is nothing to apply.") }
    func calibrateAllFinished(clear: Int, total: Int) -> String {
        translated("Calibration finished. \(clear) of \(total) measured clearly.", "校准完成。\(clear)/\(total) 个扬声器测量清晰。")
    }

    // MARK: Main menu

    var menuAbout: String { localized("menuAbout", "About AudioSync") }
    var menuCheckForUpdates: String { localized("menuCheckForUpdates", "Check for Updates…") }
    var menuCheckUpdatesAutomatically: String { localized("menuCheckUpdatesAutomatically", "Check for Updates Automatically") }
    var aboutCopyright: String { translated("Copyright © 2026 Yasser Sutojoyo Kusumo", "版权所有 © 2026 Yasser Sutojoyo Kusumo") }
    var aboutLicense: String { localized("aboutLicense", "Licensed under GPL-3.0-or-later. Comes with no warranty.") }
    var menuServices: String { localized("menuServices", "Services") }
    var menuHide: String { localized("menuHide", "Hide AudioSync") }
    var menuHideOthers: String { localized("menuHideOthers", "Hide Others") }
    var menuShowAll: String { localized("menuShowAll", "Show All") }
    var menuEdit: String { localized("menuEdit", "Edit") }
    var menuUndo: String { localized("menuUndo", "Undo") }
    var menuRedo: String { localized("menuRedo", "Redo") }
    var menuCut: String { localized("menuCut", "Cut") }
    var menuCopy: String { localized("menuCopy", "Copy") }
    var menuPaste: String { localized("menuPaste", "Paste") }
    var menuSelectAll: String { localized("menuSelectAll", "Select All") }
    var menuSpeakers: String { localized("menuSpeakers", "Speakers") }
    var menuTurnStreamingOn: String { localized("menuTurnStreamingOn", "Turn Streaming On") }
    var menuTurnStreamingOff: String { localized("menuTurnStreamingOff", "Turn Streaming Off") }
    var menuCloseWindow: String { localized("menuCloseWindow", "Close Window") }
    /// Command-S: applies the delay typed in an open delay panel.
    var menuApplyDelay: String { localized("menuApplyDelay", "Apply Typed Delay") }
    var menuWindow: String { localized("menuWindow", "Window") }
    var menuMinimize: String { localized("menuMinimize", "Minimize") }
    var menuZoom: String { localized("menuZoom", "Zoom") }
    var menuBringAllToFront: String { localized("menuBringAllToFront", "Bring All to Front") }
    var menuHelp: String { localized("menuHelp", "Help") }
    /// The AudioSync menu (Command-comma) and the gear menu: opens the Settings window.
    var settingsMenu: String { localized("settingsMenu", "Settings…") }
    var settingsTitle: String { localized("settingsTitle", "Settings") }
    /// Settings box titles; the other boxes take menuSpeakers and setupTitle.
    var settingsGeneral: String { localized("settingsGeneral", "General") }
    var settingsUpdates: String { localized("settingsUpdates", "Updates") }
    /// Group titles in the Speakers menu and the gear menu, next to streamingSwitch and menuSpeakers.
    var menuGroupFind: String { localized("menuGroupFind", "Find") }
    var menuGroupArrange: String { localized("menuGroupArrange", "Arrange") }
    var menuGroupDelay: String { localized("menuGroupDelay", "Delay") }
    var menuGroupWindows: String { localized("menuGroupWindows", "Windows") }
    // MARK: Sources

    var sourceLabel: String { localized("sourceLabel", "Audio Source") }
    var sourceSystem: String { localized("sourceSystem", "All System Audio") }
    var sourceInputsHeader: String { localized("sourceInputsHeader", "Input Devices") }
    var sourceInputDevice: String { localized("sourceInputDevice", "Input Device") }
    var sourceNotConnectedNote: String { localized("sourceNotConnectedNote", "not connected") }
    /// The chosen input device while it is unplugged; `name` is the one it
    /// had when last seen, nil when none was remembered.
    func sourceNotConnected(_ name: String?) -> String { "\(name ?? sourceInputDevice) (\(sourceNotConnectedNote))" }
    var sourceNotRunningNote: String { localized("sourceNotRunningNote", "not running") }
    /// An app in the several-apps menu; one that isn't running is there only
    /// because the last mix keeps it.
    func sourceMixAppName(_ name: String, running: Bool) -> String {
        running ? name : "\(name) (\(sourceNotRunningNote))"
    }
    var inputChannelsLabel: String { localized("inputChannelsLabel", "Input Channels") }
    /// One channel pair of an input device, counted from 1 as the device's
    /// own settings count them.
    func inputChannelPair(_ pair: InputChannelPair) -> String {
        pair.isMono ? translated("Channel \(pair.left + 1)", "声道 \(pair.left + 1)") : translated("Channels \(pair.left + 1)-\(pair.right + 1)", "声道 \(pair.left + 1)-\(pair.right + 1)")
    }
    /// The level meter under the source while an input device is captured,
    /// for VoiceOver: its name, and how full the bar is in steps of 10%.
    var inputLevel: String { localized("inputLevel", "Input level") }
    func inputLevelValue(_ spokenPercent: Int) -> String { percent(spokenPercent) }
    /// The note under the source while an input device plays and an AirPlay
    /// speaker is on (`LiveInputAirPlayHint`); `tenths` of a second, shown as "1.8".
    func liveInputAirPlayHint(tenths: Int) -> String {
        translated("AirPlay adds a \(tenths / 10).\(tenths % 10) s delay to every speaker. For live sound, use only speakers on this Mac.", "AirPlay 会为所有扬声器增加 \(tenths / 10).\(tenths % 10) 秒延迟。实时音频请仅使用此 Mac 上的扬声器。")
    }
    var sourceSeveralApps: String { localized("sourceSeveralApps", "Several Apps") }
    var sourceMixOnly: String { localized("sourceMixOnly", "Only the Checked Apps") }
    var sourceMixAllExcept: String { localized("sourceMixAllExcept", "All Apps Except the Checked Ones") }
    var sourceMixEmpty: String { localized("sourceMixEmpty", "No other apps are running.") }
    /// The picker's name for a mix source, from its apps' names; the Windows
    /// app words "all except" the same way.
    func sourceMixName(_ mode: AppMixMode, _ names: [String]) -> String {
        let list = names.joined(separator: ", ")
        return mode == .only ? list : translated("All Apps Except \(list)", "除 \(list) 外的所有应用")
    }
    let microphoneDenied = """
        AudioSync isn't allowed to use the microphone or other inputs.
        Open System Settings → Privacy & Security → Microphone and turn on AudioSync.
        """

    func sourceTerminated(name: String) -> String {
        translated("\(name) quit, so streaming has stopped.", "\(name) 已退出，串流已停止。")
    }

    /// The source app quit and the source became the whole system (S227);
    /// `started` false when streaming couldn't start with it.
    func sourceSwitchedToSystem(name: String, started: Bool) -> String {
        started ? translated("\(name) quit, so AudioSync switched to \(sourceSystem).", "\(name) 已退出，AudioSync 已切换至 \(sourceSystem)。")
            : translated("\(name) quit, so the source is now \(sourceSystem), but streaming couldn't start with it. ", "\(name) 已退出，音频来源已切换至 \(sourceSystem)，但无法开始串流。")
                + translated("Turn streaming on again to retry.", "请重新开启串流后重试。")
    }
    /// A source or channel pair picked while streaming couldn't start, so
    /// the one before it plays on (S141); names as the source picker shows them.
    func sourceSwitchFailed(new: String, old: String) -> String {
        translated("Couldn't start \(new), still on \(old).", "无法启动 \(new)，仍使用 \(old)。")
    }

    /// An AirPlay speaker was switched off by AudioSync, not by the user.
    /// `onThisMac`: the phone turned it on, and a PIN or password is entered only at the Mac.
    func airPlayTurnedOff(name: String, reason: AirPlayPairing.Reason, onThisMac: Bool = false) -> String {
        let place = onThisMac ? translated(" on this Mac", "（在此 Mac 上）") : ""
        switch reason {
        case .unreachable:
            return translated("\(name) couldn't be reached, so it's off.\nCheck it's on and on this network, then turn it on again.", "无法连接 \(name)，已关闭。\n请确认其已开启并处于同一网络，再重新开启。")
        case .needsPin:
            return translated("\(name) needs pairing with a code, so it's off. Turn it on again\(place) to pair.", "\(name) 需要配对码，已关闭。请重新开启\(place)以配对。")
        case .needsPassword:
            return translated("\(name) asks for a password, so it's off. Turn it on again\(place) to enter it.", "\(name) 需要密码，已关闭。请重新开启\(place)以输入密码。")
        case .stillNeedsCode:
            return translated("\(name) still asks for a code after pairing, so it's off.\nIn the Home app, set its access to “Anyone on the Same Network”.", "\(name) 配对后仍要求配对码，已关闭。\n请在家庭 App 中将访问权限设为“同一网络中的任何人”。")
        }
    }

    /// A receiver that asked for no PIN or password turned the session down
    /// before any pairing step, so the cause stays unnamed.
    func nativeAirPlayNotAccepted(name: String) -> String {
        translated("\(name) didn't accept the connection, so it's off. Turn it on again to try once more.", "\(name) 未接受连接，已关闭。请重新开启以重试。")
    }

    /// A native speaker kept answering busy until the sender gave up.
    func nativeAirPlayBusy(name: String) -> String {
        translated("\(name) seems to be busy with another device, so it's off. Turn it on again once it's free.", "\(name) 似乎正被另一设备使用，已关闭。空闲后请重新开启。")
    }

    /// A native speaker kept turning the session down until the sender gave up.
    func nativeAirPlayRefused(name: String) -> String {
        translated("\(name) declined the stream, so it's off. Turn it on again to try once more.", "\(name) 拒绝串流，已关闭。请重新开启后重试。")
    }

    /// A native speaker turned off because it asks for a PIN or password;
    /// nil for every other reason. `unasked`: it turned the session down
    /// before asking for either.
    func nativeAirPlayAsksForCode(name: String, reason: NativeTurnOff, unasked: Bool, onThisMac: Bool = false) -> String? {
        switch reason {
        case .needsCode where unasked: return nativeAirPlayNotAccepted(name: name)
        case .needsCode: return airPlayTurnedOff(name: name, reason: .needsPin, onThisMac: onThisMac)
        case .needsPassword: return airPlayTurnedOff(name: name, reason: .needsPassword, onThisMac: onThisMac)
        case .unreachable, .busy, .refused, .cantPlay, .needsAirPlay2, .timingUnavailable, .playsThroughSpeakers,
             .receiverUnverified, .memberNeedsPassword, .cancelled, .pairingFailed, .codeRefused, .stillNeedsCode:
            return nil
        }
    }

    /// A PIN pairing ended without pairing, for another reason than a wrong
    /// PIN (which asks again).
    func nativeAirPlayPairingFailed(name: String) -> String {
        translated("Pairing with \(name) didn't finish, so it's off. ", "与 \(name) 的配对未完成，已关闭。")
            + translated("To try again, turn it on and enter the code it shows.", "请重新开启并输入其显示的配对码。")
    }

    /// A pairing's receiver refused to show a code (403 to the code request).
    /// A Mac's Allow AirPlay for setting is one known cause, not the only one.
    func nativeAirPlayCodeRefused(name: String) -> String {
        translated("\(name) won't show a pairing code, so it's off. ", "\(name) 未显示配对码，已关闭。")
            + translated("On a Mac, set Allow AirPlay for to Anyone on the Same Network in AirPlay Receiver settings, then turn it on again.", "在 Mac 的 AirPlay 接收器设置中，将允许 AirPlay 的对象设为同一网络中的任何人，再重新开启。")
    }

    /// AudioSync's own AirPlay sender couldn't start (or browse the network
    /// for speakers), or stopped after an internal error; the notice has Retry.
    var nativeAirPlayStopped: String { localized("nativeAirPlayStopped", "AirPlay stopped or couldn't start. AudioSync retries every 10 seconds.\nClick Retry to try now.") }
    /// AudioSync's own AirPlay sender can't play to this receiver.
    func nativeAirPlayCantPlay(name: String) -> String {
        translated("AudioSync can't play to \(name), so it's off.", "AudioSync 无法向 \(name) 播放，已关闭。")
    }

    /// The receiver plays only AirPlay 2, and this launch runs without it.
    func nativeAirPlayNeedsAirPlay2(name: String) -> String {
        translated("\(name) needs AirPlay 2, which this launch of AudioSync runs without, so it's off.", "\(name) 需要 AirPlay 2，但本次启动未启用该协议，已关闭。")
    }

    /// The receiver turned NTP timing down, and PTP timing isn't available.
    func nativeAirPlayTimingUnavailable(name: String) -> String {
        translated("\(name) can't get PTP timing, so it's off.\nClose any app on port 319 or 320, then turn it on again.", "\(name) 无法获取 PTP 时钟，已关闭。\n请关闭占用端口 319 或 320 的应用后重新开启。")
    }

    /// A paired receiver's pair-verify signature didn't check out (P56).
    func nativeAirPlayReceiverUnverified(name: String) -> String {
        translated("\(name) didn't answer as the speaker you paired, so it's off.\nIf it's yours, use Forget Pairing and pair it again.", "\(name) 的响应与已配对设备不符，已关闭。\n如果是你的设备，请忘记配对后重新配对。")
    }

    /// PTP port 319 or 320 couldn't be bound (P158): the AirPlay 2 speakers
    /// that need PTP timing can't play until it is free.
    var nativeAirPlayPtpPortsTaken: String { localized("nativeAirPlayPtpPortsTaken", "Another app holds port 319 or 320, so some AirPlay 2 speakers can't play.\nClose that app.") }
    /// A newer AudioSync wrote the pairings file, its folder couldn't be found, or a write of it failed.
    var nativeAirPlayPairingsNotSaved: String { localized("nativeAirPlayPairingsNotSaved", "AudioSync couldn't save your AirPlay pairings, so changes are lost when it quits.\nFree up disk space if it's full.") }
    /// The pairings file was in the wrong format, so the next pairing replaces it.
    var nativeAirPlayPairingsIgnored: String { translated("AudioSync couldn't read your AirPlay pairings when it started, " + "so AirPlay speakers you paired ask for a code again.", "AudioSync 启动时无法读取 AirPlay 配对记录，因此已配对的扬声器将再次要求配对码。") }


    /// Every AirPlay 2 place is taken: this one stays on and starts once
    /// one of them stops (P169, S285).
    func nativeAirPlayTooManyAirPlay2(name: String) -> String {
        translated("AudioSync plays up to \(ASC_AIRPLAY2_SESSIONS) AirPlay 2 speakers at once, so \(name) waits. It starts once one of them stops.", "AudioSync 最多同时播放 \(ASC_AIRPLAY2_SESSIONS) 个 AirPlay 2 扬声器，因此 \(name) 正在等待。其他扬声器停止后将开始播放。")
    }
    /// A speaker that takes only PTP while AudioSync runs PTP for speakers
    /// on another network: it stays on and starts once those stop (S285).
    func nativeAirPlayPtpOtherNetwork(name: String) -> String {
        translated("\(name) waits while AudioSync plays to AirPlay 2 speakers on another network. Turn those speakers off and \(name) starts.", "AudioSync 正在向其他网络上的 AirPlay 2 扬声器播放，\(name) 正在等待。关闭那些扬声器后，\(name) 将开始播放。")
    }
    /// That notice's title.
    func nativeAirPlayWaitingTitle(name: String) -> String { translated("\(name) waiting", "\(name) 正在等待") }
    /// Under the name of a speaker waiting for an AirPlay 2 place.
    var waitingForAirPlay2: String { localized("waitingForAirPlay2", "Waiting: too many AirPlay 2 speakers") }
    /// Under the name of a speaker waiting for PTP (S285).
    var waitingForPtp: String { localized("waitingForPtp", "Waiting: AirPlay 2 speakers on another network") }
    /// Under the name of a speaker another sender took (S482).
    var inUseByAnotherDevice: String { localized("inUseByAnotherDevice", "In use by another device") }
    /// From its second failed retry, an AirPlay speaker the sender keeps
    /// trying to reach stays on, with this notice (S222).
    func nativeAirPlayRetrying(_ problem: NativeSpeakerEvent.Problem, name: String) -> String {
        switch problem {
        case .connectionLost: return translated("\(name) lost its connection. AudioSync keeps trying to reconnect.", "\(name) 已断开连接，AudioSync 正在尝试重新连接。")
        case .busy: return translated("\(name) is in use by another device.", "\(name) 正被另一设备使用。")
        case .refused, .incompatible: return translated("\(name) declined the stream. AudioSync tries again shortly.", "\(name) 拒绝串流，AudioSync 将稍后重试。")
        default: return translated("\(name) isn't responding. AudioSync keeps trying to reach it.", "\(name) 未响应，AudioSync 正在尝试连接。")
        }
    }
    /// That notice's title.
    func nativeAirPlayReconnectingTitle(name: String) -> String { translated("\(name) reconnecting", "\(name) 正在重新连接") }
    /// Under its name meanwhile.
    var reconnecting: String { localized("reconnecting", "Reconnecting…") }
    /// Under the name of a speaker switched on whose password prompt is
    /// queued or open (S223).
    var waitingForPassword: String { localized("waitingForPassword", "Waiting for the password") }
    /// Under the name of a speaker switched on whose PIN prompt is queued or
    /// open: the speaker's name, as not every one is a TV (S223).
    func enterCodeShown(on name: String) -> String { translated("Enter the code shown on \(name)", "输入 \(name) 上显示的配对码") }
    /// Under the name of an AirPlay speaker that is not announced on the
    /// network right now; it starts by itself once it is again (P215).
    var notOnNetwork: String { localized("notOnNetwork", "Not on the network right now, plays once it's back") }
    /// `notOnNetwork` in a menu bar panel row, where the full text is cut;
    /// the row's tooltip and VoiceOver keep the full text.
    var notOnNetworkShort: String { localized("notOnNetworkShort", "Not on the network") }
    /// A speaker row's short status (ROW-STATUS-SET), at most as long as
    /// "Not on the network"; its popover says the rest, and VoiceOver keeps
    /// reading the whole `rowNote`.
    var statusNotOnNetwork: String { localized("statusNotOnNetwork", "Not on the network") }
    var statusStandby: String { localized("statusStandby", "Standby") }
    var statusWaiting: String { localized("statusWaiting", "Waiting") }
    var statusNeedsPassword: String { localized("statusNeedsPassword", "Needs password") }
    var statusEnterCode: String { localized("statusEnterCode", "Enter the code") }
    var statusAsksForCode: String { localized("statusAsksForCode", "Asks for a code") }
    var statusCodeEveryTime: String { localized("statusCodeEveryTime", "Code every time") }
    var statusCantPair: String { localized("statusCantPair", "Can't pair yet") }
    var statusInUse: String { localized("statusInUse", "In use") }
    var statusPaused: String { localized("statusPaused", "Paused") }
    var statusMuted: String { localized("statusMuted", "Muted") }
    var statusCastGroup: String { localized("statusCastGroup", "Cast group") }
    var statusStereoPair: String { localized("statusStereoPair", "Stereo pair") }
    var statusHomeTheater: String { localized("statusHomeTheater", "Home theater") }
    var statusSpeakerMissing: String { localized("statusSpeakerMissing", "Speaker missing") }
    var detailNotOnNetwork: String { localized("detailNotOnNetwork", "It plays by itself once it's back on the network.") }
    var detailStandby: String { localized("detailStandby", "The receiver turns its network off in standby, so AudioSync can't reach it.\nOn the receiver, choose Network > Network Control > Always On.") }
    var detailStandbyAside: String { localized("detailStandbyAside", "On older models the setting is called IP Control.") }
    var detailWaitingForAirPlay2: String { translated("AudioSync plays up to \(ASC_AIRPLAY2_SESSIONS) AirPlay 2 speakers at once. This one starts once one of them stops.", "AudioSync 最多同时播放 \(ASC_AIRPLAY2_SESSIONS) 个 AirPlay 2 扬声器。其他扬声器停止后，此扬声器将开始播放。") }
    var detailWaitingForPtp: String { localized("detailWaitingForPtp", "AudioSync is playing to AirPlay 2 speakers on another network. Turn those speakers off and this one starts.") }
    var detailPairingNotYet: String { localized("detailPairingNotYet", "This speaker needs pairing, which AudioSync doesn't support for it yet.") }
    var detailCodeEveryTime: String { localized("detailCodeEveryTime", "This speaker asks for a code each time it connects, so auto-connect leaves it off. AudioSync asks you for the code when you turn the speaker on.") }
    var detailPaused: String { localized("detailPaused", "Paused on the speaker itself.") }
    var detailMuted: String { localized("detailMuted", "Muted on the speaker itself.") }
    var detailMutedGroup: String { localized("detailMutedGroup", "Muted on the group itself.") }
    func statusTitle(name: String, status: String) -> String { "\(name): \(status)" }
    func standbyTitle(name: String) -> String { translated("\(name) is in standby", "\(name) 处于待机状态") }
    /// The info button's VoiceOver label: "More about Standby on Living Room".
    func statusInfoLabel(_ status: String, name: String) -> String { translated("More about \(status) on \(name)", "查看 \(name) 的状态：\(status)") }
    var keepReachableInStandby: String { localized("keepReachableInStandby", "Keep Reachable in Standby…") }
    /// A row's short status and its popover: the status about now leads
    /// (standby, a Cast or AirPlay state), then what the speaker needs, then
    /// what it is; a second status goes into the popover. Nil: no status.
    func rowStatus(cast: CastRow?, waitingForAirPlay2: Bool, waitingForPtp: Bool = false, reconnecting: Bool = false,
                   taken: Bool = false, codeWait: NativeCodeWait? = nil, name: String,
                   unannounced: Bool, target: AirPlayTargetRow?, availability: SpeakerAvailability,
                   standby: Bool = false) -> RowStatus? {
        var now: (String, String?)?
        if standby { now = (statusStandby, detailStandby) }
        else if taken { now = (statusInUse, inUseByAnotherDevice + ".") }
        else if let cast {
            switch cast.status {
            case .connecting: now = (translated("Connecting…", "正在连接…"), nil)
            case .reconnecting: now = (self.reconnecting, nil)
            case .paused: now = (statusPaused, detailPaused)
            case .playing where cast.muted: now = (statusMuted, cast.group == nil ? detailMuted : detailMutedGroup)
            case .playing, .idle: break
            }
        } else if case .password? = codeWait { now = (statusNeedsPassword, nil) }
        else if case .pin? = codeWait { now = (statusEnterCode, nil) }
        else if waitingForPtp { now = (statusWaiting, detailWaitingForPtp) }
        else if waitingForAirPlay2 { now = (statusWaiting, detailWaitingForAirPlay2) }
        else if reconnecting { now = (self.reconnecting, nil) }
        else if unannounced { now = (statusNotOnNetwork, detailNotOnNetwork) }
        var need: (String, String?)?
        if codeWait == nil {
            switch availability {
            case .open: break
            case .needsCode: need = (statusAsksForCode, availabilityHelp(.needsCode))
            case .codeEveryTime: need = (statusCodeEveryTime, detailCodeEveryTime)
            case .cantPlay(.needsPairing): need = (statusCantPair, detailPairingNotYet)
            case .cantPlay: need = (self.availability(availability) ?? "", nil)
            }
        }
        var kind: (String, String?)?
        if let group = cast?.group {
            if case .known(let names) = group { kind = (statusCastGroup, listed(names)) } else { kind = (statusCastGroup, nil) }
        } else if let target {
            if target.incomplete { kind = (statusSpeakerMissing, airPlayTargetNote(target) + ".") }
            else { kind = (target.kind == .stereoPair ? statusStereoPair : statusHomeTheater, listed(target.members)) }
        } else if cast?.manual == true {
            kind = (castAddedByAddress, nil)
        }
        let chosen: (String, String?)
        if let now { chosen = (now.0, now.1 ?? need?.1) }
        else if let need { chosen = need }
        else if let kind { chosen = kind }
        else { return nil }
        let detail = chosen.1.flatMap { $0.isEmpty ? nil : $0 }
        return RowStatus(word: chosen.0,
                         title: standby ? standbyTitle(name: name) : statusTitle(name: name, status: chosen.0),
                         detail: detail, aside: standby ? detailStandbyAside : nil)
    }
    /// An Apple TV whose home theater group AudioSync plays to (P177).
    func nativeAirPlayPlaysThroughSpeakers(name: String) -> String {
        translated("\(name) plays through its home theater, which AudioSync already uses, so it's off.\nTurn the group off to use the Apple TV.", "\(name) 通过家庭影院播放，而 AudioSync 已使用该家庭影院，因此已关闭。\n关闭该组即可使用 Apple TV。")
    }
    /// A home theater group whose Apple TV AudioSync plays to by itself (P177).
    func nativeAirPlayAppleTVPlays(name: String) -> String {
        translated("AudioSync already plays to \(name)'s Apple TV, so the group is off.\nTurn the Apple TV off to use the group.", "AudioSync 已向 \(name) 的 Apple TV 播放，因此该组已关闭。\n关闭 Apple TV 即可使用该组。")
    }
    /// A member of a stereo pair or home theater group asks for a password
    /// AudioSync doesn't have, so the group went off (P176).
    func nativeAirPlayMemberNeedsPassword(member: String, target: String) -> String {
        translated("\(member) in \(target) asks for a password, so \(target) is off. Turn \(target) on again to enter it.", "\(target) 中的 \(member) 需要密码，因此 \(target) 已关闭。请重新开启 \(target) 并输入密码。")
    }
    /// A member of a stereo pair or home theater group switched on by
    /// itself while the group is listed (P176).
    func nativeAirPlayPlaysInGroup(name: String, group: String) -> String {
        translated("\(name) plays as part of \(group), so it stays off by itself.", "\(name) 已作为 \(group) 的一部分播放，因此单独保持关闭。")
    }

    // MARK: AirPlay pairing prompt

    func pairTitle(name: String) -> String { translated("Pair with \(name)", "与 \(name) 配对") }

    func pairPasswordMessage(name: String) -> String {
        translated("\(name) needs a password.\nEnter the one set in the Home app or the speaker's settings. Cancel turns the speaker off.", "\(name) 需要密码。\n请输入家庭 App 或扬声器设置中的密码。取消将关闭扬声器。")
    }

    /// The password prompt again, after the receiver turned the last one down.
    func pairWrongPasswordMessage(name: String) -> String {
        translated("\(name) didn't accept that password.\nEnter the one set in the Home app or the speaker's settings. Cancel turns the speaker off.", "\(name) 未接受该密码。\n请输入家庭 App 或扬声器设置中的密码。取消将关闭扬声器。")
    }

    /// AudioSync's own AirPlay sender pairs a receiver with the PIN it shows:
    /// an Apple TV, or a receiver reached over AirPlay 2. A receiver that asks
    /// for a code every time keeps no pairing, so its prompt doesn't promise one.
    func nativePairPINMessage(name: String, everyTime: Bool = false) -> String {
        translated("Enter the 4-digit code shown on \(name)." + (everyTime ? "" : " You need it only once.") + " Cancel turns the speaker off.", "请输入 \(name) 显示的 4 位配对码。" + (everyTime ? "" : "只需输入一次。") + "取消将关闭扬声器。")
    }

    /// The native PIN prompt again, after a PIN that didn't work (the
    /// receiver shows a code again, a new one or the same).
    func nativePairWrongPINMessage(name: String) -> String {
        translated("That code didn't work. Enter the code \(name) shows now. Cancel turns the speaker off.", "配对码无效。请输入 \(name) 当前显示的配对码。取消将关闭扬声器。")
    }

    /// In an AirPlay speaker's menu while AudioSync keeps its PIN pairing.
    var forgetPairing: String { localized("forgetPairing", "Forget Pairing") }
    var forgetPairingHelp: String { localized("forgetPairingHelp", "Removes the pairing AudioSync keeps, so the speaker asks for a code the next time you turn it on") }
    /// In an AirPlay speaker's menu while AudioSync holds the password typed
    /// for it, until AudioSync quits.
    var forgetPassword: String { localized("forgetPassword", "Forget Password") }
    var forgetPasswordHelp: String { localized("forgetPasswordHelp", "Removes the password AudioSync holds, so the speaker asks for it the next time you turn it on") }
    var pairPINOnlyPlaceholder: String { localized("pairPINOnlyPlaceholder", "Code") }
    var pairPasswordPlaceholder: String { localized("pairPasswordPlaceholder", "Password") }
    func pairPINFieldLabel(name: String) -> String { translated("Code for \(name)", "\(name) 的配对码") }
    func pairPasswordFieldLabel(name: String) -> String { translated("Password for \(name)", "\(name) 的密码") }
    var pair: String { localized("pair", "Pair") }
    /// Capture stopped on its own while streaming.
    func sourceStopped(_ error: SourceCapture.CaptureError, input: String) -> String {
        switch error {
        case .inputDisconnected, .inputNotFound:
            return translated("\(deviceName(input)) was disconnected, so streaming has stopped. ", "\(deviceName(input)) 已断开，串流已停止。")
                + translated("Plug it in again, or pick another source.", "请重新接入或选择其他来源。")
        case .inputHandsFree:
            return inputHandsFree
        case .appNotRunning(let bundleID):
            return sourceTerminated(name: SourceApps.name(for: bundleID))
        case .appsNotRunning, .ownProcessUnknown, .tapNotCreated, .formatUnusable, .aggregateDeviceFailed,
             .ioProcNotStarted, .inputBusy:
            return translated("AudioSync lost the audio from the selected source, so streaming has stopped. ", "AudioSync 已失去所选来源的音频，串流已停止。")
                + translated("Turn streaming on again, or pick another source.", "请重新开启串流或选择其他来源。")
        }
    }

    // MARK: Alerts

    /// A start AudioSync made on its own, with every speaker off.
    var chooseSpeakerBeforeStart: String { localized("chooseSpeakerBeforeStart", "Turn on at least one speaker first (under This Mac or Connected Speakers).") }
    /// The speaker list while streaming with every speaker off (`StreamingPolicy.showsNoSpeakerOn`).
    var noSpeakerOn: String { localized("noSpeakerOn", "No speaker is on. The first one you turn on starts playing.") }
    /// Streaming is on but the source hasn't played anything yet.
    /// `permissionInDoubt`: a tap source, and no tap in this app run has heard sound.
    func waitingForAudio(_ app: String?, permissionInDoubt: Bool = false) -> String {
        let waiting = app.map { translated("Waiting for audio from \($0).", "正在等待 \($0) 的音频。") } ?? translated("Waiting for audio.", "正在等待音频。")
        if permissionInDoubt {
            return waiting + translated("\nNo sound once it plays? In Privacy & Security → Screen & System Audio Recording, turn on “System Audio Recording Only”.", "\n播放后仍无声音？请在隐私与安全性 → 屏幕与系统音频录制中开启“仅系统音频录制”。")
        }
        if let app { return translated("Waiting for audio from \(app). Start playback there and it streams right away.", "正在等待 \(app) 的音频。开始播放后将立即串流。") }
        return translated("Waiting for audio. Play something and it streams right away.", "正在等待音频。播放内容后将立即串流。")
    }
    /// Streaming runs but no audio arrives; `source` names the app, nil for
    /// the whole system or an input device.
    func captureNotWorking(_ source: String?) -> String {
        translated("AudioSync gets no audio from \(source ?? "the selected source"). Click Open Settings and turn on “System Audio Recording Only”, then turn streaming off and on.", "AudioSync 无法获取\(source ?? "所选来源")的音频。请打开设置，开启“仅系统音频录制”，再关闭并重新开启串流。")
    }
    /// A session that heard sound gets only silence while its source plays
    /// (S451); `input` for an input device, whose permission reads as off.
    func captureSilenced(_ source: String?, input: Bool) -> String {
        if input {
            return translated("AudioSync lost microphone access, so every speaker is silent.\nClick Open Settings to allow it, then turn streaming off and on.", "AudioSync 已失去麦克风权限，所有扬声器均无声。\n请打开设置允许访问，再关闭并重新开启串流。")
        }
            return translated("\(source ?? "The source") is playing, but AudioSync gets only silence. ", "\(source ?? "音频来源")正在播放，但 AudioSync 只收到静音。")
            + translated("Turn its volume up, or click Open Settings and turn on “System Audio Recording Only”, then turn streaming off and on.", "请提高音量，或打开设置并开启“仅系统音频录制”，再关闭并重新开启串流。")
    }

    var unknownDevice: String { localized("unknownDevice", "Unknown device") }
    /// A device's name, or a placeholder when Core Audio can't read it.
    func deviceName(_ name: String) -> String { name.isEmpty ? unknownDevice : name }

    /// A local output that stalled again before playing 5 s; it stays on (S334).
    func outputLost(name: String) -> String { translated("\(name) was disconnected. It plays again as soon as it's back.", "\(name) 已断开连接，重新连接后将继续播放。") }

    /// A local output another process holds in hog mode; it stays on (S331). Windows' words
    /// without its Sound settings step: hog mode is the holding app's choice, with no Mac setting.
    func outputBusy(name: String) -> String {
        translated("\(name) is in use by another app.\nClose that app.", "\(name) 正被其他应用使用。\n请关闭该应用。")
    }

    /// A local output that ran away again within 30 s of its reopen; it plays on (S347).
    func outputLinkStruggling(name: String) -> String {
        translated("\(name)'s link is struggling. Turn the speaker off and on again.", "\(name) 的连接不稳定。请关闭并重新开启扬声器。")
    }

    /// `refusedCaptureRate`: the capture rate (Hz) when that was the reason.
    func outputCouldNotStart(names: [String], refusedCaptureRate: Double? = nil) -> String {
        let shown = listed(names)
        let deviceName = shown.isEmpty ? unknownDevice : shown
        let one = names.count <= 1
        let first = translated("\(deviceName) couldn't start, so " + (one ? "it's off. " : "they're off. "), "\(deviceName) 无法启动，已关闭。")
        let again = translated(one ? "turn the speaker on again." : "turn the speakers on again.", "重新开启扬声器。")
        guard let rate = refusedCaptureRate else {
            return first + translated("Close any app using " + (one ? "it" : "them") + ", then ", "请关闭占用设备的应用，然后") + again
        }
        let highest = kiloHertz(Double(EngineParts.highestCaptureRate))
        return first + translated("AudioSync captures the audio at \(kiloHertz(rate)), but plays it on local speakers ", "AudioSync 以 \(kiloHertz(rate)) 捕获音频，但本地扬声器")
            + translated("only up to \(highest). In Audio MIDI Setup, set your Mac's output device, or the input device ", "最高只支持 \(highest)。请在音频 MIDI 设置中，将 Mac 的输出设备或串流输入设备")
            + translated("you stream from, to \(highest) or lower, then ", "设为 \(highest) 或更低，然后") + again
    }

    /// "384 kHz", "352.8 kHz".
    private func kiloHertz(_ hz: Double) -> String {
        String(format: "%g kHz", (hz / 100).rounded() / 10)
    }

    func streamingStartMessage(for error: Error, input: String) -> String {
        if let reason = error as? SourceCapture.CaptureError {
            return captureFailureText(reason, input: input)
        }
        if let reason = error as? StreamEngine.StartError {
            switch reason {
            case .coreUnavailable: return engineSetupFailed
            }
        }
        return captureFailed
    }

    /// The audio core (linked into the app) couldn't build a session's parts,
    /// most likely because memory ran out.
    var engineSetupFailed: String { localized("engineSetupFailed", "AudioSync couldn't set up its audio engine, so streaming can't start.\nQuit AudioSync and open it again.") }
    private var inputHandsFree: String { translated("The selected input is a Bluetooth headset's hands-free microphone, which AudioSync doesn't record from. Pick another source.", "所选输入为蓝牙耳机的通话麦克风，AudioSync 不支持从该设备录音。请选择其他来源。") }


    private var captureFailed: String { localized("captureFailed", "AudioSync couldn't capture the selected source.\nTurn streaming off and on, or pick another source.") }
    /// Status codes stay out of these messages; the caller logs them.
    private func captureFailureText(_ error: SourceCapture.CaptureError, input: String) -> String {
        switch error {
        case .appNotRunning(let bundleID):
            return translated("\(SourceApps.name(for: bundleID)) is \(sourceNotRunningNote). Open it first, or pick another source.", "\(SourceApps.name(for: bundleID)) \(sourceNotRunningNote)。请先打开该应用或选择其他来源。")
        case .appsNotRunning(let bundleIDs):
            return translated("\(listed(bundleIDs.map(SourceApps.name(for:)))) are \(sourceNotRunningNote). ", "\(listed(bundleIDs.map(SourceApps.name(for:)))) \(sourceNotRunningNote)。")
                + translated("Open them first, or pick another source.", "请先打开这些应用或选择其他来源。")
        case .ownProcessUnknown:
            return translated("AudioSync couldn't capture its own sound to leave it out. Quit AudioSync and open it again.", "AudioSync 无法捕获并排除自身声音。请退出并重新打开 AudioSync。")
        case .tapNotCreated, .formatUnusable, .aggregateDeviceFailed, .ioProcNotStarted, .inputBusy:
            return captureFailed
        case .inputNotFound, .inputDisconnected:
            return translated("\(deviceName(input)) is not connected. Plug it in, or pick another source.", "\(deviceName(input)) 未连接。请接入或选择其他来源。")
        case .inputHandsFree:
            return inputHandsFree
        }
    }

    // MARK: Speakers, groups, menu bar

    var thisMacSection: String { localized("thisMacSection", "This Mac") }
    var connectedSection: String { localized("connectedSection", "Connected Speakers") }
    /// `hint`: the Local Network hint on screen, which carries the network
    /// advice in its place. `localNetworkRefused`: Local Network access was
    /// asked for and refused (`LocalNetworkHint.accessRefused`); until then
    /// the advice leaves it out.
    func airPlayNoneFound(hint: LocalNetworkHint = .none, localNetworkRefused: Bool = false) -> String {
        withNetworkAdvice(translated("No AirPlay speakers found yet.", "尚未发现 AirPlay 扬声器。"), hint: hint, refused: localNetworkRefused)
    }
    private func withNetworkAdvice(_ text: String, hint: LocalNetworkHint, refused: Bool) -> String {
        guard hint == .none else { return text }
        return text + " " + (refused ? networkAdvice : sameNetworkAdvice)
    }
    private var sameNetworkAdvice: String { translated("Make sure this Mac is on the same network as your speakers.", "请确保此 Mac 与扬声器处于同一网络。") }
    private var networkAdvice: String { translated("Allow AudioSync in System Settings → Privacy & Security → Local Network.", "请在系统设置 → 隐私与安全性 → 本地网络中允许 AudioSync。") }
    var thisMacNone: String { localized("thisMacNone", "No built-in output") }
    /// Connected Speakers while AirPlay discovery takes its first look.
    var lookingForSpeakers: String { localized("lookingForSpeakers", "Looking for speakers…") }
    var lookingForAirPlaySpeakers: String { localized("lookingForAirPlaySpeakers", "Looking for AirPlay speakers…") }
    /// A connected speaker's kind of output: the type icon's tooltip and part
    /// of the row's VoiceOver label. `airPlay2`: an AirPlay speaker the
    /// sender reaches over AirPlay 2.
    func speakerTag(_ tag: SpeakerTag, airPlay2: Bool = false) -> String {
        switch tag {
        case .airplay: return airPlay2 ? "AirPlay 2" : "AirPlay"
        case .systemAirPlay: return "macOS AirPlay"
        case .cast: return "Google Cast"
        case .builtIn: return localized("tagBuiltIn", "Built-in")
        case .bluetooth: return localized("tagBluetooth", "Bluetooth")
        case .usb: return "USB"
        case .hdmi: return "HDMI"
        case .displayPort: return "DisplayPort"
        case .thunderbolt: return "Thunderbolt"
        case .firewire: return "FireWire"
        case .pci: return "PCI"
        case .avb: return "AVB"
        case .virtual: return localized("tagVirtual", "Virtual")
        case .aggregate: return translated("Aggregate", "聚合设备")
        case .other: return translated("Other", "其他")
        }
    }

    /// A network speaker's type followed by its kind's word (P245): "AirPlay, TV".
    func speakerTag(_ tag: String, product: ProductKind) -> String {
        switch product {
        case .tv: return translated("\(tag), TV", "\(tag)，电视")
        case .setTop: return translated("\(tag), Streaming box", "\(tag)，机顶盒")
        case .speaker: return translated("\(tag), Smart speaker", "\(tag)，智能扬声器")
        case .soundbar: return translated("\(tag), Soundbar or receiver", "\(tag)，条形音箱或接收器")
        case .computer: return translated("\(tag), Computer", "\(tag)，电脑")
        case .unknown: return tag
        }
    }

    /// A speaker row's VoiceOver label: "Kitchen, Bluetooth".
    func speakerLabel(name: String, tag: String?) -> String {
        guard let tag else { return name }
        return "\(name), \(tag)"
    }
    /// The same, followed for a renamed speaker by the name it reports.
    func speakerLabel(name: String, tag: String?, renamedFrom system: String?) -> String {
        let label = speakerLabel(name: name, tag: tag)
        guard let system else { return label }
        return "\(label), \(renamedSpeaker(system: system))"
    }

    // The output device volume hint (DeviceVolume.swift, S198 to S200),
    // worded like the Windows app's with macOS in place of Windows.

    /// A whole percent as the user's locale writes it: "13%".
    func percent(_ value: Int) -> String {
        (Double(value) / 100).formatted(.percent.precision(.fractionLength(0)).locale(locale))
    }

    /// The hint under a switched-on local output's volume slider, and the
    /// tooltip of the compact panel's glyph.
    func deviceVolumeHint(_ hint: DeviceVolumeHint) -> String {
        switch hint {
        case .low(let n): return translated("macOS volume is \(percent(n))", "macOS 音量为 \(percent(n))")
        case .muted: return translated("Muted in macOS", "macOS 已静音")
        case .mutedAndLow(let n): return translated("Muted in macOS, volume \(percent(n))", "macOS 已静音，音量为 \(percent(n))")
        }
    }

    /// The one-click fix after the hint.
    func deviceVolumeFix(_ hint: DeviceVolumeHint) -> String {
        switch hint {
        case .low: return translated("Set to \(percent(DeviceVolumeHint.fixPercent))", "设为 \(percent(DeviceVolumeHint.fixPercent))")
        case .muted: return translated("Unmute", "取消静音")
        case .mutedAndLow: return translated("Unmute at \(percent(DeviceVolumeHint.fixPercent))", "取消静音并设为 \(percent(DeviceVolumeHint.fixPercent))")
        }
    }

    /// The hint's VoiceOver label, naming the output:
    /// "MacBook Pro Speakers: macOS volume is 13%".
    func deviceVolumeHintLabel(_ hint: DeviceVolumeHint, name: String) -> String {
        switch hint {
        case .low(let n): return translated("\(name): macOS volume is \(percent(n))", "\(name)：macOS 音量为 \(percent(n))")
        case .muted: return translated("\(name): muted in macOS", "\(name)：macOS 已静音")
        case .mutedAndLow(let n): return translated("\(name): muted in macOS, volume \(percent(n))", "\(name)：macOS 已静音，音量为 \(percent(n))")
        }
    }

    /// The fix's VoiceOver label: its visible text first, so Voice Control
    /// finds it by what is on screen, then the output.
    func deviceVolumeFixLabel(_ hint: DeviceVolumeHint, name: String) -> String {
        "\(deviceVolumeFix(hint)), \(name)"
    }

    /// The tooltip of the hint in the main window.
    var deviceVolumeHelp: String { localized("deviceVolumeHelp", "macOS has its own volume for each output, and it limits AudioSync's slider.") }
    /// The built-in speakers' value button, where other local rows show their delay: "System 60%".
    func systemVolumeValue(_ value: Int, muted: Bool = false) -> String {
        muted ? translated("System muted", "系统已静音") : translated("System \(percent(value))", "系统 \(percent(value))")
    }

    /// That button's tooltip and VoiceOver hint.
    func systemVolumeHelp(name: String) -> String { translated("Sets the macOS volume of \(name)", "设置 \(name) 的 macOS 音量") }

    /// That button's VoiceOver label, its visible word first so Voice Control finds it.
    var systemVolumeButton: String { localized("systemVolumeButton", "System volume") }
    /// The line above the slider in the built-in speakers' panel.
    var systemVolumeTitle: String { localized("systemVolumeTitle", "macOS volume") }
    /// The panel's slider, for VoiceOver.
    func systemVolumeSlider(of name: String) -> String { translated("macOS volume of \(name)", "\(name) 的 macOS 音量") }

    /// Under that slider when the device turned down the level set on it.
    var systemVolumeRefused: String { localized("systemVolumeRefused", "This output didn't accept the new volume.") }
    var noSpeakers: String { localized("noSpeakers", "No speakers found yet.") }
    /// The menu bar panel's list with no speaker and nothing hidden: "No
    /// speakers found yet." waits for AirPlay's first look, as on Windows.
    /// `airPlayStarting`: the sender isn't up yet and nothing stopped it.
    func panelNoSpeakers(airPlayFoundNone: Bool, airPlayStarting: Bool, networkEmpty: String) -> String {
        airPlayFoundNone ? noSpeakers : airPlayStarting ? lookingForSpeakers : networkEmpty
    }
    var masterVolume: String { localized("masterVolume", "Master volume") }
    var muteMaster: String { localized("muteMaster", "Mute Master Volume") }
    var unmuteMaster: String { localized("unmuteMaster", "Unmute Master Volume") }
    var openApp: String { localized("openApp", "Open AudioSync") }
    var quitApp: String { localized("quitApp", "Quit AudioSync") }
    var uninstallTitle: String { localized("uninstallTitle", "Uninstall") }
    var uninstallApp: String { localized("uninstallApp", "Uninstall AudioSync…") }
    var uninstallConfirm: String { localized("uninstallConfirm", "Move this copy of AudioSync and its local data to the Trash, remove the login item and reset preferences? Other copies with the same bundle identifier share these settings and pairings. Other players and their caches will not be changed. macOS privacy permissions may need to be reset in System Settings.") }
    var uninstallProceed: String { localized("uninstallProceed", "Uninstall") }
    var uninstallInstallFirst: String { localized("uninstallInstallFirst", "Uninstall is available for an installed AudioSync.app, not a mounted disk image or development build. Quit and remove the copy manually if needed.") }
    var uninstallFailed: String { localized("uninstallFailed", "Some uninstall steps failed. AudioSync will quit. Review the remaining items below.") }
    var uninstallLoginFailed: String { localized("uninstallLoginFailed", "Could not unregister the login item. Remove AudioSync in System Settings > General > Login Items.") }
    /// The menu bar panel's short Quit, next to Open AudioSync.
    var quitShort: String { localized("quitShort", "Quit") }
    var equalizer: String { localized("equalizer", "Equalizer") }
    var zones: String { localized("zones", "Zones") }
    /// The gear menu and the Speakers menu (Command-N).
    var newZone: String { localized("newZone", "New Zone from Active Speakers…") }
    var newZoneNeedsSpeakers: String { localized("newZoneNeedsSpeakers", "Turn on the speakers you want in the zone first, then create it.") }
    /// A speaker's ⋯ menu: a submenu of the other zones, then New Zone….
    var moveToZone: String { localized("moveToZone", "Move to Zone") }
    var newZoneItem: String { localized("newZoneItem", "New Zone…") }
    var removeFromZone: String { localized("removeFromZone", "Remove from Zone") }
    var renameZone: String { localized("renameZone", "Rename…") }
    func renameMessage(_ name: String) -> String { translated("Enter a new name for “\(name)”.", "请输入“\(name)”的新名称。") }
    var deleteZone: String { localized("deleteZone", "Delete Zone") }
    /// The question Delete Zone asks first, as Windows asks it.
    func deleteZoneTitle(_ name: String) -> String { translated("Delete “\(name)”?", "删除“\(name)”？") }
    var deleteZoneMessage: String { localized("deleteZoneMessage", "Its speakers go back to the speaker list.") }
    var deleteZoneConfirm: String { localized("deleteZoneConfirm", "Delete") }
    /// A zone header's count; `zoneWaiting` follows it when a member waits.
    func zoneCount(on: Int, of total: Int) -> String { translated("\(on) of \(total) on", "已开启 \(on)/\(total) 个") }
    func zoneWaiting(_ n: Int) -> String { translated(", \(n) waiting", "，\(n) 个等待中") }
    /// Ends the count of a zone whose members that are on all wait: " · Waiting: …".
    func zoneWaitNote(_ note: String) -> String { " · \(note)" }
    /// A zone none of whose members is here.
    func zoneNoneHere(_ total: Int) -> String { translated("None of \(total) found", "未发现任何设备（共 \(total) 个）") }
    /// A zone none of whose members is here because they all play as a stereo pair.
    func zonePlayingInPair(_ total: Int) -> String { translated("\(total) playing in a pair", "\(total) 个正在配对组中播放") }
    /// A zone with no member, until it is deleted.
    var zoneEmpty: String { localized("zoneEmpty", "No speakers") }
    /// A zone header's VoiceOver label and value.
    func zoneLabel(_ name: String) -> String { translated("\(name), zone", "\(name)，分区") }
    func zoneValue(on: Int, of total: Int, waiting: Int) -> String {
        translated("\(on) of \(total) speaker\(total == 1 ? "" : "s") on", "已开启 \(on)/\(total) 个扬声器") + (waiting > 0 ? zoneWaiting(waiting) : "")
    }
    func showZoneSpeakers(_ name: String) -> String { translated("Show speakers in \(name)", "显示 \(name) 中的扬声器") }
    func hideZoneSpeakers(_ name: String) -> String { translated("Hide speakers in \(name)", "隐藏 \(name) 中的扬声器") }
    /// A new zone's name when none was typed.
    func numberedZone(_ n: Int) -> String { translated("Zone \(n)", "分区 \(n)") }
    /// A zone member's compact row under its own section, after the full
    /// rows: the label above them (shown in capitals), what VoiceOver reads
    /// for its switch and for the chip that goes to its zone, and its menu.
    var inZones: String { localized("inZones", "In a zone") }
    func inZoneLabel(_ speaker: String, zone: String) -> String { translated("\(speaker), in \(zone)", "\(speaker)，位于 \(zone)") }
    func goToZoneLabel(_ zone: String) -> String { translated("Go to \(zone)", "前往 \(zone)") }
    var goToZone: String { localized("goToZone", "Go to Zone") }
    /// In a zone member's ⋯ menu under its zone: the other members go off.
    var onlyThisSpeaker: String { localized("onlyThisSpeaker", "Only This Speaker") }
    /// A zone member that plays as part of a stereo pair or home theater (S247).
    func zoneMemberInTarget(_ target: String) -> String { translated("Plays as part of \(target)", "作为 \(target) 的一部分播放") }
    /// The zone menu's way to put that target in the member's place.
    func useTargetInstead(_ target: String) -> String { translated("Use \(target) Instead", "改用 \(target)") }
    /// A stereo pair or home theater in a zone while this launch runs without AirPlay 2.
    var needsAirPlay2: String { localized("needsAirPlay2", "Needs AirPlay 2") }
    /// A zone member that isn't listed right now.
    var zoneMemberNotFound: String { localized("zoneMemberNotFound", "Not found") }
    /// A Cast member a zone click left off (S246).
    var castStayedOff: String { localized("castStayedOff", "Stayed off, since one Cast speaker plays at a time") }
    /// What VoiceOver says after Move to Zone and Delete Zone.
    func speakerMovedToZone(_ speaker: String, zone: String) -> String { translated("\(speaker) moved to \(zone)", "\(speaker) 已移至 \(zone)") }
    func zoneDeleted(_ name: String) -> String { translated("\(name) deleted", "\(name) 已删除") }
    /// The notice at the first launch after the groups became zones (S248).
    var groupsBecameZones: String { localized("groupsBecameZones", "Your groups are zones now. Each zone has its own volume, and its speakers show under it.") }
    // MARK: Speaker presets (S259 to S269)

    var presets: String { localized("presets", "Presets") }
    var savePreset: String { localized("savePreset", "Save as Preset…") }
    var savePresetTitle: String { localized("savePresetTitle", "Save Preset") }
    var savePresetMessage: String { localized("savePresetMessage", "Saves which speakers are on, every volume and the curve. Delays and the preamp stay out.") }
    var savePresetNeedsSpeakers: String { localized("savePresetNeedsSpeakers", "Turn on the speakers you want in the preset first, then save it.") }
    /// VoiceOver label of the preset name field, in the window's preset list and the Save Preset alert.
    var presetFieldLabel: String { localized("presetFieldLabel", "Preset name") }
    var presetPlaceholder: String { localized("presetPlaceholder", "Evening, Party…") }
    /// A new preset's name when none was typed.
    func numberedPreset(_ n: Int) -> String { translated("Preset \(n)", "预设 \(n)") }
    var renamePreset: String { localized("renamePreset", "Rename…") }
    var updatePreset: String { localized("updatePreset", "Update to Current Settings") }
    var deletePreset: String { localized("deletePreset", "Delete") }
    /// The Presets submenu while there is none.
    var noPresets: String { localized("noPresets", "No Presets") }
    var presetsEmpty: String { localized("presetsEmpty", "No presets yet.\nSet up your speakers, then choose Save as Preset.") }
    /// VoiceOver, on the Presets rows while no preset is picked.
    var choosePreset: String { localized("choosePreset", "Choose a Preset") }
    /// VoiceOver, on the list row of the preset the Presets row names.
    var presetInUseMark: String { localized("presetInUseMark", "In use") }
    /// A preset list row's second line: what the preset holds.
    func presetSummary(speakers: Int, master: Double) -> String {
        translated("\(speakers) \(speakers == 1 ? "speaker" : "speakers"), master \(Int(master.rounded()))%", "\(speakers) 个扬声器，主音量 \(Int(master.rounded()))%")
    }
    var showPresetList: String { localized("showPresetList", "Show presets") }
    var hidePresetList: String { localized("hidePresetList", "Hide presets") }
    /// What VoiceOver says after Save, Update and Delete.
    func presetSaved(_ name: String) -> String { translated("\(name) saved", "\(name) 已保存") }
    func presetUpdated(_ name: String) -> String { translated("\(name) updated", "\(name) 已更新") }
    func presetDeleted(_ name: String) -> String { translated("\(name) deleted", "\(name) 已删除") }
    /// The notice after a recall that left stored speakers off (S265).
    var presetLeftOffTitle: String { localized("presetLeftOffTitle", "Some speakers stayed off") }
    func presetLeftOff(_ preset: String, _ list: String) -> String { translated("“\(preset)” is on. Stayed off: \(list).", "“\(preset)”已开启。保持关闭：\(list)。") }
    func presetNothingChanged(_ preset: String, _ list: String) -> String {
        translated("Nothing changed: no speaker in “\(preset)” can play now. \(list).", "未更改：“\(preset)”中没有扬声器可播放。\(list)。")
    }
    func presetMemberLeftOff(_ name: String, _ reason: String) -> String { "\(name) (\(reason))" }
    func presetMemberList(_ items: [String]) -> String { items.joined(separator: ", ") }
    var presetHidden: String { localized("presetHidden", "Hidden") }
    var presetBusy: String { localized("presetBusy", "In use by another app") }
    var rename: String { localized("rename", "Rename") }
    /// In a speaker's ⋯ menu and right-click menu: edits its name in the row.
    var renameSpeaker: String { localized("renameSpeaker", "Rename…") }
    /// The name field's VoiceOver label; the field's placeholder is the
    /// system name, which an empty field brings back.
    func nameField(for name: String) -> String { translated("Name for \(name)", "\(name) 的名称") }
    /// What VoiceOver adds on a speaker's or a zone's rename field, as on Windows.
    var speakerNameFieldHint: String { localized("speakerNameFieldHint", "Press Return to apply or Escape to cancel. Leave it empty for the device's own name.") }
    var zoneNameFieldHint: String { localized("zoneNameFieldHint", "Press Return to apply or Escape to cancel.") }
    /// The tooltip on a speaker's name: the full name, which the row may
    /// truncate, then how to rename it.
    func speakerNameHelp(name: String, system: String, renamed: Bool) -> String {
        renamed ? translated("\(name)\nDevice name: \(system). Double-click to rename.", "\(name)\n设备名称：\(system)。双击重命名。") : translated("\(name)\nDouble-click to rename.", "\(name)\n双击重命名。")
    }
    /// The same in the menu bar panel, where a click switches the speaker
    /// and nothing renames it.
    func panelNameHelp(name: String, renamedFrom: String?) -> String {
        renamedFrom.map { translated("\(name)\nDevice name: \($0)", "\(name)\n设备名称：\($0)") } ?? name
    }
    /// What VoiceOver adds after a renamed speaker's label.
    func renamedSpeaker(system: String) -> String { translated("device name \(system)", "设备名称 \(system)") }
    /// Last in a speaker's ⋯ menu and right-click menu; never on the reference.
    var hideSpeaker: String { localized("hideSpeaker", "Hide Speaker") }
    var hideSpeakerHelp: String { localized("hideSpeakerHelp", "Turns the speaker off and takes it out of the speaker lists. Hidden Speakers brings it back.") }
    /// The menu bar panel's list when every speaker in it is hidden: the panel has no gear menu.
    var panelAllHidden: String { localized("panelAllHidden", "Every speaker is hidden.") }
    var panelConnectedHidden: String { localized("panelConnectedHidden", "Every connected speaker is hidden.") }
    /// What VoiceOver says after Hide Speaker and after choosing a hidden speaker.
    func speakerHidden(_ name: String) -> String { translated("\(name) hidden", "\(name) 已隐藏") }
    func speakerShown(_ name: String) -> String { translated("\(name) shown", "\(name) 已显示") }
    /// The submenu in the Speakers menu and the list in Settings.
    var hiddenSpeakers: String { localized("hiddenSpeakers", "Hidden Speakers") }
    var noHiddenSpeakers: String { localized("noHiddenSpeakers", "No hidden speakers") }
    /// The button beside a hidden speaker in Settings; VoiceOver hears which one.
    var unhide: String { localized("unhide", "Unhide") }
    func unhideLabel(_ entry: String) -> String { translated("Unhide \(entry)", "取消隐藏 \(entry)") }
    func hiddenSpeakerEntry(name: String, kind: String) -> String {
        kind.isEmpty ? name : "\(name) (\(kind))"
    }
    func hiddenSpeakerEntryAbsent(name: String, kind: String) -> String {
        kind.isEmpty ? translated("\(name) (not found)", "\(name)（未找到）") : translated("\(name) (\(kind), not found)", "\(name)（\(kind)，未找到）")
    }
    /// A section whose every speaker is hidden.
    var allSpeakersHidden: String { localized("allSpeakersHidden", "Every speaker here is hidden. Unhide them in Settings, in the gear menu.") }
    /// Connected Speakers with no row: every speaker hidden, else `networkEmpty`.
    func connectedEmpty(allHidden: Bool, networkEmpty: String) -> String {
        allHidden ? allSpeakersHidden : networkEmpty
    }
    /// Connected Speakers with no speaker at all. Once AirPlay and Google
    /// Cast both found none: what is missing, then with `fix` (the main
    /// window) the one likely fix on a second line. Otherwise the network note.
    func networkEmpty(airPlayNone: Bool, cast: CastListState, hint: LocalNetworkHint = .none,
                      localNetworkRefused: Bool = false, airPlaySearching: Bool = false, fix: Bool) -> String {
        if airPlayNone && !airPlaySearching && (cast == .quiet || cast == .noneFound) {
            guard fix else { return noSpeakers }
            return noSpeakers + "\n" + (localNetworkRefused ? allowLocalNetwork : checkSameNetwork)
        }
        return networkSpeakersNote(airPlayNone: airPlayNone, cast: cast, hint: hint,
                                   localNetworkRefused: localNetworkRefused, airPlaySearching: airPlaySearching)
            ?? airPlayNoneFound(hint: hint, localNetworkRefused: localNetworkRefused)
    }
    /// The Local Network hint row under an empty list; none once the list's
    /// own lines give the fix or say every speaker is hidden.
    func emptyListHint(_ empty: String, hint: String?) -> String? {
        empty.hasPrefix(noSpeakers) || empty == allSpeakersHidden ? nil : hint
    }
    var checkSameNetwork: String { localized("checkSameNetwork", "Check that this Mac and your speakers are on the same network.") }
    var allowLocalNetwork: String { localized("allowLocalNetwork", "Allow AudioSync in System Settings → Privacy & Security → Local Network.") }
    var cancel: String { localized("cancel", "Cancel") }
    var autoConnect: String { localized("autoConnect", "Auto-Connect When Available") }
    var launchAtLogin: String { localized("launchAtLogin", "Launch at Login") }
    var hideDockIcon: String { localized("hideDockIcon", "Hide Dock Icon When Window Closes") }
    var hideDockIconOn: String { localized("hideDockIconOn", "When the window closes, AudioSync leaves the Dock and keeps running in the menu bar.") }
    var hideDockIconOff: String { localized("hideDockIconOff", "When this is off, the Dock icon stays.") }
    var resumeAfterSleep: String { localized("resumeAfterSleep", "Resume Playback After Sleep") }
    var resumeAfterSleepInfo: String { localized("resumeAfterSleepInfo", "When your Mac wakes, the song that was playing continues once your speakers are back.") }
    /// Settings > Speakers: release AirPlay and Cast speakers after a silence (S483).
    var releaseWhenQuiet: String { localized("releaseWhenQuiet", "Auto-disconnect AirPlay and Cast") }
    var releaseWhenQuietInfo: String { localized("releaseWhenQuietInfo", "Reconnects when sound plays.") }
    /// "After [15] min of silence", the field between the two.
    var releaseAfter: String { localized("releaseAfter", "After") }
    var releaseMinutesUnit: String { localized("releaseMinutesUnit", "min of silence") }
    var releaseMinutesLabel: String { localized("releaseMinutesLabel", "Minutes of silence before AirPlay and Cast speakers disconnect") }
    var releaseMinutesRange: String { localized("releaseMinutesRange", "1 to 240 minutes") }
    var launchAtLoginFailed: String { localized("launchAtLoginFailed", "macOS didn't let AudioSync launch at login.\nAdd it in System Settings → General → Login Items.") }
    var launchAtLoginMoveToApplications: String { localized("launchAtLoginMoveToApplications", "Move AudioSync to the Applications folder and open it from there to turn on Launch at Login.") }
    var launchAtLoginOffFailed: String { localized("launchAtLoginOffFailed", "macOS didn't let AudioSync stop launching at login.\nRemove it in System Settings → General → Login Items.") }
    func automationDenied(_ app: String) -> String {
        translated("AudioSync can't control \(app), so Now Playing can't show its track.\nClick Open Settings to allow it.", "AudioSync 无法控制 \(app)，因此无法显示其正在播放的曲目。\n请打开设置允许访问。")
    }
    var openSettings: String { localized("openSettings", "Open Settings") }
    var openSettingsHint: String { localized("openSettingsHint", "Opens System Settings at the right privacy setting") }
    /// The explanation shown before a feature makes macOS ask for `permission`.
    func permissionTitle(_ permission: Permission) -> String {
        switch permission {
        case .localNetwork: return translated("Find speakers on your network", "查找网络中的扬声器")
        case .audioCapture: return translated("Capture your Mac's audio", "捕获 Mac 的音频")
        case .microphone: return translated("Use the microphone or an input", "使用麦克风或输入设备")
        case .automation: return translated("Show Now Playing for Spotify and Music", "显示 Spotify 和音乐的正在播放信息")
        case .accessibility: return translated("Let the volume keys change AudioSync's volume", "允许音量键控制 AudioSync 音量")
        }
    }
    func permissionReason(_ permission: Permission) -> String {
        switch permission {
        case .localNetwork:
            return translated("AudioSync looks for AirPlay and Google Cast speakers on your network. macOS asks you to allow this next.", "AudioSync 会搜索网络中的 AirPlay 和 Google Cast 扬声器。接下来 macOS 将请求授权。")
        case .audioCapture:
            return translated("AudioSync captures the audio you pick so it can play it on your speakers. macOS asks you to allow this next.", "AudioSync 捕获所选音频以在扬声器上播放。接下来 macOS 将请求授权。")
        case .microphone:
            return translated("AudioSync listens to the input you pick, or the microphone when you calibrate.\nmacOS asks you next.", "AudioSync 监听所选输入或校准时使用的麦克风。\n接下来 macOS 将请求授权。")
        case .automation:
            return translated("Now Playing reads the track from Spotify and Music and gives you their play controls. macOS asks once for each app.", "正在播放功能读取 Spotify 和音乐的曲目信息并提供播放控制。macOS 会为每个应用请求一次授权。")
        case .accessibility:
            return translated("While streaming is on, the volume keys change AudioSync's master volume. macOS asks you to allow AudioSync under Accessibility next.", "串流开启时，音量键将控制 AudioSync 主音量。接下来 macOS 将请求辅助功能授权。")
        }
    }
    var permissionContinue: String { localized("permissionContinue", "Continue") }
    var permissionNotNow: String { localized("permissionNotNow", "Not Now") }
    // MARK: Permission setup window

    var setupTitle: String { localized("setupTitle", "Permissions") }
    var setupHeading: String { localized("setupHeading", "Before you start") }
    var setupIntro: String { localized("setupIntro", "macOS asks before AudioSync can find speakers or capture sound. Allow both now, and streaming won't stop later to ask.") }
    /// Over the microphone and Automation rows.
    var setupLater: String { localized("setupLater", "Only when you use them") }
    func setupDetail(_ permission: Permission) -> String {
        switch permission {
        case .localNetwork:
            return translated("Finds AirPlay and Google Cast speakers. In System Settings → Privacy & Security → Local Network.", "查找 AirPlay 和 Google Cast 扬声器。位于系统设置 → 隐私与安全性 → 本地网络。")
        case .audioCapture:
            return translated("Plays what your Mac plays on your speakers. In System Settings → Privacy & Security → Screen & System Audio Recording.", "在扬声器上播放 Mac 的声音。位于系统设置 → 隐私与安全性 → 屏幕与系统音频录制。")
        case .microphone:
            return translated("For an input device as the source, or to calibrate a speaker with the microphone.", "用于选择输入设备作为音频来源，或使用麦克风校准扬声器。")
        case .automation:
            return translated("Shows the track playing in Spotify or Music. macOS asks once for each app.", "显示 Spotify 或音乐当前播放的曲目。macOS 为每个应用请求一次授权。")
        case .accessibility:
            return translated("Only while Volume Keys Control AudioSync is on in Settings. In System Settings → Privacy & Security → Accessibility.", "仅在设置中开启音量键控制 AudioSync 时使用。位于系统设置 → 隐私与安全性 → 辅助功能。")
        }
    }
    func setupState(_ state: SetupRowState) -> String {
        switch state {
        case .notAsked: return translated("Not asked yet", "尚未请求")
        case .waiting: return translated("Waiting for your answer", "等待你的选择")
        case .allowed: return translated("Allowed", "已允许")
        case .denied: return translated("Not allowed", "未允许")
        case .askedUnknown: return translated("Asked. If you didn't allow it, turn it on in System Settings.", "已请求。如果未允许，请在系统设置中开启。")
        }
    }
    var setupAllow: String { localized("setupAllow", "Allow Access") }
    var setupAsking: String { localized("setupAsking", "Asking…") }
    var setupDone: String { localized("setupDone", "Done") }
    var setupSkip: String { localized("setupSkip", "Skip for Now") }
    /// The microphone row's own button.
    var setupAllowOne: String { localized("setupAllowOne", "Allow") }
    /// VoiceOver's name for `setupAllowOne`.
    var setupAllowMicrophone: String { localized("setupAllowMicrophone", "Allow Microphone") }
    /// VoiceOver's name for a row's Open Settings button.
    func setupOpenSettings(_ permission: Permission) -> String {
        switch permission {
        case .localNetwork: return translated("\(openSettings), Local Network", "\(openSettings)， 本地网络")
        case .audioCapture: return translated("\(openSettings), Screen & System Audio Recording", "\(openSettings)，屏幕与系统音频录制")
        case .microphone: return translated("\(openSettings), Microphone", "\(openSettings)，麦克风")
        case .automation: return translated("\(openSettings), Automation", "\(openSettings)，自动化")
        case .accessibility: return translated("\(openSettings), Accessibility", "\(openSettings)，辅助功能")
        }
    }
    /// The app menu item that opens the window again.
    var setupMenu: String { localized("setupMenu", "Check Setup…") }
    var setupWindowTitle: String { localized("setupWindowTitle", "Setup") }
    /// Over the Local Network and audio capture rows.
    var setupNeeded: String { localized("setupNeeded", "Needed to stream") }
    /// A row's state line, worded for what macOS can report about it.
    func setupState(_ permission: Permission, _ state: SetupRowState) -> String {
        switch (permission, state) {
        case (.audioCapture, .allowed):
            return translated("Allowed. AudioSync heard your Mac's audio.", "已允许。AudioSync 已收到 Mac 音频。")
        case (.audioCapture, .askedUnknown):
            return translated("Asked. macOS doesn't report the answer, so this turns to Allowed the first time AudioSync hears your Mac's audio.", "已请求。macOS 不报告授权结果，因此首次收到 Mac 音频时将显示已允许。")
        case (.accessibility, .notAsked):
            return translated("Not asked yet. macOS asks the first time you start streaming with this switch on.", "尚未请求。开启此开关并首次开始串流时，macOS 会请求授权。")
        case (.accessibility, .denied):
            return translated("Not allowed. The volume keys keep changing the Mac's volume.", "未允许。音量键仍控制 Mac 音量。")
        case (_, .denied):
            return translated("Not allowed. Turn it on in System Settings.", "未允许。请在系统设置中开启。")
        default:
            return setupState(state)
        }
    }
    /// The Automation row's players, named as in its title.
    func setupPlayer(_ bundleID: String) -> String {
        bundleID == NowPlayingMonitor.spotify ? "Spotify" : translated("Music", "音乐")
    }
    /// The Automation row's state line, one sentence per player.
    func setupAutomation(_ names: [String], _ verdicts: [AutomationConsent.Verdict]) -> String {
        zip(names, verdicts).map { player -> String in
            switch player.1 {
            case .allowed: return translated("\(player.0) allowed.", "\(player.0) 已允许。")
            case .denied: return translated("\(player.0) not allowed.", "\(player.0) 未允许。")
            case .undecided: return translated("\(player.0) not asked yet.", "\(player.0) 尚未请求。")
            }
        }.joined(separator: " ")
    }
    func setupName(_ permission: Permission) -> String {
        switch permission {
        case .localNetwork: return translated("Local Network", "本地网络")
        case .audioCapture: return translated("Audio capture", "音频捕获")
        case .microphone: return translated("Microphone", "麦克风")
        case .automation: return translated("Now Playing", "正在播放")
        case .accessibility: return translated("Volume keys", "音量键")
        }
    }
    func setupSummaryHeading(_ summary: SetupSummary) -> String {
        summary.ready ? translated("Ready to stream", "可以开始串流") : translated("Not ready to stream", "尚未准备好串流")
    }
    func setupSummaryLine(_ summary: SetupSummary) -> String {
        var parts: [String] = []
        if !summary.missing.isEmpty {
            let names = summary.missing.map(setupName).joined(separator: translated(" and ", "、"))
            parts.append(names + translated((summary.missing.count > 1 ? " are" : " is") + " not allowed yet.", " 尚未允许。"))
        }
        if summary.captureUnconfirmed {
            parts.append(translated("Audio capture is confirmed the first time AudioSync hears sound.", "AudioSync 首次收到声音时将确认音频捕获权限。"))
        }
        if !summary.refused.isEmpty {
            parts.append(translated("Not allowed, used only when you need them: \(summary.refused.map(setupName).joined(separator: ", ")).", "未允许，仅在需要时使用：\(summary.refused.map(setupName).joined(separator: ", "))。"))
        }
        return parts.isEmpty ? translated("Everything AudioSync asked for is allowed.", "AudioSync 请求的所有权限均已允许。") : parts.joined(separator: " ")
    }
    /// VoiceOver's line when a row turns allowed or refused.
    func setupAnnouncement(_ permission: Permission, _ state: SetupRowState) -> String {
        "\(setupName(permission)), \(setupState(state))"
    }
    /// AirPlay has found nothing for a while and AudioSync can't tell whether
    /// Local Network access is the reason.
    var localNetworkHint: String { localized("localNetworkHint", "If you expect AirPlay speakers, make sure this Mac is on the same network as them, and that AudioSync is allowed in System Settings → Privacy & Security → Local Network.") }
    /// The menu bar panel's one-line version of `localNetworkHint`.
    var localNetworkHintShort: String { localized("localNetworkHintShort", "Speakers missing? Check Local Network access.") }
    /// macOS denies AudioSync Local Network access.
    var localNetworkDenied: String { localized("localNetworkDenied", "AudioSync isn't allowed on the local network, so it can't find AirPlay speakers. Turn on AudioSync in System Settings → Privacy & Security → Local Network.") }
    /// The menu bar panel's one-line version of `localNetworkDenied`.
    var localNetworkDeniedShort: String { localized("localNetworkDeniedShort", "Local Network access is off for AudioSync.") }
    /// The hint's text in the window (`short`: in the menu bar panel); nil: none.
    func localNetworkHint(_ hint: LocalNetworkHint, short: Bool) -> String? {
        switch hint {
        case .none: return nil
        case .denied: return short ? localNetworkDeniedShort : localNetworkDenied
        case .possible: return short ? localNetworkHintShort : localNetworkHint
        }
    }
    var openLocalNetworkSettings: String { localized("openLocalNetworkSettings", "Open Local Network Settings") }
    var launchAtLoginNeedsApproval: String { localized("launchAtLoginNeedsApproval", "Allow AudioSync in System Settings → General → Login Items & Extensions to finish turning on Launch at Login.") }
    var syncAdjust: String { localized("syncAdjust", "Adjust sync") }
    /// The hint under a local speaker's delay field: what the value is
    /// relative to (S181). Without the Mac's built-in speakers listed, the
    /// values only count against each other.
    func offsetHint(hasReference: Bool) -> String {
        (hasReference ? translated("Compared with the built-in speakers.", "以内置扬声器为参考。") : translated("Lowest value plays first.", "数值最小的扬声器先播放。"))
            + translated(" Early? Raise it. Late? Lower it.", " 提前？调高。滞后？调低。")
    }
    /// The AirPlay delay (S178, S181): one field, the user's extra delay A.
    var airPlayDelay: String { localized("airPlayDelay", "AirPlay Delay") }
    var airPlayDelayHint: String { localized("airPlayDelayHint", "Extra delay for AirPlay speakers. Late? Raise it.") }
    let millisecondsUnit = "ms"

    // MARK: Google Cast speakers

    /// The note under a speaker's name, also read in its VoiceOver hint:
    /// what a Cast speaker does, what an AirPlay speaker's PIN or password
    /// prompt waits for, that an AirPlay 2 speaker waits, that an
    /// AirPlay speaker is off the network, or what a stereo pair or home
    /// theater group is made of. A speaker another device took says that
    /// first.
    func rowNote(cast: CastRow?, waitingForAirPlay2: Bool, waitingForPtp: Bool = false, reconnecting: Bool = false,
                 taken: Bool = false, codeWait: NativeCodeWait? = nil, name: String = "",
                 unannounced: Bool, target: AirPlayTargetRow?) -> String? {
        if taken { return inUseByAnotherDevice }
        if let cast { return castNote(cast) }
        switch codeWait {
        case .password?: return waitingForPassword
        case .pin?: return enterCodeShown(on: name)
        case nil: break
        }
        if waitingForPtp { return self.waitingForPtp }
        if waitingForAirPlay2 { return self.waitingForAirPlay2 }
        if reconnecting { return self.reconnecting }
        if unannounced { return notOnNetwork }
        return target.map(airPlayTargetNote)
    }
    /// The `rowNote` a menu bar panel row shows next to the name.
    func panelRowNote(_ note: String?) -> String? {
        note == notOnNetwork ? notOnNetworkShort : note
    }
    /// A stereo pair or home theater group: its kind and members, or the
    /// members that are missing (P176, P181).
    func airPlayTargetNote(_ target: AirPlayTargetRow) -> String {
        let kind = target.kind == .stereoPair ? translated("Stereo pair", "立体声组合") : translated("Home theater group", "家庭影院组")
        if target.incomplete {
            return target.missing.isEmpty ? kind + translated(", a speaker is missing", "，缺少一个扬声器") : kind + translated(", missing ", "，缺少 ") + listed(target.missing)
        }
        return target.members.isEmpty ? kind : kind + ": " + listed(target.members)
    }
    /// Under a Cast speaker's name: where one that is on stands, and that a
    /// group is one, with its members once it reports them; nil otherwise.
    func castNote(_ row: CastRow) -> String? {
        switch row.status {
        case .connecting: return translated("Connecting…", "正在连接…")
        case .reconnecting: return translated("Reconnecting…", "正在重新连接…")
        case .paused: return castPaused
        case .playing where row.muted: return row.group == nil ? translated("Muted on the speaker", "扬声器已静音") : translated("Muted on the group", "群组已静音")
        case .playing, .idle: return row.group.map(castGroupNote) ?? (row.manual ? castAddedByAddress : nil)
        }
    }
    var castPaused: String { localized("castPaused", "Paused on the speaker") }
    func castGroupNote(_ members: CastGroupMembers) -> String {
        switch members {
        case .notReported: return translated("Google Cast group", "Google Cast 群组")
        case .unknown: return translated("Google Cast group, members unknown", "Google Cast 群组，成员未知")
        case .known(let names): return translated("Google Cast group: ", "Google Cast 群组：") + listed(names)
        }
    }
    /// "A", "A and B", "A, B and C".
    func listed(_ names: [String]) -> String {
        guard let last = names.last, names.count > 1 else { return names.first ?? "" }
        return names.dropLast().joined(separator: translated(", ", "、")) + translated(" and ", "和") + last
    }
    /// Under a Cast speaker's volume while it connects or plays.
    var castMute: String { localized("castMute", "Mute") }
    var castUnmute: String { localized("castUnmute", "Unmute") }
    var castMuteHelp: String { localized("castMuteHelp", "Mutes the speaker itself") }
    var castUnmuteHelp: String { localized("castUnmuteHelp", "Unmutes the speaker itself") }
    var castResync: String { localized("castResync", "Resync") }
    var castResyncHelp: String { localized("castResyncHelp", "Restarts the stream, with a short gap, so this speaker plays at its offset again") }
    /// What VoiceOver reads for those buttons: the button's text, so Voice
    /// Control finds it by what it shows, then the speaker ("Mute, Kitchen").
    func castButtonLabel(_ text: String, name: String) -> String { "\(text), \(name)" }

    // A Google Cast speaker added by address when discovery can't find it (C18).
    var castAddByAddress: String { localized("castAddByAddress", "Add by Address…") }
    var castAddTitle: String { localized("castAddTitle", "Add a Cast Speaker by Address") }
    var castAddBody: String { localized("castAddBody", "For a Google Cast speaker that doesn't show up.\nEnter its IP address or host name (add :port if it isn't 8009).") }
    var castAddField: String { localized("castAddField", "Address") }
    var castAddInvalid: String { localized("castAddInvalid", "That isn't an IP address or host name. Check it and try again.") }
    var castAddNotFound: String { localized("castAddNotFound", "AudioSync couldn't find a speaker at that address. Check that it's on and try again.") }
    /// The Add button and its spinner while the address is tried.
    var castAddChecking: String { localized("castAddChecking", "Checking…") }
    func castAddProblem(_ problem: CastAddProblem) -> String {
        switch problem {
        case .unreadable: return castAddInvalid
        case .notFound: return castAddNotFound
        }
    }
    var castAdd: String { localized("castAdd", "Add") }
    var castRemove: String { localized("castRemove", "Remove") }
    /// Under the name of a speaker added by address until a search finds it.
    var castAddedByAddress: String { localized("castAddedByAddress", "Added by address") }
    /// The volume slider's hint when the device's volume can't be changed.
    var castVolumeFixed: String { localized("castVolumeFixed", "This speaker's volume can't be changed from AudioSync.") }
    /// Why a speaker's volume slider is dimmed, as its hint and tooltip; nil while it moves.
    func volumeLocked(enabled: Bool, cast: CastRow?) -> String? {
        if cast?.volumeFixed == true { return castVolumeFixed }
        if !enabled { return volumeSpeakerOff }
        return cast?.live == false ? castVolumeNotLive : nil
    }
    var volumeSpeakerOff: String { localized("volumeSpeakerOff", "Turn this speaker on to change its volume.") }
    var castVolumeNotLive: String { localized("castVolumeNotLive", "This speaker's volume can be changed while AudioSync plays to it.") }
    /// Under a Cast speaker's delay field, in place of the sync hint (CAST_SPEC C74-C77).
    var castSyncHint: String { localized("castSyncHint", "Set by ear. Check it each time it starts. Late? Raise it. Early? Lower it.") }
    /// What Connected Speakers says about the network speakers it doesn't
    /// list: no AirPlay speaker (`airPlayNone`), then how the Google Cast
    /// search goes; nil when there is nothing to say. `hint`: the Local
    /// Network hint on screen next to it.
    /// `airPlaySearching`: AirPlay discovery has listed nothing yet but is
    /// still within its first look (`AirPlaySearch`), so the note says it is
    /// looking instead of giving network advice.
    func networkSpeakersNote(airPlayNone: Bool, cast: CastListState, hint: LocalNetworkHint = .none,
                             localNetworkRefused: Bool = false, airPlaySearching: Bool = false) -> String? {
        let refused = localNetworkRefused
        if airPlayNone && airPlaySearching {
            if case .searching = cast { return lookingForSpeakers }
            guard let castNote = castList(cast, hint: hint, localNetworkRefused: refused) else { return lookingForSpeakers }
            return lookingForAirPlaySpeakers + " " + castNote
        }
        switch (airPlayNone, cast) {
        case (true, .noneFound):
            return withNetworkAdvice(translated("No AirPlay or Google Cast speakers found yet.", "尚未发现 AirPlay 或 Google Cast 扬声器。"), hint: hint, refused: refused)
        case (true, .quiet): return airPlayNoneFound(hint: hint, localNetworkRefused: refused)
        case (true, _):
            return airPlayNoneFound(hint: hint, localNetworkRefused: refused) + " "
                + (castList(cast, hint: hint, localNetworkRefused: refused) ?? "")
        case (false, _): return castList(cast, hint: hint, localNetworkRefused: refused)
        }
    }
    /// The Google Cast search while it lists no speaker; nil when quiet.
    func castList(_ state: CastListState, hint: LocalNetworkHint = .none, localNetworkRefused: Bool = false) -> String? {
        switch state {
        case .quiet: return nil
        case .searching: return translated("Looking for Google Cast speakers…", "正在搜索 Google Cast 扬声器…")
        case .noneFound:
            return withNetworkAdvice(translated("No Google Cast speakers found yet.", "尚未发现 Google Cast 扬声器。"), hint: hint,
                                               refused: localNetworkRefused)
        case .failed: return translated("AudioSync can't look for Google Cast speakers right now. Restart AudioSync to try again.", "AudioSync 当前无法搜索 Google Cast 扬声器。请重新启动后重试。")
        }
    }

    /// The notice when the Cast sender stopped working with `speaker` on.
    func castSenderStopped(speaker: String) -> String {
        translated("Google Cast stopped working, so \(speaker) is off. Restart AudioSync.", "Google Cast 已停止工作，\(speaker) 已关闭。请重新启动 AudioSync。")
    }

    /// The notice when the AirPlay speakers can't wait as long as the Cast
    /// speaker's offset asks; `tenths` of a second, shown as "1.5".
    func airPlayAheadOfCast(tenths: Int, speaker: String) -> String {
        translated("AirPlay speakers play about \(tenths / 10).\(tenths % 10) s ahead of \(speaker): they wait 20 s at most.\nLower its offset to keep them together.", "AirPlay 扬声器比 \(speaker) 提前约 \(tenths / 10).\(tenths % 10) 秒播放：最多等待 20 秒。\n请减小其偏移以保持同步。")
    }

    /// The notice when a Cast speaker can't play, or stopped, and is off.
    func castProblem(_ problem: CastProblem, name: String) -> String {
        switch problem {
        case .busy:
            return translated("Only one Google Cast speaker can play at a time, so \(name) stays off. Turn the other one off first.", "一次只能播放一个 Google Cast 扬声器，因此 \(name) 保持关闭。请先关闭另一个。")
        case .notResponding:
            return translated("\(name) isn't responding, so it's off. Check that it's on and on this Mac's network, then turn it on again.", "\(name) 未响应，已关闭。请确认已开启且与 Mac 位于同一网络，再重新开启。")
        case .refused:
            return translated("\(name) declined the stream, so it's off. Turn it on again to try once more.", "\(name) 拒绝串流，已关闭。请重新开启后重试。")
        case .blocked:
            return translated("\(name) couldn't reach the stream on this Mac, so it's off.\nAllow AudioSync in System Settings → Network → Firewall.", "\(name) 无法访问 Mac 上的串流，已关闭。\n请在系统设置 → 网络 → 防火墙中允许 AudioSync。")
        case .takenOver:
            return translated("\(name) stopped AudioSync's stream, so it's off. Turn it on again to stream to it.", "\(name) 停止了 AudioSync 的串流，已关闭。请重新开启后播放。")
        case .connectionLost:
            return translated("\(name) lost its connection, so it's off. Turn it on again to reconnect.", "\(name) 已断开连接，已关闭。请重新开启后连接。")
        case .searchStopped:
            return translated("AudioSync stopped looking for Google Cast speakers, so \(name) is off. Restart AudioSync to try again.", "AudioSync 已停止搜索 Google Cast 扬声器，因此 \(name) 已关闭。请重新启动后重试。")
        case .notGenuine:
            return translated("\(name) couldn't prove it's a genuine Google Cast speaker, so it's off.\nIf you trust it, remove it and add it again.", "\(name) 无法证明是真实的 Google Cast 扬声器，已关闭。\n若信任该设备，请移除后重新添加。")
        case .unauthenticated:
            return translated("\(name) didn't prove it's a genuine Google Cast speaker, but plays anyway.\nTurn it off if you don't know it.", "\(name) 未能证明是真实的 Google Cast 扬声器，但仍在播放。\n若不认识该设备，请关闭它。")
        }
    }

    // MARK: Equalizer

    var equalizerTitle: String { localized("equalizerTitle", "Equalizer") }
    var equalizerCustom: String { localized("equalizerCustom", "Custom") }
    var equalizerReset: String { localized("equalizerReset", "Reset") }
    var equalizerPreamp: String { localized("equalizerPreamp", "Pre") }
    func equalizerCaption(maxGain: Int) -> String { translated("±\(maxGain) dB · applied to every speaker", "±\(maxGain) dB · 应用于所有扬声器") }
    var equalizerPreampAccessibility: String { localized("equalizerPreampAccessibility", "Preamp") }
    /// The label in front of the equalizer's picker of presets and saved curves.
    var equalizerCurve: String { localized("equalizerCurve", "Curve") }
    var equalizerSaveCurve: String { localized("equalizerSaveCurve", "Save Curve…") }
    func equalizerRenameCurve(_ name: String) -> String { translated("Rename “\(name)”…", "重命名“\(name)”…") }
    func equalizerDeleteCurve(_ name: String) -> String { translated("Delete “\(name)”", "删除“\(name)”") }
    var saveCurveTitle: String { localized("saveCurveTitle", "Save Curve") }
    var saveCurveMessage: String { localized("saveCurveMessage", "Saves the ten bands under this name and replaces a curve with the same name. The preamp isn't saved.") }
    var curveNameField: String { localized("curveNameField", "Curve name") }
    var save: String { localized("save", "Save") }
    var renameCurveTitle: String { localized("renameCurveTitle", "Rename Curve") }
    func numberedCurve(_ n: Int) -> String { translated("Curve \(n)", "曲线 \(n)") }
    func curvesFull(_ n: Int) -> String { translated("You can keep up to \(n) saved curves. Delete one, then save again.", "最多可保存 \(n) 条曲线。请删除一条后再保存。") }
    func curveNameTaken(_ name: String) -> String { translated("Another saved curve is already called “\(name)”.", "已有一条保存的曲线名为“\(name)”。") }
    /// The Equalizer card's VoiceOver value while the equalizer is on.
    func equalizerCardOn(_ curve: String) -> String { translated("On, \(curve)", "已开启，\(curve)") }

    /// The curve the picker shows: a preset's name, a saved curve's, or Custom.
    func equalizerCurveName(_ match: Equalizer.CurveMatch?, saved: [Equalizer.Curve]) -> String {
        switch match {
        case .preset(let id): return equalizerPreset(id)
        case .saved(let index) where saved.indices.contains(index): return saved[index].name
        default: return equalizerCustom
        }
    }

    func equalizerPreset(_ id: Equalizer.PresetID) -> String {
        switch id {
        case .flat: return translated("Flat", "平直")
        case .bassBoost: return translated("Bass Boost", "低音增强")
        case .bassCut: return translated("Bass Cut", "低音削减")
        case .trebleBoost: return translated("Treble Boost", "高音增强")
        case .vocal: return translated("Vocal", "人声")
        case .rock: return translated("Rock", "摇滚")
        case .pop: return translated("Pop", "流行")
        case .jazz: return translated("Jazz", "爵士")
        case .classical: return translated("Classical", "古典")
        case .electronic: return translated("Electronic", "电子")
        case .loudness: return translated("Loudness", "响度增强")
        case .smallSpeakers: return translated("Small Speakers", "小型扬声器")
        }
    }

    /// A band's short label under its slider: "32", "125", "1k", "16k".
    func equalizerBandShort(hz: Double) -> String {
        hz >= 1000 ? "\(Int(hz / 1000))k" : "\(Int(hz))"
    }

    /// A band's spoken name: "125 Hz", "1 kHz".
    func equalizerBandName(hz: Double) -> String {
        hz >= 1000 ? "\(Int(hz / 1000)) kHz" : "\(Int(hz)) Hz"
    }

    /// A gain shown above its slider: "+2.5", "+3", "0", "−1.5". One decimal
    /// only when the value isn't whole (the sliders move in 0.5 dB steps).
    func equalizerGain(_ db: Double) -> String {
        let tenths = (db * 10).rounded()
        if tenths == 0 { return "0" }
        let magnitude = abs(tenths) / 10
        let digits = magnitude == magnitude.rounded()
            ? String(Int(magnitude))
            : String(format: "%.1f", magnitude)
        return (tenths > 0 ? "+" : "−") + digits
    }

    /// A gain as VoiceOver reads it: "+2.5 dB".
    func equalizerGainValue(_ db: Double) -> String { "\(equalizerGain(db)) dB" }

    // MARK: Web remote

    var webRemoteMenu: String { localized("webRemoteMenu", "Web Remote…") }
    var webRemoteTitle: String { localized("webRemoteTitle", "Web Remote") }
    var webRemoteSummary: String { localized("webRemoteSummary", "Control your speakers from a phone on the same network as this Mac.") }
    var webRemoteAddressTitle: String { localized("webRemoteAddressTitle", "Address") }
    /// Above the first address, then above the IP address after the Bonjour one.
    var webRemoteAddressLabel: String { localized("webRemoteAddressLabel", "On the phone, open") }
    var webRemoteIPLabel: String { localized("webRemoteIPLabel", "If that doesn't open, use") }
    var webRemoteFirewall: String { localized("webRemoteFirewall", "Phone can't open it? Allow AudioSync in System Settings → Network → Firewall.") }
    var webRemoteSetupTitle: String { localized("webRemoteSetupTitle", "Set Up the Phone") }
    /// The accessibility name of the iPhone and Android choice above the steps.
    var webRemotePhonePicker: String { localized("webRemotePhonePicker", "Phone") }
    let webRemoteIPhone = "iPhone"
    let webRemoteAndroid = "Android"
    func webRemoteStepNumber(_ number: Int) -> String { "\(number)." }
    var webRemoteStepScan: String { localized("webRemoteStepScan", "Scan the QR code with your phone's camera.") }
    var webRemoteStepHomeIPhone: String { localized("webRemoteStepHomeIPhone", "In Safari, tap the options button, then Share, View More and Add to Home Screen.") }
    var webRemoteStepHomeAndroid: String { localized("webRemoteStepHomeAndroid", "Add the page to your Home screen: in Chrome's menu, tap Add to Home screen or Install app.") }
    var webRemoteStepOpen: String { localized("webRemoteStepOpen", "Open AudioSync from the new icon and enter the pairing code.") }
    var webRemoteOrderIPhone: String { localized("webRemoteOrderIPhone", "Do step 2 first: a pairing made in Safari doesn't carry over to the Home Screen app.") }
    var webRemoteOrderAndroid: String { localized("webRemoteOrderAndroid", "Do step 2 before you enter the code, so you pair in the app you'll use.") }
    func webRemoteQRLabel(_ address: String) -> String { translated("QR code for \(address)", "\(address) 的二维码") }
    var webRemoteNoAddress: String { localized("webRemoteNoAddress", "This Mac has no address on a home network right now. Connect it to your Wi-Fi or Ethernet network.") }
    var webRemoteCodeTitle: String { localized("webRemoteCodeTitle", "Pairing Code") }
    /// Spaced out so VoiceOver reads the digits one by one.
    func webRemoteCodeLabel(_ code: String) -> String {
        translated("Pairing code ", "配对码 ") + code.map(String.init).joined(separator: " ")
    }
    var webRemoteCodeNote: String { localized("webRemoteCodeNote", "Each code works once, for 10 minutes. New Code makes a fresh one.") }
    var webRemoteCodeExpired: String { localized("webRemoteCodeExpired", "This code has expired. Click New Code to pair another phone.") }
    var webRemoteLocked: String { localized("webRemoteLocked", "Pairing is locked after too many wrong codes. Click New Code to unlock it.") }
    var webRemoteNewCode: String { localized("webRemoteNewCode", "New Code") }
    var webRemoteDevicesTitle: String { localized("webRemoteDevicesTitle", "Paired Devices") }
    func webRemoteDevices(_ count: Int) -> String {
        switch count {
        case 0: return translated("No paired devices", "没有已配对的设备")
        case 1: return translated("1 paired device", "1 个已配对设备")
        default: return translated("\(count) paired devices", "\(count) 个已配对设备")
        }
    }
    var webRemoteForgetAll: String { localized("webRemoteForgetAll", "Forget All Remote Devices") }
    var webRemoteForgetFailed: String { localized("webRemoteForgetFailed", "AudioSync couldn't save the paired devices list, so they come back after a restart.\nClick Forget All Remote Devices again.") }
    var webRemotePort: String { localized("webRemotePort", "Port") }
    var webRemoteUsePort: String { localized("webRemoteUsePort", "Use Port") }
    var webRemotePortRange: String { localized("webRemotePortRange", "Enter a port from 1024 to 65535.") }
    func webRemotePortInUse(_ port: Int) -> String {
        translated("Another app uses port \(port), so the web remote can't start. Enter another port and click Use Port.", "其他应用占用了端口 \(port)，网页遥控无法启动。请输入其他端口并点击使用端口。")
    }
    func webRemoteListenFailed(_ port: Int) -> String {
        translated("AudioSync couldn't open port \(port) on this Mac, so the web remote can't start. ", "AudioSync 无法在此 Mac 上打开端口 \(port)，网页遥控无法启动。")
            + translated("Enter another port and click Use Port.", "请输入其他端口并点击使用端口。")
    }
    var webRemoteStartFailed: String { localized("webRemoteStartFailed", "The web remote couldn't start. Turn it off and on again.") }
    var webRemotePlainHTTP: String { localized("webRemotePlainHTTP", "The page uses plain HTTP, so use the web remote only on your home network.") }
    /// On the phone, under a speaker that asks for a code AudioSync doesn't keep.
    var remoteTurnOnInApp: String { localized("remoteTurnOnInApp", "Asks for a code: turn it on in AudioSync on the Mac") }
    /// A zone or preset turned on from the phone left out a speaker that asks
    /// for a code: its prompt would wait on the Mac with nobody there.
    func remotePairFirst(_ speaker: String) -> String { translated("\(speaker) stayed off. Pair it on this Mac first.", "\(speaker) 保持关闭。请先在此 Mac 上完成配对。") }

    // MARK: Guide

    var helpText: String {
        if isSimplifiedChinese { return helpTextChinese }
        return """
        AudioSync Guide
        By Yasser Sutojoyo Kusumo

        AudioSync plays your Mac's sound (the whole system, one app, or an input device)
        through HomePod/AirPlay and Google Cast speakers and local speakers connected to this Mac
        (jack, HDMI, USB-C, Bluetooth), then aligns them with a per-speaker delay
        relative to the Mac's built-in speakers.

        First Steps
        1. Open AudioSync. Its window holds every control. The AudioSync icon in
           the menu bar gives quick access to the Streaming switch, the source, the
           volume and the speakers. Closing the window keeps AudioSync running in
           the menu bar, and streaming continues.
        2. Pick a source under Audio Source: All System Audio, a specific app,
           Several Apps, or an input device. Several Apps opens a submenu where
           you check apps and choose \(sourceMixOnly) or
           \(sourceMixAllExcept). AudioSync keeps your last mix of
           apps, so you can switch back to it later.
           Keep the macOS sound output on a local device. Don't pick a HomePod in
           Control Center or in the player app: AudioSync streams to AirPlay itself.
        3. For AirPlay, check HomePod access in the Home app:
           Home Settings → Speakers & TV → Allow Speaker & TV Access →
           “Anyone on the Same Network”.
        4. Speakers are listed under This Mac (the Mac's own speakers and
           headphone jack), then your zones, then Connected Speakers: every
           AirPlay, Google Cast, Bluetooth, USB, HDMI or other output, by name, each with a
           small icon for its kind (in color while it plays).
        5. Click a speaker's round icon to start streaming to it. Click it again to turn
           it off. Turning streaming off keeps your speakers chosen: their icons
           turn outlined, and they play again when you turn streaming on or click
           any speaker.

        More Controls
        - Sync: the Mac's built-in speakers are the reference and have no delay.
          Every other local speaker has a delay relative to them, which always
          applies: click the time next to it to adjust it, or let a microphone
          measure it (see Calibration below). A positive value holds the
          speaker back; a negative one is for a speaker that sounds late, such
          as Bluetooth. While an AirPlay
          speaker is on, every local speaker also waits for it. AudioSync sets
          that wait on its own; the AirPlay Delay under Connected Speakers is
          only the extra delay you add on top.
        - Zones: turn on the speakers you want, then choose “New Zone from Active
          Speakers” in the gear menu, or press Command-N. A speaker is in one
          zone at a time. It shows under its zone and keeps a short row under
          This Mac or Connected Speakers: its round button there turns only that
          speaker on or off, and the button with its zone's name goes to the
          zone. Click the zone's round icon to switch its speakers at once; a
          click elsewhere on its header shows or hides them. Each zone has its
          own volume. To play one speaker of a zone alone, choose Only This
          Speaker from its ⋯ button under the zone; the others turn off and
          stay in the zone. For a mix of speakers you turn on again and again,
          save a preset instead. To move a speaker, right-click it or use its ⋯
          button and choose Move to Zone, or Remove from Zone to take it out. To
          rename a zone, double-click its name; to rename or delete it,
          right-click it or use its ⋯ button. Deleting a zone gives its speakers
          their full rows back.
        - Presets: turn on the speakers you want and set their volumes, the
          zone volumes, Master Volume and the equalizer curve, then click
          Presets in the window and choose Save as Preset… at the end of its
          list. Delays and the preamp aren't saved. To recall a preset, click
          it in that list or in the menu bar panel, or press Control-Command-1
          to 9 for the first nine (they're also in Window > Presets). The
          preset you chose last stays named under Presets until you choose
          another or delete it. Speakers you hid are never saved in a preset,
          and recalling one leaves them hidden. To rename, update or
          delete a preset, use its ⋯ button in the list.
        - Auto-connect: right-click a speaker, or use its ⋯ button, and turn on
          Auto-Connect When Available. AudioSync then turns it on whenever it
          appears. At launch, AudioSync starts streaming only when such a speaker
          is there.
        - Rename: double-click a speaker's name, or right-click it or use its ⋯
          button and choose Rename…; type a name and press Return. Leave it empty
          to go back to the device's own name; while a speaker is renamed, its
          tooltip also shows the device's own name.
        - Hide: to keep a speaker you never use out of the lists, right-click it
          or use its ⋯ button and choose “Hide Speaker”. A speaker that is on
          turns off first.
          Settings lists what you hid under Hidden Speakers; click Unhide to
          show one again, off, with its volume and delay as you left them.
        - Equalizer: click Equalizer in the window for 10 bands, a preamp,
          preset curves and curves you save yourself. It shapes the sound on
          every speaker at once. Option-Command-E opens it too.
        - Now Playing: while Spotify or Music is open with a track, the window
          shows it with Previous Track, Play or Pause and Next Track, plus
          Shuffle and Repeat when the app offers them, and AirPlay speakers
          with a screen, such as a TV, show its title and artwork.
          Other apps aren't shown: macOS doesn't let apps read the
          system-wide Now Playing info.
          macOS asks once for Automation access to Spotify or Music. With an
          input device as the source, the window shows no track.
        - Virtual devices (loopback drivers, meeting apps, aggregate devices) are
          hidden unless you use them; turn on Show Virtual Devices in Settings
          to list them all. To read the sources and outputs again, choose
          Refresh Devices in the gear menu or press Command-R.
        - Launch at Login: in Settings (AudioSync > Settings…, or Settings… in
          the gear menu). The window doesn't open at login; click the Dock icon
          to bring it back.
        - Appearance: in Settings. Match System follows macOS; Light or Dark
          keeps AudioSync's windows that way.\(guideUpdatesLine)
        - When the source app quits, AudioSync switches to All System Audio and
          keeps playing.

        Calibration
        A microphone can measure the delays for you. Put it where you listen
        and keep the room quiet. Each measurement compares a speaker with the
        Mac's built-in speakers, so streaming, the built-in speakers and the
        speaker you measure have to be on. macOS asks once whether AudioSync
        may use the microphone; if it may not, AudioSync says so, with a
        button that opens the Microphone settings.

        To measure one local speaker, click the time next to it, then
        '\(calibrateWithMicrophone)'. AudioSync fades the music out, plays a
        short, quiet sweep on the built-in speakers and then on this speaker,
        sets its delay from the difference and fades the music back in.
        Cancel stops it and leaves the delay as it was. Headphones and virtual
        outputs don't have that button; a line there says why.

        '\(calibrateAll)' in the left column measures every speaker that
        is on, AirPlay and Google Cast too. AudioSync fades the music out,
        plays a sweep on the built-in speakers and then on each other speaker,
        one at a time, twice each, and fades the music back in. A Google Cast
        speaker with no offset yet can take up to a minute. The results show
        each speaker's current delay and the new one with its margin, such as
        +50 ms ± 3 ms. The AirPlay speakers share one AirPlay delay, the middle
        of their values. Nothing changes until you click '\(calibrateAllApply)',
        which sets the delays of the speakers that were measured clearly.
        '\(calibrateAllUndo)' then puts the old delays back. Before you apply,
        '\(measureAgain)' repeats one speaker. If the speakers, the source or
        a delay change during a run, it stops and no delay changes.

        To calibrate one zone, right-click it or use its ⋯ button and choose
        '\(calibrateZoneItem)'. It measures the zone's speakers that are on,
        as '\(calibrateAll)' does; speakers outside the zone stay quiet during
        the run and keep their delays.

        Headphones, headsets, earbuds and virtual outputs are left out, since
        the microphone can't hear them: their rows say so, and their delay
        stays yours to set. If one of them does play through a speaker in
        the room, such as a speaker that reports itself as headphones or a
        virtual output that passes the sound on, click '\(includeAnyway)'
        next to it in the \(calibrateAll) window. That holds until you close
        the window. Bluetooth speakers take part; a Bluetooth device counts
        as headphones only when its name says headphones, earbuds or
        AirPods.
        While headphones are plugged into the Mac, its built-in speakers are
        silent, so calibration can't start until you unplug them.

        A row that wasn't measured clearly says why, and its delay stays. The
        microphone may have barely heard the speaker, been overloaded, or
        heard an echo almost as loud as the sweep, or the two sweeps differed
        too much. Turn the speaker up or down, move the microphone or quiet
        the room, then click '\(measureAgain)' on that row. One speaker's
        calibration says the same under its button and leaves the delay as it
        was; click '\(calibrateWithMicrophone)' again to retry.

        Speaker Notes
        \(guideCodeNote)

        AirPlay
        AudioSync sends to AirPlay speakers itself. If its AirPlay sender stops
        after an internal error, Connected Speakers says so, with a Retry button.
        \(guideAirPlay2Note)

        Google Cast
        Local and AirPlay speakers play in step: once their delays are set,
        AudioSync keeps them together. It can't sync Google Cast speakers
        automatically, so each one has an offset you set by ear: click the time
        next to it. If the Cast speaker sounds late, raise it, and the other
        speakers wait longer; if it sounds early, lower it. AudioSync keeps the
        offset for that speaker. One Google Cast speaker plays at a time. A
        speaker group made in the Google Home app plays as one speaker, with
        one volume and one offset, and its note names the speakers in it once
        the group reports them. Those speakers keep their own rows. While a
        Cast speaker or group plays,
        Resync under its volume restarts the stream, with a short gap, so it
        lines up at its offset again. If a Cast speaker doesn't show up, click
        \(castAddByAddress) under the speaker list and enter its IP address or
        host name.

        Notices
        When something needs your attention, such as a speaker that was switched
        off or a source that quit, a notice appears at the top of the window and
        of the menu bar panel, and a dot appears next to the menu bar icon.
        Several can wait at once. Click × to dismiss one, or Dismiss All
        when there is more than one. Many notices also clear themselves once the
        cause is gone.

        Web Remote
        Choose Web Remote… in the gear menu or the Window menu and turn it
        on to control AudioSync from a phone on the same network: each
        speaker's switch, volume and delay, Master Volume, the source or a mix
        of several apps, each zone's switch and volume, and the presets. The
        page also shows what's playing.
        On the phone, open the address it shows or scan its QR code, add the
        page to the Home Screen before you enter the code, then open
        AudioSync from the new icon and pair there: on iPhone, a pairing made
        in Safari doesn't carry over to the Home Screen app. The window shows
        these steps for iPhone and Android. Each code works once and for
        10 minutes; the window shows the next one, and New Code makes a
        fresh one. The page uses plain HTTP, so use the web remote only on
        your home network. Forget All Remote Devices unpairs every phone,
        also while the remote is off. If another app already uses the port,
        the window says so and lets you pick another one.

        Tips
        - Tune with just two speakers at first: one AirPlay and one local.
        - Pick a track with sharp sounds, like drums, claps or speech, so any
          offset is easy to hear.
        - Line the built-in speakers up with the HomePod first: if the Mac plays
          first and the HomePod echoes behind it, raise the AirPlay delay; if the
          HomePod plays first, lower it.
        - Then add the other local speakers one by one and tune each against
          the built-in speakers.
        - Bluetooth speakers and headphones add a lag of their own, so they
          often need a delay below 0.
        - A Bluetooth headset's hands-free microphone carries call audio, so it
          isn't offered as a source.

        Volume
        Local speakers' sliders follow how loudness is heard: halfway is about −18 dB.
        AirPlay speakers use the AirPlay volume scale.
        A Google Cast speaker's slider sets the speaker's own volume, and Master
        Volume scales it like every other speaker. Mute under it mutes the
        speaker itself.
        When a local speaker that is on is turned down low or muted in macOS,
        a line under its slider says so, with a button that fixes it. AudioSync
        changes the macOS volume only when you click that button, the same one
        in the \(calibrateAll) window, or move the System slider on the
        built-in speakers' row, and a local output you switch on gets the
        macOS volume it last played at, which goes back to what it was when
        the output stops.
        On the built-in speakers' row, the System value (System 60%, for
        example) opens a slider for their macOS volume.

        Notes
        - AirPlay speakers are kept in step with each other by AudioSync's AirPlay
          sender, so they need no delay.
        - AirPlay adds at most 0.4 s on top of what the speaker needs. The first
          0.1 s is there from the start, and the rest comes only when packets are
          lost. Once it comes, it stays for that speaker, and the speaker starts
          there again when it rejoins, until AudioSync quits.
        - AudioSync saves the source, each speaker's switch, delay, volume and
          name, the speakers you hid, your zones and the equalizer, and restores
          them the next time it starts.
        """
    }

    private var helpTextChinese: String {
        """
        AudioSync 使用指南
        作者：Yasser Sutojoyo Kusumo

        AudioSync 将 Mac 的声音（整个系统、单个应用或输入设备）播放到 HomePod/AirPlay、Google Cast 以及连接到此 Mac 的本地扬声器（耳机接口、HDMI、USB-C、蓝牙），并以 Mac 内置扬声器为参考，通过逐个设置延迟使它们同步。

        快速入门
        1. 打开 AudioSync。主窗口包含全部控制项，菜单栏图标可快速控制串流、音频来源、音量和扬声器。关闭窗口后，AudioSync 仍在菜单栏运行，串流继续。
        2. 在音频来源中选择全部系统音频、单个应用、多个应用或输入设备。选择多个应用后，可在子菜单勾选应用并选择“\(sourceMixOnly)”或“\(sourceMixAllExcept)”。AudioSync 会记住上次的应用组合。请保持 macOS 的音频输出为本地设备，不要在控制中心或播放器中选择 HomePod；AudioSync 会自行串流至 AirPlay。
        3. 使用 AirPlay 时，在家庭 App 中检查 HomePod 的访问权限：家庭设置 → 扬声器与电视 → 允许扬声器与电视访问 → 同一网络中的任何人。
        4. 扬声器按此 Mac（内置扬声器及耳机接口）、分区、已连接的扬声器排列。AirPlay、Google Cast、蓝牙、USB、HDMI 等输出均按名称显示，图标表示设备类型，播放时图标着色。
        5. 点击扬声器圆形图标开始串流，再次点击关闭。关闭总串流开关会保留所选扬声器，图标显示轮廓；重新开启串流或点击任一扬声器即可继续播放。

        更多控制
        - 同步：Mac 内置扬声器为零延迟参考。每个其他本地扬声器的延迟均相对于它设置，始终生效。点击延迟数值可调整，也可使用麦克风测量。正值使扬声器稍后播放；负值用于已经滞后的设备（如蓝牙）。开启 AirPlay 扬声器时，本地扬声器也会自动等待它。已连接的扬声器下的 AirPlay 延迟仅为额外增加的延迟。
        - 分区：开启需要的扬声器后，在齿轮菜单中选择从已开启的扬声器新建分区，或按 Command-N。每个扬声器只能属于一个分区。它会显示在分区内，并在此 Mac 或已连接的扬声器中保留简略行。简略行的圆形按钮单独控制该扬声器，分区名称按钮可前往分区。点击分区图标可同时开关其扬声器，点击标题其他区域可展开或折叠。每个分区有独立音量。在分区中选择仅此扬声器，其他扬声器将关闭但仍保留在分区内。经常使用的组合可另存为预设。通过右键菜单或 ⋯ 按钮移动扬声器到分区或将其移除。双击分区名称可重命名，也可通过菜单重命名或删除；删除分区会恢复各扬声器的完整行。
        - 预设：开启所需扬声器并设置各自音量、分区音量、主音量和均衡器曲线，再展开预设并选择另存为预设。延迟和前置增益不会保存。点击主窗口或菜单栏中的预设即可恢复，也可以按 Control-Command-1 至 9（窗口菜单中也可选择）。最后选择的预设名称会保留至选择另一个或删除。已隐藏扬声器不会保存在预设中，恢复预设也不会取消隐藏。通过 ⋯ 按钮重命名、更新或删除。
        - 自动连接：右键点击扬声器或使用 ⋯ 按钮，开启可用时自动连接。设备出现时 AudioSync 会开启它；启动时仅在存在这类扬声器时开始串流。
        - 重命名：双击名称或通过右键菜单、⋯ 按钮选择重命名，输入名称并按回车键。留空恢复设备原名。重命名后，提示信息仍显示原设备名称。
        - 隐藏：通过右键菜单或 ⋯ 按钮隐藏不使用的扬声器，正在播放的扬声器会先关闭。在设置的已隐藏扬声器列表中可取消隐藏，恢复之前的音量和延迟，但保持关闭。
        - 均衡器：点击主窗口的均衡器，可使用 10 段均衡器、前置增益、内置曲线及自定义保存曲线。它同时影响所有扬声器，也可按 Option-Command-E 打开。
        - 正在播放：Spotify 或音乐 App 打开且有曲目时，主窗口显示曲目信息、上一首、播放/暂停、下一首，以及应用支持的随机和循环控制。带屏幕的 AirPlay 设备也显示曲名及封面。其他应用的系统级正在播放信息受 macOS 限制。macOS 会分别请求 Spotify 和音乐的自动化权限。使用输入设备为来源时不会显示曲目。
        - 虚拟设备：回环驱动、会议应用和聚合设备通常隐藏，除非已使用。在设置中开启显示虚拟设备可查看全部。通过齿轮菜单刷新设备或按 Command-R，可重新读取输入和输出。
        - 登录时启动：在设置中启用（AudioSync 菜单或齿轮菜单均可打开设置）。登录时窗口不会打开，点击程序坞图标可恢复窗口。
        - 外观：在设置中选择跟随系统、浅色或深色。\(guideUpdatesLine)
        - 当音频来源应用退出时，AudioSync 将切换为全部系统音频并继续播放。

        校准
        麦克风可测量延迟。请将麦克风放在聆听位置并保持房间安静。每次测量以内置扬声器为参考，因此串流、内置扬声器和待测扬声器必须开启。macOS 会请求麦克风权限；若未授权，AudioSync 会提示并提供打开麦克风设置的按钮。

        测量单个本地扬声器时，点击其延迟数值，再选择“\(calibrateWithMicrophone)”。AudioSync 淡出音乐，在内置扬声器及目标扬声器上依次播放短而轻的扫频音，按差值设置延迟后淡入音乐。取消会停止并保留原延迟。耳机和虚拟输出不提供此按钮，界面会说明原因。

        左栏的“\(calibrateAll)”测量所有已开启的扬声器，包括 AirPlay 和 Google Cast。AudioSync 淡出音乐，在内置扬声器及其他扬声器上依次播放扫频音，每个测量两次后恢复音乐。尚未设置偏移的 Google Cast 扬声器可能需要一分钟。结果显示当前延迟、新延迟和误差范围（例如 +50 ms ± 3 ms）。AirPlay 扬声器共用一个延迟，取各值的中间值。点击“\(calibrateAllApply)”前不会改变延迟，应用后可用“\(calibrateAllUndo)”恢复。应用前可选择“\(measureAgain)”重新测量单个扬声器。如果测量期间扬声器、来源或延迟改变，校准会停止且不更改延迟。

        校准一个分区时，右键点击分区或使用 ⋯ 按钮，选择“\(calibrateZoneItem)”。仅测量该分区已开启的扬声器，其他分区在测量期间保持安静且保留原延迟。

        耳机、头戴式耳机、入耳式耳机及虚拟输出默认排除，因为麦克风无法听到它们，延迟需手动设置。若此类设备实际通过房间里的扬声器播放（如误报为耳机的扬声器或连接实体扬声器的虚拟输出），可在校准窗口点击“\(includeAnyway)”，设置仅在窗口关闭前有效。蓝牙扬声器可参加；仅名称表示耳机、入耳式耳机或 AirPods 的蓝牙设备被视为耳机。Mac 接入耳机时内置扬声器无声，请拔下耳机后再校准。

        未清晰测量的行会显示原因并保留原延迟：麦克风可能几乎听不到扬声器、过载、听到与扫频音一样响的回声，或两次测量差异过大。请调整扬声器音量、移动麦克风或降低环境噪声，再点击“\(measureAgain)”。单个扬声器的校准也会显示原因并保留原延迟，可再次选择“\(calibrateWithMicrophone)”重试。

        扬声器说明
        - 需要配对码：扬声器需要配对码或密码。只有手动开启扬声器时才会请求输入；自动连接或启动时会保持关闭并显示通知。
        - Apple TV 或通过 AirPlay 2 连接的扬声器通常只需输入一次屏幕上的配对码；在扬声器菜单中忘记配对可删除记录。每次启动 AudioSync 时，密码只询问一次。配对码无效时会再次询问，取消则关闭扬声器，重新开启即可重试。播放开始后若密码被拒绝，扬声器会关闭并显示通知。
        - 每次连接都需要配对码：自动连接及启动时保持关闭，每次手动开启时均提示输入配对码。

        AirPlay
        AudioSync 自行向 AirPlay 扬声器发送音频。如果发送器因内部错误停止，已连接的扬声器区域会显示提示及重试按钮。
        AudioSync 支持 AirPlay 2 扬声器、立体声组合及家庭影院组。同时支持 AirPlay 1 和 2 的设备优先使用 AirPlay 2；如果之前使用 AirPlay 1 配对或 AirPlay 2 无法连接，则使用 AirPlay 1，行中显示 AirPlay。立体声组合或家庭影院组显示为单行，说明中列出成员。

        Google Cast
        本地与 AirPlay 扬声器在设置延迟后保持同步。Google Cast 无法自动同步，每个设备的偏移需要听感调整：点击延迟数值，若 Cast 扬声器滞后则提高偏移使其他扬声器等待更久，若提前则降低。AudioSync 会记住设备的偏移。一次只播放一个 Google Cast 扬声器；Google Home 中建立的群组视为一个扬声器，共用音量及偏移，报告成员后在说明中显示各扬声器，成员仍有各自的行。播放时，音量下的重新同步会短暂中断并重启串流以恢复偏移。若设备未出现，点击列表下的“\(castAddByAddress)”并输入 IP 地址或主机名。

        通知
        扬声器被关闭或音频来源退出等情况需要关注时，通知会显示在窗口和菜单栏面板顶部，菜单栏图标旁显示圆点。可同时保留多条通知，点击 × 关闭单条或选择全部关闭；许多通知在原因消失后自动清除。

        网页遥控
        在齿轮或窗口菜单中选择网页遥控并开启。使用同一网络中的手机控制每个扬声器的开关、音量和延迟、主音量、音频来源或应用组合、分区的开关和音量及预设；网页也显示正在播放的信息。
        手机打开显示的地址或扫描二维码，在输入配对码前先将网页添加至主屏幕，再通过新图标打开并配对：iPhone 在 Safari 中完成的配对不会转移至主屏幕应用。窗口提供 iPhone 和 Android 的操作步骤。每个配对码仅能使用一次，有效期 10 分钟，可生成新配对码。网页使用明文 HTTP，仅建议在家庭网络使用。忘记所有遥控设备会解除所有手机配对，即使遥控关闭也可执行。若其他应用已占用端口，窗口会提示并允许更换端口。

        使用技巧
        - 先用一个 AirPlay 和一个本地扬声器调试。
        - 选用鼓声、拍手或人声等起音明显的曲目，便于听出偏移。
        - 先对齐内置扬声器与 HomePod：Mac 先响、HomePod 后响时提高 AirPlay 延迟；HomePod 先响时降低延迟。
        - 再逐个添加其他本地扬声器，以内置扬声器为参考进行调整。
        - 蓝牙扬声器及耳机自带延迟，通常需要小于 0 的延迟。
        - 蓝牙耳机的通话麦克风传输通话音频，因此不会作为来源提供。

        音量
        本地扬声器的滑块遵循人耳响度曲线，半程约为 −18 dB。AirPlay 使用其自身音量标度。Google Cast 滑块设置设备自身音量，主音量像其他扬声器一样对它进行缩放。静音按钮直接静音设备。
        若开启的本地扬声器在 macOS 中音量过低或静音，滑块下会显示提示及修复按钮。AudioSync 仅在点击该按钮（校准窗口也提供）或拖动内置扬声器的系统音量滑块时修改 macOS 音量。开启本地输出时恢复其上次播放的 macOS 音量，停止输出后恢复原音量。内置扬声器行的系统数值（如系统 60%）可打开 macOS 音量滑块。

        注意事项
        - AudioSync 的 AirPlay 发送器保持各 AirPlay 扬声器同步，因此无需单独设置延迟。
        - AirPlay 在设备所需延迟之外最多增加 0.4 秒：开始时有 0.1 秒，其余仅在丢包时增加。增加后会为该扬声器保留，重新连接时从该值开始，直到 AudioSync 退出。
        - AudioSync 会保存音频来源、每个扬声器的开关、延迟、音量和名称、隐藏设备、分区和均衡器，并在下次启动时恢复。
        """
    }

    /// Each Guide illustration goes just before the line that starts with this text.
    func guideArtAnchor(_ art: GuideArt) -> String {
        switch art {
        case .source: return translated("First Steps", "快速入门")
        case .delay: return translated("- Zones:", "- 分区：")
        case .classes: return translated("Notices", "通知")
        }
    }

    /// What each Guide illustration shows, read by VoiceOver.
    func guideArtDescription(_ art: GuideArt) -> String {
        switch art {
        case .source:
            return translated("The sound of the whole system or one app going into AudioSync, which plays it on several speakers and headphones at once.", "整个系统或单个应用的声音进入 AudioSync，再同时播放到多个扬声器和耳机。")
        case .delay:
            return translated("Two speakers playing the same sound toward a listener. The second starts later, held back by its delay, so their waves line up.", "两个扬声器向听者播放相同声音。第二个通过延迟稍后开始，使声波对齐。")
        case .classes:
            return translated("Left: local and AirPlay speakers playing in step. Right: a Google Cast speaker starting after an offset you set by ear.", "左：本地和 AirPlay 扬声器同步播放。右：Google Cast 扬声器按手动设定的偏移开始播放。")
        }
    }

    private var guideUpdatesLine: String {
        guard updatesOn else { return "" }
        if isSimplifiedChinese { return "\n- 更新：在 AudioSync 菜单中选择 \(menuCheckForUpdates) 查找新版本。AudioSync 会询问是否允许每日自动检查，设置中的 \(menuCheckUpdatesAutomatically) 可控制此功能。发现新版时会显示安装更新、稍后提醒和跳过此版本选项，点击安装更新前不会下载。" }
        return "\n- Updates: choose \(menuCheckForUpdates) in the AudioSync menu to\n  look for a newer version."
            + " AudioSync asks once whether it may also look\n  by itself, about once a day;"
            + " \(menuCheckUpdatesAutomatically) in\n  Settings turns that on or off."
            + " A newer version opens a window with\n  Install Update, Remind Me Later and Skip This Version,"
            + " and nothing\n  downloads until you click Install Update."
    }

    /// The Guide's lines on which AirPlay a speaker plays over (S312).
    private var guideAirPlay2Note: String {
        """
            AudioSync plays to AirPlay 2 speakers, stereo pairs and home theater
            groups. A speaker that plays both AirPlay 1 and AirPlay 2 uses AirPlay 2,
            or AirPlay 1 when it was paired over AirPlay 1 or AirPlay 2 can't take
            it; then its row says AirPlay. A stereo pair or home theater group shows
            as one row, and its note names the speakers in it.
            """
    }

    /// The Guide's note on “Asks for a code”.
    private var guideCodeNote: String {
        let asks = """
            - “Asks for a code”: the speaker wants a code or password. AudioSync asks
              for it only when you turn the speaker on yourself. If it was turned on
              automatically (auto-connect, or at launch), it is switched off with a
              notice instead.
            """
        return asks + """
             An Apple TV, or a speaker reached over AirPlay 2,
              pairs once, with the code it shows; Forget Pairing in the speaker's
              menu removes that pairing. A password is asked for once each time
              AudioSync starts. If a
              code doesn't work, AudioSync asks again; if you cancel, the speaker
              turns off. Turn it on again to retry. If a speaker turns the password
              down after it has started playing, it is switched off with a notice.
            - “Asks for a code every time”: the speaker is set to ask for a code
              every time. Auto-connect leaves it off, also at launch; AudioSync
              asks for the code each time you turn it on.
            """
    }
}
