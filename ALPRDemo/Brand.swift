import SwiftUI

/// The QazSmartVision.AI brand colors, as in the Android Face Demo and ALPR Demo.
enum Brand {
    static let primary = Color(red: 0x0A / 255, green: 0x2A / 255, blue: 0x5C / 255)   // #0A2A5C
    static let bright = Color(red: 0x2F / 255, green: 0x74 / 255, blue: 0xE0 / 255)    // #2F74E0
    static let accent = Color(red: 0xA9 / 255, green: 0xD0 / 255, blue: 0xF5 / 255)    // #A9D0F5
    static let blue = Color(red: 0x1F / 255, green: 0x5F / 255, blue: 0xC9 / 255)      // #1F5FC9
    static let primaryContainer = Color(red: 0xD8 / 255, green: 0xE2 / 255, blue: 0xFF / 255)
    static let surfaceVariant = Color(red: 0xE0 / 255, green: 0xE2 / 255, blue: 0xEC / 255)
    static let background = Color(red: 0xF8 / 255, green: 0xF9 / 255, blue: 0xFF / 255)
    static let vehicleBox = Color(red: 47 / 255, green: 116 / 255, blue: 224 / 255)
    static let plateBox = Color(red: 255 / 255, green: 170 / 255, blue: 0)
}

/// The brand line and logo: logo, then QazSmartVision.AI.
struct BrandLine: View {
    var body: some View {
        HStack(spacing: 10) {
            Image("Logo")
                .resizable()
                .frame(width: 40, height: 40)
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .accessibilityHidden(true)
            Text("QazSmartVision.AI")
                .font(.headline.bold())
                .foregroundStyle(.white)
        }
    }
}

/// The title bar of the result and live screens: back button, logo, screen title and an optional settings button.
struct TitleBar: View {
    let title: String
    var onSettings: (() -> Void)?

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        HStack(spacing: 12) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.backward")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(.white)
                    .frame(width: 36, height: 36)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel("Back")
            Image("Logo")
                .resizable()
                .frame(width: 32, height: 32)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .accessibilityHidden(true)
            Text(title)
                .font(.title3.bold())
                .foregroundStyle(.white)
            Spacer()
            if let onSettings {
                Button(action: onSettings) {
                    Image(systemName: "gearshape.fill")
                        .font(.title3)
                        .foregroundStyle(.white)
                        .frame(width: 36, height: 36)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel("Settings")
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Brand.primary)
    }
}
