import ALPRSDK
import Foundation

/// The demo's settings, kept in UserDefaults so every screen (and the camera thread) reads the same values.
enum AppSettings {
    enum Key {
        static let color = "alpr.color"
        static let makeModel = "alpr.makeModel"
        static let bodyStyle = "alpr.bodyStyle"
        static let country = "alpr.country"
        static let plateScope = "alpr.plateScope"
        static let score = "alpr.score"
        static let minRecognitionScore = "alpr.minRecognitionScore"
    }

    /// Defaults: detection and plate reading only. Colour, make/model, body style and country are off.
    static let defaultColor = false
    static let defaultMakeModel = false
    static let defaultBodyStyle = false
    static let defaultCountry = false
    static let defaultScope = "any"
    static let defaultScore = 0.5
    static let defaultMinRecognitionScore = 0.1

    static var options: AlprOptions {
        let d = UserDefaults.standard
        return AlprOptions(color: flag(Key.color, default: defaultColor),
                           makeModel: flag(Key.makeModel, default: defaultMakeModel),
                           bodyStyle: flag(Key.bodyStyle, default: defaultBodyStyle),
                           country: flag(Key.country, default: defaultCountry),
                           plateScope: d.string(forKey: Key.plateScope) == "inVehicle" ? .inVehicle : .any)
    }

    /// Detection threshold passed to the SDK.
    static var score: Float {
        Float(UserDefaults.standard.object(forKey: Key.score) as? Double ?? defaultScore)
    }

    /// Minimum OCR confidence for a plate to be reported.
    /// The thresholds the user set on the settings screen.
    static var thresholds: AlprThresholds {
        AlprThresholds(score: score, iou: AlprThresholds.default.iou, minRecognitionScore: minRecognitionScore)
    }

    static var minRecognitionScore: Double {
        UserDefaults.standard.object(forKey: Key.minRecognitionScore) as? Double ?? defaultMinRecognitionScore
    }

    /// Removes every setting, so the defaults apply again.
    static func resetToDefaults() {
        let d = UserDefaults.standard
        for key in [Key.color, Key.makeModel, Key.bodyStyle, Key.country,
                    Key.plateScope, Key.score, Key.minRecognitionScore] {
            d.removeObject(forKey: key)
        }
    }

    private static func flag(_ key: String, default fallback: Bool) -> Bool {
        let d = UserDefaults.standard
        return d.object(forKey: key) == nil ? fallback : d.bool(forKey: key)
    }
}
