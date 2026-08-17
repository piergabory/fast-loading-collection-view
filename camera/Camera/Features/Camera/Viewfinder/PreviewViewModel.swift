import Observation
import AVFoundation

struct PreviewViewModel {
    typealias PreviewLayer = AVCaptureVideoPreviewLayer

    let session: CameraSession
    let cameraPosition: CameraSession.Position

    func connect(layer: PreviewLayer) {
        Task {
            do {
                try await session.connect(preview: layer, position: cameraPosition)
            } catch {
                print(cameraPosition, error)
            }
        }
    }

    func disconnect(layer: PreviewLayer) {
        Task {
            await session.disconnect(preview: layer, position: cameraPosition)
        }
    }
}
