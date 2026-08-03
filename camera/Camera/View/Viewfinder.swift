import AVFoundation
import SwiftUI

struct Viewfinder: View {
    private let shape = ConcentricRectangle(
        corners: .concentric,
        isUniform: true
    )

    let session: CameraSystem.Session?
    let placeholder: Image?

    var body: some View {
        ZStack {
            if let session {
                VideoPreviewView(session: session)
                    .redactablePhoto()
            } else if let placeholder {
                placeholder
                    .resizable()
                    .redactablePhoto()
                    .redacted(reason: .placeholder)
            } else {
                ProgressView()
            }
        }
        .frame(maxWidth: .infinity)
        .aspectRatio(3 / 4, contentMode: .fit)
        .background(.black)
        .clipShape(shape)
        .overlay {
            shape
                .stroke(lineWidth: 2)
                .foregroundStyle(.foreground.secondary)
                .padding(1)
        }
    }
}

struct VideoPreviewView: UIViewRepresentable {
    let session: CameraPreviewSource

    func makeUIView(context: Context) -> VideoPreviewLayerView {
        let view = VideoPreviewLayerView(session: session.session)
        view.source = session
        view.previewLayer.videoGravity = .resizeAspectFill
        session.connect(to: view.previewLayer)
        return view
    }

    func updateUIView(
        _ view: VideoPreviewLayerView,
        context: Context
    ) {}

    static func dismantleUIView(_ view: VideoPreviewLayerView, coordinator: ()) {
        view.source?.disconnect(from: view.previewLayer)
    }
}

final class VideoPreviewLayerView: UIView {
    let previewLayer: AVCaptureVideoPreviewLayer
    weak var source: CameraPreviewSource?

    init(session: AVCaptureMultiCamSession) {
        previewLayer = AVCaptureVideoPreviewLayer(sessionWithNoConnection: session)
        super.init(frame: .zero)
        layer.addSublayer(previewLayer)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        previewLayer.frame = bounds
    }
}

#Preview {
    Viewfinder(session: nil, placeholder: Image(.frontPlaceholder))
}
