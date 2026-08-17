import AVFoundation

actor CameraSession {
    enum Failure: Error {
        case multiCamIsNotSupported
        case cameraAccessDenied
        case overHardwareCapacity
    }

    struct Position: Hashable, Sendable {
        let avPosition: AVCaptureDevice.Position
        let galleryTag: String

        static let front = Position(avPosition: .front, galleryTag: "front")
        static let back = Position(avPosition: .back, galleryTag: "back")
    }

    private let executor = DispatchSerialQueue(label: "net.piergabory.camera")
    nonisolated var unownedExecutor: UnownedSerialExecutor {
        executor.asUnownedSerialExecutor()
    }

    private let session = AVCaptureMultiCamSession()
    let frontCamera: Camera
    let backCamera: Camera

    private var isConfigured = false

    init() throws {
        guard AVCaptureMultiCamSession.isMultiCamSupported else {
            throw Failure.multiCamIsNotSupported
        }
        frontCamera = try Camera(
            session: session,
            position: .front,
        )
        backCamera = try Camera(
            session: session,
            position: .back,
        )
    }

    func setup() async throws {
        try await requestAccess()
        try configureSession()
    }

    func start() {
        precondition(isConfigured, "Session must be configured first.")
        if !session.isRunning {
            session.startRunning()
        }
    }

    func stop() {
        if session.isRunning {
            session.stopRunning()
        }
    }

    func capture(to gallery: Gallery = .shared) async throws -> (
        id: UUID, front: Gallery.Photo, back: Gallery.Photo
    ) {
        let id = UUID()

        async let frontPhoto = Task {
            let photo = try await frontCamera.capture()
            return try await gallery.save(
                photo: photo,
                tag: Position.front.galleryTag,
                id: id
            )
        }
        .value

        async let backPhoto = Task {
            let photo = try await backCamera.capture()
            return try await gallery.save(
                photo: photo,
                tag: Position.back.galleryTag,
                id: id
            )
        }
        .value

        return (id, try await frontPhoto, try await backPhoto)
    }

    // MARK: Private

    private func configureSession() throws {
        session.beginConfiguration()
        defer { session.commitConfiguration() }

        do {
            try frontCamera.connectPhotoOutput()
            try backCamera.connectPhotoOutput()
            guard session.hardwareCost < 1 else {
                throw Failure.overHardwareCapacity
            }
        } catch {
            cleanupSessionIO()
            throw error
        }
        isConfigured = true
    }

    private func cleanupSessionIO() {
        for input in session.inputs {
            session.removeInput(input)
        }
        for output in session.outputs {
            session.removeOutput(output)
        }
        isConfigured = false
    }

    private func requestAccess() async throws {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            return
        case .notDetermined:
            let isAuthorized = await AVCaptureDevice.requestAccess(for: .video)
            if !isAuthorized {
                throw Failure.cameraAccessDenied
            }
        default:
            throw Failure.cameraAccessDenied
        }
    }
}
