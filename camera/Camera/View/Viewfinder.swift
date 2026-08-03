import AVFoundation
import SwiftUI

struct Viewfinder: View {
    let session: CameraSystem.Session?
    let placeholder: Image?

    var body: some View {
        ZStack {
            if let session {
                VideoPreviewView(session: session)
            } else if let placeholder {
                placeholder
                    .resizable()
                    .blur(radius: 16)
                    .padding(-32)
                    .overlay { pulsingOverlay }
            } else {
                ProgressView()
            }
        }
        .frame(maxWidth: .infinity)
        .clipped()
        .aspectRatio(3 / 4, contentMode: .fit)
        .background(.black)
        .border(.fill)
    }

    private var pulsingOverlay: some View {
        PhaseAnimator([
            .white.opacity(0.2),
            .clear
        ]) { (color: Color) in
            Rectangle().fill(color)
        } animation: { color in
            color == .clear ? .easeOut(duration: 1) : .easeIn(duration: 1)
        }
    }
}

struct VideoPreviewView: UIViewRepresentable {
    let session: AVCaptureSession

    func makeUIView(context: Context) -> VidceoPreviewView {
        let view = VidceoPreviewView()
        view.previewLayer.session = session
        view.previewLayer.videoGravity = .resizeAspect
        return view
    }

    func updateUIView(
        _ view: VidceoPreviewView,
        context: Context,
    ) {
        view.previewLayer.session = session
    }
}

final class VidceoPreviewView: UIView {
    override class var layerClass: AnyClass {
        AVCaptureVideoPreviewLayer.self
    }

    var previewLayer: AVCaptureVideoPreviewLayer {
        guard let previewLayer = layer as? AVCaptureVideoPreviewLayer else {
            preconditionFailure("Unexpected preview layer type")
        }
        return previewLayer
    }
}

#Preview {
    Viewfinder(session: nil, placeholder: Image(.frontPlaceholder))
}
