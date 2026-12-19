import ALPRSDK
import Foundation

/// Turns the SDK's values into the text the demo shows (the same wording as the Android demo).
enum Details {
    static func pct(_ score: Float) -> String { String(format: "%.0f%%", score * 100) }

    /// The attributes that were read (make/model · color · body style), or "Vehicle" when none was requested.
    static func vehicleTitle(_ v: Vehicle) -> String {
        let parts = [v.makeModel?.label, v.color?.label, v.bodyStyle?.label].compactMap { $0 }
        return parts.isEmpty ? "Vehicle" : parts.joined(separator: " · ")
    }

    /// Full detail for one vehicle: detection and each analysis that was run, with its score.
    static func vehicle(_ v: Vehicle) -> String {
        var lines = ["Vehicle · detection \(pct(v.score))"]
        if let m = v.makeModel { lines.append("  Make / model: \(m.label) (\(pct(m.score)))") }
        if let c = v.color { lines.append("  Color: \(c.label) (\(pct(c.score)))") }
        if let b = v.bodyStyle { lines.append("  Body style: \(b.label) (\(pct(b.score)))") }
        return lines.joined(separator: "\n")
    }

    /// Full detail for one plate: detection, country and region, and the reading confidence.
    static func plate(_ p: Plate) -> String {
        var lines = ["Plate \(p.text.isEmpty ? "unknown" : p.text)",
                     "  Detection: \(pct(p.score))"]
        if let country = p.country {
            lines.append("  Country: \(country) (\(p.origin.map { pct($0.score) } ?? "-"))")
        }
        if let region = p.region { lines.append("  Region: \(region)") }
        let mean = p.meanCharScore.map(pct) ?? "-"
        let lowest = p.minCharScore.map(pct) ?? "-"
        lines.append("  Reading: overall \(pct(Float(p.recognitionScore))) · mean character \(mean) · lowest \(lowest)")
        if p.needsReview { lines.append("  Needs review") }
        return lines.joined(separator: "\n")
    }

    /// One-line plate summary for the live status: text · country (when known) · reading.
    static func plateLine(_ p: Plate) -> String {
        let country = p.country.map { " · \($0)" } ?? ""
        return "\(p.text)\(country) · reading \(pct(Float(p.recognitionScore)))"
    }

    /// The full result, as the Gallery screen lists it.
    static func summary(_ r: AlprResult) -> String {
        var parts = ["\(r.width)x\(r.height), \(r.processingMs) ms",
                     "Vehicles: \(r.vehicles.count)   Plates: \(r.plates.count)"]
        for v in r.vehicles { parts.append(vehicle(v)) }
        for p in r.plates { parts.append(plate(p)) }
        return parts.joined(separator: "\n\n")
    }
}
