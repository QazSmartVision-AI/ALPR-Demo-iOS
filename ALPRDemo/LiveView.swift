import ALPRSDK
import AVFoundation
import SwiftUI
import UIKit

/// Live camera, in landscape: the preview is shown as it is, and frames go to the recognizer one at a time.
/// Frames that arrive while a frame is being recognized are dropped, so the boxes stay current.
struct LiveView: View {
    @StateObject private var camera = LiveCamera()
    @State private var showSettings = false

    var body: some View {
        VStack(spacing: 0) {
            TitleBar(title: "Live camera", onSettings: { showSettings = true })
            ZStack(alignment: .bottom) {
                Color.black
                if camera.isAvailable {
                    CameraPreview(camera: camera)
                    if let result = camera.result {
                        BoxOverlay(width: result.width, height: result.height, result: result, mode: .fill)
                    }
                } else {
                    Text(camera.message)
                        .foregroundStyle(.white)
                        .padding()
                }
                Text(camera.status)
                    .font(.callout)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(.black.opacity(0.6))
            }
            .clipped()
        }
        .background(Color.black)
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $showSettings) { SettingsView() }
        .onAppear { Orientation.lock(.landscape) }
        .task { await camera.start() }
        .onDisappear {
            camera.stop()
            Orientation.lock(.portrait)
        }
    }
}

/// The back camera session. Frames are analyzed on a background queue; results come back on the main actor.
@MainActor
final class LiveCamera: ObservableObject {
    @Published var result: AlprResult?
    @Published var status = "Starting camera…"
    @Published var isAvailable = true
    @Published var message = "The camera is not available on this device."

    let session = AVCaptureSession()
    private let output = AVCaptureVideoDataOutput()
    private let analyzer = FrameAnalyzer()
    private var configured = false
    private weak var previewLayer: AVCaptureVideoPreviewLayer?
    private var orientationObserver: NSObjectProtocol?

    func attachPreview(_ layer: AVCaptureVideoPreviewLayer) {
        previewLayer = layer
        updateRotation()
    }

    func start() async {
        guard await requestAccess() else {
            status = "Camera permission is needed for the live view."
            return
        }
        guard configure() else { return }
        analyzer.onResult = { [weak self] found, ms in
            Task { @MainActor in
                self?.result = found
                self?.status = Self.statusText(found, ms: ms)
            }
        }
        analyzer.onError = { [weak self] message in
            Task { @MainActor in self?.status = "Error: \(message)" }
        }
        UIDevice.current.beginGeneratingDeviceOrientationNotifications()
        orientationObserver = NotificationCenter.default.addObserver(
            forName: UIDevice.orientationDidChangeNotification, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.updateRotation() }
        }
        updateRotation()
        let session = session
        Task.detached { session.startRunning() }
        status = "Point the camera at a vehicle or license plate."
    }

    func stop() {
        if let orientationObserver { NotificationCenter.default.removeObserver(orientationObserver) }
        orientationObserver = nil
        UIDevice.current.endGeneratingDeviceOrientationNotifications()
        let session = session
        Task.detached { session.stopRunning() }
    }

    private func requestAccess() async -> Bool {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized: return true
        case .notDetermined: return await AVCaptureDevice.requestAccess(for: .video)
        default: return false
        }
    }

    private func configure() -> Bool {
        if configured { return true }
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
              let input = try? AVCaptureDeviceInput(device: device) else {
            isAvailable = false
            return false
        }
        session.beginConfiguration()
        if session.canAddInput(input) { session.addInput(input) }
        // Capture at 1920 x 1280 when the camera offers that format (no session preset has this size).
        // Otherwise use 1280 x 720, which is the size the models are tested on.
        let wanted = device.formats.first { format in
            let size = CMVideoFormatDescriptionGetDimensions(format.formatDescription)
            return size.width == 1920 && size.height == 1280
                && format.videoSupportedFrameRateRanges.contains { $0.maxFrameRate >= 24 }
        }
        if let wanted, (try? device.lockForConfiguration()) != nil {
            device.activeFormat = wanted
            device.unlockForConfiguration()
            session.sessionPreset = .inputPriority
        } else {
            session.sessionPreset = session.canSetSessionPreset(.hd1280x720) ? .hd1280x720 : .high
        }
        output.videoSettings = [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA]
        output.alwaysDiscardsLateVideoFrames = true
        output.setSampleBufferDelegate(analyzer, queue: analyzer.queue)
        if session.canAddOutput(output) { session.addOutput(output) }
        session.commitConfiguration()
        configured = true
        return true
    }

    /// Turns the camera image (frames and preview) to match the device, so the picture is upright in landscape too.
    private func updateRotation() {
        let device = UIDevice.current.orientation
        if #available(iOS 17.0, *) {
            let angle: CGFloat
            switch device {
            case .portrait: angle = 90
            case .portraitUpsideDown: angle = 270
            case .landscapeLeft: angle = 0
            case .landscapeRight: angle = 180
            default: return   // face up or down, unknown: keep the current angle
            }
            for connection in [output.connection(with: .video), previewLayer?.connection].compactMap({ $0 }) {
                if connection.isVideoRotationAngleSupported(angle) { connection.videoRotationAngle = angle }
            }
        } else {
            // iOS 16: AVCaptureVideoOrientation names the camera's sides, the reverse of the device's.
            let orientation: AVCaptureVideoOrientation
            switch device {
            case .portrait: orientation = .portrait
            case .portraitUpsideDown: orientation = .portraitUpsideDown
            case .landscapeLeft: orientation = .landscapeRight
            case .landscapeRight: orientation = .landscapeLeft
            default: return
            }
            for connection in [output.connection(with: .video), previewLayer?.connection].compactMap({ $0 }) {
                if connection.isVideoOrientationSupported { connection.videoOrientation = orientation }
            }
        }
    }

    private static func statusText(_ result: AlprResult, ms: Int) -> String {
        var lines = ["\(result.width)x\(result.height)  ·  \(result.vehicles.count) vehicles, \(result.plates.count) plates  (\(ms) ms)"]
        if let v = result.vehicles.first { lines.append(Details.vehicleTitle(v)) }
        if let p = result.plates.first { lines.append(Details.plateLine(p)) }
        return lines.joined(separator: "\n")
    }
}

