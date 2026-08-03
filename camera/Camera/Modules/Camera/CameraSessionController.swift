@preconcurrency import AVFoundation

nonisolated final class CameraSessionController: NSObject, @unchecked Sendable, AVCapturePhotoCaptureDelegate {
    private let session = AVCaptureMultiCamSession()
    private let frontOutput = AVCapturePhotoOutput()
    private let backOutput = AVCapturePhotoOutput()
    private let queue = DispatchQueue(label: "re.pierr.aremac.capture.multicam")

    private var isConfigured = false
    private var previews: (front: CameraPreviewSource, back: CameraPreviewSource)?
    private var captureContinuations: [ObjectIdentifier: CheckedContinuation<Data, Error>] = [:]

    @concurrent
    func configure() async throws {
        guard await requestAccess() else {
            throw CameraError.accessDenied
        }
        guard AVCaptureMultiCamSession.isMultiCamSupported else {
            throw CameraError.multiCamUnavailable
        }

        try await continueOnQueue { [self] continuation in
            guard !isConfigured else {
                continuation.resume()
                return
            }

            do {
                session.beginConfiguration()
                defer { session.commitConfiguration() }

                let frontPort = try addCamera(position: .front, output: frontOutput)
                let backPort = try addCamera(position: .back, output: backOutput)

                frontOutput.maxPhotoQualityPrioritization = .quality
                backOutput.maxPhotoQualityPrioritization = .quality
                previews = (
                    CameraPreviewSource(session: session, port: frontPort, queue: queue),
                    CameraPreviewSource(session: session, port: backPort, queue: queue)
                )
                isConfigured = true
                continuation.resume()
            } catch {
                session.inputs.forEach(session.removeInput)
                session.outputs.forEach(session.removeOutput)
                continuation.resume(throwing: error)
            }
        }
    }

    @concurrent
    func previewSources() async throws -> (front: CameraPreviewSource, back: CameraPreviewSource) {
        try await continueOnQueue { [self] continuation in
            guard let previews else {
                continuation.resume(throwing: CameraError.unavailable)
                return
            }
            continuation.resume(returning: previews)
        }
    }

    @concurrent
    func start() async {
        try? await continueOnQueue { [self] continuation in
            if isConfigured && !session.isRunning {
                session.startRunning()
            }
            continuation.resume()
        }
    }

    func stop() {
        queue.async { [self] in
            if session.isRunning {
                session.stopRunning()
            }
        }
    }

    @concurrent
    func capture() async throws -> (front: Data, back: Data) {
        async let front = capture(with: frontOutput)
        async let back = capture(with: backOutput)
        return try await (front, back)
    }

    nonisolated func photoOutput(
        _ output: AVCapturePhotoOutput,
        didFinishProcessingPhoto photo: AVCapturePhoto,
        error: Error?
    ) {
        let data = photo.fileDataRepresentation()
        let key = ObjectIdentifier(output)
        queue.async { [self] in
            guard let continuation = captureContinuations.removeValue(forKey: key) else { return }

            if let error {
                continuation.resume(throwing: error)
            } else if let data {
                continuation.resume(returning: data)
            } else {
                continuation.resume(throwing: CameraError.captureFailed)
            }
        }
    }

    private func addCamera(
        position: AVCaptureDevice.Position,
        output: AVCapturePhotoOutput
    ) throws -> AVCaptureInput.Port {
        guard
            let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: position),
            let input = try? AVCaptureDeviceInput(device: device),
            session.canAddInput(input),
            session.canAddOutput(output)
        else {
            throw CameraError.unavailable
        }

        session.addInputWithNoConnections(input)
        session.addOutputWithNoConnections(output)

        guard
            let port = input.ports(
                for: .video,
                sourceDeviceType: device.deviceType,
                sourceDevicePosition: position
            ).first
        else {
            throw CameraError.unavailable
        }

        let connection = AVCaptureConnection(inputPorts: [port], output: output)
        guard session.canAddConnection(connection) else {
            throw CameraError.multiCamUnavailable
        }
        session.addConnection(connection)
        return port
    }

    private func capture(with output: AVCapturePhotoOutput) async throws -> Data {
        try await continueOnQueue { [self] continuation in
            let key = ObjectIdentifier(output)
            guard isConfigured, captureContinuations[key] == nil else {
                continuation.resume(throwing: CameraError.captureFailed)
                return
            }

            captureContinuations[key] = continuation
            let settings = AVCapturePhotoSettings()
            settings.photoQualityPrioritization = .quality
            output.capturePhoto(with: settings, delegate: self)
        }
    }

    private func continueOnQueue<Value>(
        _ work: @escaping (CheckedContinuation<Value, Error>) -> Void
    ) async throws -> Value {
        try await withCheckedThrowingContinuation { continuation in
            queue.async { work(continuation) }
        }
    }

    private func requestAccess() async -> Bool {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            true
        case .notDetermined:
            await AVCaptureDevice.requestAccess(for: .video)
        default:
            false
        }
    }
}

nonisolated final class CameraPreviewSource: @unchecked Sendable {
    let session: AVCaptureMultiCamSession
    private let port: AVCaptureInput.Port
    private let queue: DispatchQueue

    init(session: AVCaptureMultiCamSession, port: AVCaptureInput.Port, queue: DispatchQueue) {
        self.session = session
        self.port = port
        self.queue = queue
    }

    func connect(to previewLayer: AVCaptureVideoPreviewLayer) {
        queue.async { [self] in
            guard previewLayer.connection == nil else { return }
            let connection = AVCaptureConnection(inputPort: port, videoPreviewLayer: previewLayer)
            guard session.canAddConnection(connection) else { return }
            session.addConnection(connection)
        }
    }

    func disconnect(from previewLayer: AVCaptureVideoPreviewLayer) {
        queue.async { [self] in
            guard let connection = previewLayer.connection else { return }
            session.removeConnection(connection)
        }
    }
}
