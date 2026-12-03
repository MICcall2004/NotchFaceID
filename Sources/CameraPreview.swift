// Live, mirrored camera preview for the enrollment ring.
import AVFoundation
import SwiftUI

/// Selfie-mirrored, aspect-filled view of `session`.
struct CameraPreview: NSViewRepresentable {
    let session: AVCaptureSession

    func makeNSView(context: Context) -> PreviewView { PreviewView(session: session) }
    func updateNSView(_ view: PreviewView, context: Context) { view.mirror() }
}

final class PreviewView: NSView {
    private let preview: AVCaptureVideoPreviewLayer
    private var started: NSObjectProtocol?

    init(session: AVCaptureSession) {
        preview = AVCaptureVideoPreviewLayer(session: session)
        super.init(frame: .zero)
        wantsLayer = true
        layer = preview
        preview.videoGravity = .resizeAspectFill
        preview.backgroundColor = NSColor.black.cgColor
        mirror()
        // On the first enrollment the camera input (and so the connection) arrives after this view exists.
        started = NotificationCenter.default.addObserver(forName: AVCaptureSession.didStartRunningNotification, object: session, queue: .main) { [weak self] _ in
            self?.mirror()
        }
    }

    required init?(coder: NSCoder) { nil }

    deinit { started.map(NotificationCenter.default.removeObserver) }

    /// The connection is nil until Engine adds the camera input, so this runs again on every layout and update.
    func mirror() {
        guard let connection = preview.connection, connection.isVideoMirroringSupported else { return }
        connection.automaticallyAdjustsVideoMirroring = false
        connection.isVideoMirrored = true
    }

    override func layout() {
        super.layout()
        mirror()
    }
}
