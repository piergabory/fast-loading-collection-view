import AVFoundation
import SwiftUI

struct PreviewView: UIViewRepresentable {
    let model: PreviewViewModel

    func makeUIView(context: Context) -> UIPreviewView {
        let view = UIPreviewView()
        view.clipsToBounds = true
        view.previewLayer.videoGravity = .resizeAspectFill
        updateUIView(view, context: context)
        return view
    }

    func updateUIView(
        _ view: UIPreviewView,
        context: Context,
    ) {
        view.model = model
        model.connect(layer: view.previewLayer)
    }

    static func dismantleUIView(_ view: UIPreviewView, coordinator: ()) {
        view.model?.disconnect(layer: view.previewLayer)
    }
}

final class UIPreviewView: UIView {
    fileprivate var model: PreviewViewModel?

    fileprivate var previewLayer: AVCaptureVideoPreviewLayer {
        guard let previewLayer = layer as? AVCaptureVideoPreviewLayer else {
            preconditionFailure("Unexpected preview layer type")
        }
        return previewLayer
    }

    override class var layerClass: AnyClass {
        AVCaptureVideoPreviewLayer.self
    }
}
