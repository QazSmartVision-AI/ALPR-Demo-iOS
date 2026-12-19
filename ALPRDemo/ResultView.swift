import ALPRSDK
import SwiftUI

/// Shows the photo chosen in the gallery, with its vehicles and plates recognized.
struct ResultView: View {
    let photo: UIImage
    @State private var result: AlprResult?
    @State private var failure: String?
    @State private var showSettings = false

    var body: some View {
        VStack(spacing: 0) {
            TitleBar(title: "Gallery", onSettings: { showSettings = true })
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Annotated(photo: photo, result: result)
                    if let failure {
                        Text(failure).foregroundStyle(.red)
                    } else if let result {
                        Text(Details.summary(result))
                            .font(.callout.monospaced())
                            .textSelection(.enabled)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    } else {
                        ProgressView("Recognizing…")
                    }
                }
                .padding(16)
            }
        }
        .background(Brand.background)
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $showSettings, onDismiss: {
            // Settings may have changed: read the photo again with them.
            result = nil
            failure = nil
            Task { await recognize() }
        }) {
            SettingsView()
        }
        .task { await recognize() }
    }

    private func recognize() async {
        do {
            let engine = try ALPRStore.shared()
            let image = photo
            let options = AppSettings.options
            let thresholds = AppSettings.thresholds
            let output = try await Task.detached(priority: .userInitiated) {
                try engine.recognize(image, options: options, thresholds: thresholds)
            }.value
            result = output
        } catch {
            failure = error.localizedDescription
        }
    }
}

/// The picture with vehicle and plate boxes drawn on it, scaled to fit the width.
struct Annotated: View {
    let photo: UIImage
    let result: AlprResult?

    var body: some View {
        let aspect = photo.size.width / max(photo.size.height, 1)
        Image(uiImage: photo)
            .resizable()
            .aspectRatio(aspect, contentMode: .fit)
            .overlay {
                if let result {
                    BoxOverlay(width: result.width, height: result.height, result: result, mode: .fit)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

/// Draws the result's boxes on top of a view that shows the image of width x height pixels.
/// `mode` is .fit for a picture shown whole, and .fill for the live preview, which is cropped to fill.
struct BoxOverlay: View {
    enum Mode { case fit, fill }

    let width: Int
    let height: Int
    let result: AlprResult
    let mode: Mode

    var body: some View {
        Canvas { context, size in
            let imageW = CGFloat(width)
            let imageH = CGFloat(height)
            let scale = mode == .fill
                ? max(size.width / imageW, size.height / imageH)
                : min(size.width / imageW, size.height / imageH)
            let dx = (size.width - imageW * scale) / 2
            let dy = (size.height - imageH * scale) / 2
            func rect(_ b: Box) -> CGRect {
                CGRect(x: CGFloat(b.left) * scale + dx, y: CGFloat(b.top) * scale + dy,
                       width: CGFloat(b.width) * scale, height: CGFloat(b.height) * scale)
            }
            for v in result.vehicles {
                let r = rect(v.bbox)
                context.stroke(Path(r), with: .color(Brand.vehicleBox), lineWidth: 3)
                BoxOverlay.drawLabel(&context, Details.vehicleTitle(v), canvas: size, box: r, above: true)
            }
            for p in result.plates {
                let r = rect(p.bbox)
                context.stroke(Path(r), with: .color(Brand.plateBox), lineWidth: 3)
                let mark = p.needsReview ? " ?" : ""
                BoxOverlay.drawLabel(&context, p.text + mark + (p.country.map { " · \($0)" } ?? ""),
                                     canvas: size, box: r, above: false)
            }
        }
        .allowsHitTesting(false)
    }

    /// Draws a label on a dark pill next to a box, kept inside the canvas.
    private static func drawLabel(_ context: inout GraphicsContext, _ text: String,
                                  canvas: CGSize, box: CGRect, above: Bool) {
        let resolved = context.resolve(Text(text).font(.caption.bold()).foregroundColor(.white))
        let s = resolved.measure(in: canvas)
        let pad: CGFloat = 6
        let w = s.width + pad * 2
        let h = s.height + pad
        let x = min(max(0, box.minX), max(0, canvas.width - w))
        let y = min(max(0, above ? box.minY - h - 4 : box.maxY + 4), max(0, canvas.height - h))
        let pill = CGRect(x: x, y: y, width: w, height: h)
        context.fill(Path(roundedRect: pill, cornerRadius: 6), with: .color(.black.opacity(0.6)))
        context.draw(resolved, at: CGPoint(x: x + pad, y: y + pad / 2), anchor: .topLeading)
    }
}
