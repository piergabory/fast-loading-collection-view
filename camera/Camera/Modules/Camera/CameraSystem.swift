import AVFoundation

actor CameraSystem {
    typealias Session = AVCaptureSession

    private let frontCamera = CameraSessionController(
        device: .default(.builtInWideAngleCamera, for: .video, position: .front)
    )
    private let backCamera = CameraSessionController(
        device: .default(.builtInWideAngleCamera, for: .video, position: .back)
    )

    func sessions() -> (front: Session, back: Session) {
        (frontCamera.session, backCamera.session)
    }

    func configure() async throws {
        try await performOnBothSides { camera in
            try await camera.configure()
        }
    }

    func start() async {
        try! await performOnBothSides { camera in
            await camera.start()
        }
    }

    func stop() async {
        frontCamera.stop()
        backCamera.stop()
    }

    func capture() async throws -> (front: Data, back: Data) {
        try await performOnBothSides { camera in
            try await camera.capture()
        }
    }

    @discardableResult
    private func performOnBothSides<Output>(
        _ work: (CameraSessionController) async throws -> Output
    ) async throws -> (Output, Output) {
        async let front = try await work(frontCamera)
        async let back = try await work(backCamera)

        return (try await front, try await back)
    }
}
