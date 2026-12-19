import PhotosUI
import SwiftUI

/// Home: live camera, or a photo chosen from the gallery.
struct HomeView: View {
    @State private var showPicker = false
    @State private var pickedItem: PhotosPickerItem?
    @State private var photo: UIImage?
    @State private var showResult = false
    @State private var showLive = false
    @State private var showQuickstart = false
    @State private var showSettings = false
    @State private var licenseState = ALPRStore.LicenseState.checking

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    header
                    VStack(spacing: 12) {
                        HomeCard(icon: "camera.fill", title: "Live camera",
                                 subtitle: "Read vehicles and plates from the camera") {
                            showLive = true
                        }
                        HomeCard(icon: "photo.on.rectangle", title: "Gallery",
                                 subtitle: "Choose a photo with vehicles or plates") {
                            showPicker = true
                        }
                        HomeCard(icon: "book.fill", title: "Quickstart",
                                 subtitle: "How to add the SDK and read a first result") {
                            showQuickstart = true
                        }
                        LicenseCard(state: licenseState)
                    }
                    .padding(20)
                }
            }
            .background(Brand.background)
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showSettings) { SettingsView() }
            .photosPicker(isPresented: $showPicker, selection: $pickedItem, matching: .images)
            .onChange(of: pickedItem) { item in
                guard let item else { return }
                Task {
                    if let data = try? await item.loadTransferable(type: Data.self),
                       let image = UIImage(data: data) {
                        photo = image
                        showResult = true
                    }
                    pickedItem = nil
                }
            }
            .navigationDestination(isPresented: $showResult) {
                if let photo { ResultView(photo: photo) }
            }
            .navigationDestination(isPresented: $showLive) {
                LiveView()
            }
            .navigationDestination(isPresented: $showQuickstart) {
                QuickstartView()
            }
            .task {
                licenseState = await ALPRStore.checkLicense()
            }
            .task {
                #if DEBUG
                // Test hook for screenshots: `-ALPRSample` (or env ALPR_SAMPLE=1) opens the gallery result with a bundled photo.
                let env = ProcessInfo.processInfo.environment["ALPR_SAMPLE"] != nil
                if (env || ProcessInfo.processInfo.arguments.contains("-ALPRSample")), let sample = UIImage(named: "SamplePhoto") {
                    try? await Task.sleep(nanoseconds: 500_000_000)
                    photo = sample
                    showResult = true
                }
                #endif
                // Test hook for screenshots: `ALPR_OPEN=quickstart` opens the Quickstart screen.
                if ProcessInfo.processInfo.environment["ALPR_OPEN"] == "quickstart" {
                    showQuickstart = true
                }
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                BrandLine()
                Spacer()
                Button {
                    showSettings = true
                } label: {
                    Image(systemName: "gearshape.fill")
                        .font(.title3)
                        .foregroundStyle(.white)
                        .frame(width: 40, height: 40)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel("Settings")
            }
            Text("ALPR Demo")
                .font(.system(size: 30, weight: .bold))
                .foregroundStyle(.white)
                .padding(.top, 16)
            Text("On-device vehicle and license plate recognition")
                .font(.body)
                .foregroundStyle(.white.opacity(0.9))
                .padding(.top, 6)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 24)
        .padding(.top, 18)
        .padding(.bottom, 32)
        .background(
            LinearGradient(colors: [Brand.primary, Brand.bright], startPoint: .topLeading, endPoint: .bottomTrailing)
                .clipShape(UnevenRoundedRectangle(bottomLeadingRadius: 28, bottomTrailingRadius: 28))
                .ignoresSafeArea(edges: .top)
        )
    }
}

/// One home card: an icon in a circle, the title and a subtitle, with a chevron.
struct HomeCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(Brand.primary)
                    .frame(width: 52, height: 52)
                    .background(Circle().fill(Brand.primaryContainer))
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.headline).foregroundStyle(.primary)
                    Text(subtitle).font(.subheadline).foregroundStyle(.secondary)
                }
                Spacer(minLength: 8)
                Image(systemName: "chevron.right")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 20).fill(Brand.surfaceVariant))
        }
        .buttonStyle(.plain)
    }
}

/// The License card: whether the SDK accepted the license in Licenses.plist for this app.
struct LicenseCard: View {
    let state: ALPRStore.LicenseState

    var body: some View {
        let (symbol, color, text): (String, Color, String) = {
            switch state {
            case .checking: return ("hourglass", .secondary, "Checking…")
            case .active: return ("checkmark.shield.fill", .green, "Activated")
            case .missing: return ("key.fill", .orange, "No license · add one to Licenses.plist")
            case .failed(let message): return ("xmark.shield.fill", .red, "Not activated · \(message)")
            }
        }()
        HStack(spacing: 16) {
            Image(systemName: symbol)
                .font(.title3)
                .foregroundStyle(color)
                .frame(width: 52, height: 52)
                .background(Circle().fill(color.opacity(0.15)))
            VStack(alignment: .leading, spacing: 2) {
                Text("License").font(.headline).foregroundStyle(.primary)
                Text(text).font(.subheadline).foregroundStyle(color)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 8)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 20).fill(Brand.surfaceVariant))
    }
}
