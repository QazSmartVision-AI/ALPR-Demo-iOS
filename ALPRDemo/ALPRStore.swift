import ALPRSDK
import Foundation

/// One shared engine for the demo: loading the models takes a moment, so both screens reuse it.
/// The engine is created with the license from Licenses.plist; the SDK checks it when it is created.
enum ALPRStore {
    /// What the home screen's License card shows.
    enum LicenseState: Equatable {
        case checking
        case active
        case missing
        case failed(String)
    }

    private static let lock = NSLock()
    private static var engine: ALPR?

    static func shared() throws -> ALPR {
        lock.lock()
        defer { lock.unlock() }
        if let engine { return engine }
        guard let license = license else {
            throw ALPRError.license("No license for \(Bundle.main.bundleIdentifier ?? "this app"). Add one to Licenses.plist.")
        }
        let created = try ALPR(license: license)
        engine = created
        return created
    }

    /// Creates the engine (which checks the license) and reports the result.
    static func checkLicense() async -> LicenseState {
        guard license != nil else { return .missing }
        do {
            _ = try await Task.detached(priority: .userInitiated) { try shared() }.value
            return .active
        } catch ALPRError.license(let message) {
            return .failed(message)
        } catch {
            return .failed(error.localizedDescription)
        }
    }

    /// The license for this app in Licenses.plist, or nil when none is set. An entry for the exact bundle
    /// identifier is used first, otherwise the longest entry that this identifier extends.
    static var license: String? {
        guard let id = Bundle.main.bundleIdentifier,
              let url = Bundle.main.url(forResource: "Licenses", withExtension: "plist"),
              let licenses = NSDictionary(contentsOf: url) as? [String: String] else { return nil }
        let key = licenses[id] != nil ? id
            : licenses.keys.filter { id.hasPrefix($0 + ".") }.max { $0.count < $1.count }
        guard let key, let text = licenses[key]?.trimmingCharacters(in: .whitespacesAndNewlines),
              !text.isEmpty else { return nil }
        return text
    }
}
