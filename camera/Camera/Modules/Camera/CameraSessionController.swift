import AVFoundation

nonisolated final class CameraSessionController: NSObject, @unchecked Sendable, AVCapturePhotoCaptureDelegate {
    private let output = AVCapturePhotoOutput()
    private var isConfigured = false
    private var captureContinuation: CheckedContinuation<Data, Error>?
    private let queue: DispatchQueue

    let session = AVCaptureSession()
    let device: AVCaptureDevice?

    init(device: AVCaptureDevice?) {
        self.device = device
        self.queue = DispatchQueue(
            label: "re.pierr.aremac.capture.\(device?.uniqueID ?? "default")"
        )
    }

    @concurrent
    func configure() async throws {
        guard await requestAccess() else {
            throw CameraError.accessDenied
        }

        try await continueOnQueue { [self] continuation in
            guard !isConfigured else {
                continuation.resume()
                return
            }

            session.beginConfiguration()
            defer { session.commitConfiguration() }
            session.sessionPreset = .photo

            guard
                let device,
                let input = try? AVCaptureDeviceInput(device: device),
                session.canAddInput(input),
                session.canAddOutput(output)
            else {
                continuation.resume(throwing: CameraError.unavailable)
                return
            }

            session.addInput(input)
            session.addOutput(output)
            output.maxPhotoQualityPrioritization = .quality
            isConfigured = true
            continuation.resume()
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
    func capture() async throws -> Data {
        try await continueOnQueue { [self] continuation in
            guard isConfigured, captureContinuation == nil else {
                continuation.resume(throwing: CameraError.captureFailed)
                return
            }

            captureContinuation = continuation
            let settings = AVCapturePhotoSettings()
            settings.photoQualityPrioritization = .quality
            output.capturePhoto(with: settings, delegate: self)
        }
    }

    // AVCapturePhotoCaptureDelegate
    nonisolated func photoOutput(
        _ output: AVCapturePhotoOutput,
        didFinishProcessingPhoto photo: AVCapturePhoto,
        error: Error?,
    ) {
        let data = photo.fileDataRepresentation()
        queue.async { [self] in
            guard let continuation = captureContinuation else { return }
            captureContinuation = nil

            if let error {
                continuation.resume(throwing: error)
            } else if let data {
                continuation.resume(returning: data)
            } else {
                continuation.resume(throwing: CameraError.captureFailed)
            }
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
