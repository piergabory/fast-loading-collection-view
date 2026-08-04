import AVFoundation

extension CameraSession {
    func connect(preview: AVCaptureVideoPreviewLayer, position: Position) throws {
        switch position {
        case .front:
            try frontCamera.connect(preview: preview)
        case .back:
            try backCamera.connect(preview: preview)
        default: return
        }
    }

    func disconnect(preview: AVCaptureVideoPreviewLayer, position: Position) {
        switch position {
        case .front:
            frontCamera.disconnect(preview: preview)
        case .back:
            backCamera.disconnect(preview: preview)
        default: return
        }
    }
}

nonisolated extension CameraSession.Camera {
    func connect(preview: AVCaptureVideoPreviewLayer) throws {
        preview.setSessionWithNoConnection(session)
        guard preview.connection == nil, let inputPort else { return }
        let connection = AVCaptureConnection(
            inputPort: inputPort,
            videoPreviewLayer: preview,
        )
        guard session.canAddConnection(connection) else {
            throw Failure.connectionRefused
        }
        session.addConnection(connection)
    }

    func disconnect(preview: AVCaptureVideoPreviewLayer) {
        guard let connection = preview.connection else {
            print("""
                WARNING: Attempted to disconnect a preview layer connection \
                that doesn't exist
                """)
            return
        }
        session.removeConnection(connection)
    }
}
