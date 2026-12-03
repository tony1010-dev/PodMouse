import Foundation

/// 지금 언어에 맞는 문자열 (설정 → 앱 언어: 시스템 따르기 / 한국어 / English / 简体中文)
func L(_ ko: String, _ en: String, _ zh: String) -> String {
    switch Settings.shared.uiLang {
    case "ko": return ko
    case "zh": return zh
    default: return en
    }
}
