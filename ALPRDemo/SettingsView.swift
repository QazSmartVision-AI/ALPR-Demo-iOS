import SwiftUI

/// Settings sheet: which vehicle and plate details to read, and the recognition thresholds.
struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss

    @AppStorage(AppSettings.Key.color) private var color = AppSettings.defaultColor
    @AppStorage(AppSettings.Key.makeModel) private var makeModel = AppSettings.defaultMakeModel
    @AppStorage(AppSettings.Key.bodyStyle) private var bodyStyle = AppSettings.defaultBodyStyle
    @AppStorage(AppSettings.Key.country) private var country = AppSettings.defaultCountry
    @AppStorage(AppSettings.Key.plateScope) private var plateScope = AppSettings.defaultScope
    @AppStorage(AppSettings.Key.score) private var score = AppSettings.defaultScore
    @AppStorage(AppSettings.Key.minRecognitionScore) private var minRecognitionScore = AppSettings.defaultMinRecognitionScore

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Toggle("Colour", isOn: $color)
                    Toggle("Make and model", isOn: $makeModel)
                    Toggle("Body style", isOn: $bodyStyle)
                } header: {
                    Text("Vehicle")
                } footer: {
                    Text("Details read for each vehicle. Detection of vehicles and plates always runs.")
                }

                Section {
                    Toggle("Country", isOn: $country)
                    Picker("Plates", selection: $plateScope) {
                        Text("All plates").tag("any")
                        Text("Only plates on a vehicle").tag("inVehicle")
                    }
                } header: {
                    Text("Plate")
                } footer: {
                    Text("“Only plates on a vehicle” drops plates that are not inside a detected vehicle.")
                }

                Section {
                    VStack(alignment: .leading) {
                        Text("Vehicle and plate detection: \(score, specifier: "%.2f")")
                        Slider(value: $score, in: 0.1...0.9, step: 0.05)
                    }
                    VStack(alignment: .leading) {
                        Text("Minimum reading confidence: \(minRecognitionScore, specifier: "%.2f")")
                        Slider(value: $minRecognitionScore, in: 0...0.5, step: 0.05)
                    }
                } header: {
                    Text("Thresholds")
                } footer: {
                    Text("Higher detection values find fewer objects. Higher reading values hide uncertain plate text.")
                }

                Section {
                    Button("Reset to defaults", role: .destructive) {
                        AppSettings.resetToDefaults()
                        color = AppSettings.defaultColor
                        makeModel = AppSettings.defaultMakeModel
                        bodyStyle = AppSettings.defaultBodyStyle
                        country = AppSettings.defaultCountry
                        plateScope = AppSettings.defaultScope
                        score = AppSettings.defaultScore
                        minRecognitionScore = AppSettings.defaultMinRecognitionScore
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
