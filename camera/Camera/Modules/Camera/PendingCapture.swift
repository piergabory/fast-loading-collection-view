import AVFoundation

extension CameraSession.Camera {
    nonisolated final class PendingCapture: NSObject,
        AVCapturePhotoCaptureDelegate
    {
        typealias Photo = AVCapturePhoto

        private var continuation: CheckedContinuation<Photo, any Error>?

        func processingResult() async throws -> Photo {
            try await withCheckedThrowingContinuation { [weak self] in
                self?.continuation = $0
            }
        }

        nonisolated func photoOutput(
            _ output: AVCapturePhotoOutput,
            didFinishProcessingPhoto photo: AVCapturePhoto,
            error: (any Error)?,
        ) {
            guard let continuation else {
                print("Nothing is awaiting results, photo is discarded.")
                return
            }
            if let error {
                continuation.resume(throwing: error)
            } else {
                continuation.resume(returning: photo)
            }
        }
    }
}