/// Receives camera frames on its own queue. A frame is dropped while the previous one is being recognized.
final class FrameAnalyzer: NSObject, AVCaptureVideoDataOutputSampleBufferDelegate, @unchecked Sendable {
    let queue = DispatchQueue(label: "alpr.live.analysis")
    var onResult: ((AlprResult, Int) -> Void)?
    var onError: ((String) -> Void)?
    private let context = CIContext()
    private var busy = false   // only touched on `queue`

    /// Optional region of the frame: vehicles that touch it are kept, and the rest is skipped. Nil analyses the whole frame.
    static let region: AlprRegion? = nil

    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer,
                       from connection: AVCaptureConnection) {
        guard !busy, let pixels = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        busy = true
        defer { busy = false }
        let image = CIImage(cvPixelBuffer: pixels)
        guard let cgImage = context.createCGImage(image, from: image.extent) else { return }
        do {
            let engine = try ALPRStore.shared()
            let started = Date()
            // Read on every frame, so a change in Settings applies to the next frame.
            let found = try engine.recognize(cgImage, options: AppSettings.options,
                                             thresholds: AppSettings.thresholds,
                                             region: FrameAnalyzer.region)
            onResult?(found, Int(Date().timeIntervalSince(started) * 1000))
        } catch {
            onError?(error.localizedDescription)
        }
    }
}

/// The camera preview, filling the view. It registers its layer with the camera so the rotation applies to it too.
struct CameraPreview: UIViewRepresentable {
    let camera: LiveCamera

    func makeUIView(context: Context) -> PreviewView {
        let view = PreviewView()
        view.previewLayer.session = camera.session
        view.previewLayer.videoGravity = .resizeAspectFill
        camera.attachPreview(view.previewLayer)
        return view
    }

    func updateUIView(_ uiView: PreviewView, context: Context) {}

    final class PreviewView: UIView {
        override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
        var previewLayer: AVCaptureVideoPreviewLayer { layer as! AVCaptureVideoPreviewLayer }
    }
}

/// Lets the live screen turn the app to landscape. The other screens stay portrait.
final class AppDelegate: NSObject, UIApplicationDelegate {
    static var allowedOrientations: UIInterfaceOrientationMask = .portrait

    func application(_ application: UIApplication,
                     supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
        AppDelegate.allowedOrientations
    }
}

enum Orientation {
    /// Allows the given orientations and turns the window to match, if it is not already there.
    @MainActor
    static func lock(_ mask: UIInterfaceOrientationMask) {
        AppDelegate.allowedOrientations = mask
        guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene else { return }
        scene.requestGeometryUpdate(.iOS(interfaceOrientations: mask))
        scene.windows.first?.rootViewController?.setNeedsUpdateOfSupportedInterfaceOrientations()
    }
}
