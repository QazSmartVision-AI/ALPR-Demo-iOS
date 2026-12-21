import SwiftUI

/// In-app quickstart: how to add the ALPR SDK, a first recognition, the options and the usual problems.
/// The same content is in the SDK's QUICKSTART.md.
struct QuickstartView: View {
    var body: some View {
        VStack(spacing: 0) {
            TitleBar(title: "Quickstart")
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("Read vehicles and license plates on the device, in a photo or a camera frame.")
                        .font(.body)
                        .foregroundStyle(.secondary)

                    QuickstartStep(number: 1, title: "Add the framework") {
                        Text("Drag qsvalpr.xcframework into the project, or add this repository as a local package (its Package.swift wraps the framework). In the app target, set it to Embed & Sign.")
                        Text("Add your license to Licenses.plist, under the app's bundle identifier. The SDK checks it when the engine is created.")
                    }

                    QuickstartStep(number: 2, title: "Recognize a photo") {
                        Text("Create the engine once. Run recognition off the main thread.")
                        CodeBlock(text: """
                        import ALPRSDK

                        let licenseText = "QSVL1.…"   // from Licenses.plist
                        let alpr = try ALPR(threads: 4, license: licenseText)

                        let result = try await Task.detached {
                            try alpr.recognize(photo)
                        }.value

                        for plate in result.plates {
                            print(plate.text, plate.country ?? "-")
                        }
                        """)
                    }

                    QuickstartStep(number: 3, title: "Choose what to read") {
                        Text("Detection and plate reading always run. The vehicle and plate details are optional.")
                        CodeBlock(text: """
                        let result = try alpr.recognize(photo, options: AlprOptions(
                            color: true,
                            makeModel: true,
                            bodyStyle: false,
                            country: false,
                            plateScope: .inVehicle))
                        """)
                    }

                    QuickstartStep(number: 4, title: "Live camera frames") {
                        Text("Send one frame at a time as a CGImage. Drop frames that arrive while the previous one is still being read.")
                    }

                    QuickstartStep(number: 5, title: "Thresholds") {
                        BulletList(items: [
                            "score (default 0.5): minimum detection score. Higher finds fewer objects.",
                            "iou (0.5): overlap threshold for duplicate boxes.",
                            "minRecognitionScore (0.1): plates with a lower reading score are dropped.",
                        ])
                    }

                    QuickstartStep(number: 6, title: "Region") {
                        Text("Recognize only part of the image. The four values are fractions (0 to 1) of the width and height. A vehicle is kept when it touches the region, and plates are read only from kept vehicles. Leave region out to read the whole image.")
                        CodeBlock(text: """
                        let region = AlprRegion(left: 0.2, top: 0.4, right: 0.8, bottom: 1.0)
                        let result = try alpr.recognize(photo, region: region)
                        """)
                    }

                    QuickstartStep(number: 7, title: "Troubleshooting") {
                        BulletList(items: [
                            "Library not loaded at launch: set the framework to Embed & Sign.",
                            "model bundles are missing: rebuild the framework; it must contain the data folder.",
                            "The app closes when the camera opens: add NSCameraUsageDescription to Info.plist.",
                            "License error: the license is missing, is for another bundle identifier, or has expired. The message says which.",
                            "No plates found: lower score, or use a photo where the plate is larger.",
                            "Sideways or upside-down live picture: match the camera rotation to the device orientation.",
                            "Slow frames: use a smaller frame and turn off unused options.",
                            "The camera does not work in the Simulator: test live recognition on a device.",
                        ])
                    }

                }
                .padding(20)
            }
        }
        .background(Brand.background)
        .toolbar(.hidden, for: .navigationBar)
    }
}

/// One numbered step with a title and its content.
private struct QuickstartStep<Content: View>: View {
    let number: Int
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Text("\(number)")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(width: 28, height: 28)
                    .background(Circle().fill(Brand.primary))
                Text(title)
                    .font(.headline)
            }
            content
                .font(.subheadline)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 16).fill(Brand.surfaceVariant))
    }
}

/// A monospaced code sample that scrolls sideways when it is wider than the screen.
private struct CodeBlock: View {
    let text: String

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            Text(text)
                .font(.system(size: 13, design: .monospaced))
                .padding(12)
                .fixedSize(horizontal: true, vertical: false)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 10).fill(Color.white))
    }
}

private struct BulletList: View {
    let items: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(items, id: \.self) { item in
                HStack(alignment: .top, spacing: 8) {
                    Text("•")
                    Text(item)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
    }
}
