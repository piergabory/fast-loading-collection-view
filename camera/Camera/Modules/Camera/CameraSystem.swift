import AVFoundation

actor CameraSystem {
    typealias Session = CameraPreviewSource

    private let camera = CameraSessionController()

    func sessions() async throws -> (front: Session, back: Session) {
        try await camera.previewSources()
    }

    func configure() async throws {
        try await camera.configure()
    }

    func start() async {
        await camera.start()
    }

    func stop() async {
        camera.stop()
    }

    func capture() async throws -> (front: Data, back: Data) {
        try await camera.capture()
    }
}
