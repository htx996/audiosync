// Regression coverage for the fork's app-language selection and dynamic UI copy.
import Foundation

var failures = 0
func expect(_ condition: Bool, _ description: String) {
    if !condition { failures += 1; print("FAIL: \(description)") }
    else { print("PASS: \(description)") }
}

let bundlePath = "Localizations/zh-Hans.lproj"
guard let bundle = Bundle(path: bundlePath) else {
    fatalError("Missing Chinese resources at \(bundlePath)")
}
var zh = UIStrings(locale: Locale(identifier: "en_US"))
zh.languageOverride = "zh-Hans"
zh.localizationBundleOverride = bundle
var en = UIStrings(locale: Locale(identifier: "en_US"))
en.languageOverride = "en"
en.localizationBundleOverride = bundle

expect(UIStrings.resolvedLanguage(selection: "zh-Hans", preferred: ["en-US"]) == "zh-Hans", "explicit Chinese")
expect(UIStrings.resolvedLanguage(selection: "en", preferred: ["zh-Hans-CN"]) == "en", "explicit English")
expect(UIStrings.resolvedLanguage(selection: "system", preferred: ["zh_CN"]) == "zh-Hans", "system Chinese region")
expect(UIStrings.resolvedLanguage(selection: "system", preferred: ["ja-JP", "zh-Hans-SG", "en-US"]) == "zh-Hans", "first supported preferred language")
expect(UIStrings.resolvedLanguage(selection: "system", preferred: ["en-US", "zh-Hans"]) == "en", "system English takes priority")
expect(UIStrings.resolvedLanguage(selection: "system", preferred: ["zh-Hant-TW", "en-US"]) == "en", "traditional Chinese is not mistaken for simplified")
expect(zh.languageTitle == "语言" && en.languageTitle == "Language", "static resource and explicit English fallback")
expect(zh.systemVolumeValue(29).contains("系统") && !zh.systemVolumeValue(29).contains("System"), "dynamic system volume")
expect(en.systemVolumeValue(29).contains("System"), "English system volume unchanged")
expect(zh.calibrationTurnOn(.reference).contains("内置扬声器"), "calibration prerequisite")
expect(en.calibrationTurnOn(.reference) == "Turn on the built-in speakers to calibrate.", "English calibration unchanged")
expect(zh.castList(.noneFound)?.contains("尚未发现 Google Cast 扬声器") == true, "Cast discovery")
expect(zh.castList(.noneFound)?.contains("同一网络") == true, "network advice")
expect(en.castList(.noneFound)?.contains("No Google Cast speakers found yet.") == true, "English discovery unchanged")
expect(zh.speakerOptions(name: "Kitchen").contains("Kitchen"), "external speaker names stay unchanged")
expect(zh.equalizerCaption(maxGain: 12).contains("应用于所有扬声器"), "equalizer caption")
expect(zh.webRemoteDevices(2) == "2 个已配对设备", "remote paired count")
expect(zh.helpText.hasPrefix("AudioSync 使用指南"), "Chinese guide")
expect(en.helpText.hasPrefix("AudioSync Guide"), "English guide")
let pieces = GuideLayout.pieces(of: zh.helpText, anchor: zh.guideArtAnchor)
expect(pieces.compactMap(\.art).count == 3, "Chinese guide preserves all illustrations")
expect(GuideLayout.roles(of: GuideLayout.paragraphs(of: zh.helpText)).first == .title, "Chinese guide title role")
expect(GuideLayout.roles(of: GuideLayout.paragraphs(of: zh.helpText)).contains(.heading), "Chinese guide heading roles")
exit(failures == 0 ? 0 : 1)
