import AVFoundation
import Dispatch

extension CameraSession {
    nonisolated final class Camera {
        typealias Photo = AVCapturePhoto
        typealias Quality = AVCapturePhotoOutput.QualityPrioritization

        enum Failure: Error {
            case deviceUnavailable
            case unsupportedIO
            case noCompatiblePortsAvailable
            case connectionRefused
            case cannotCaptureDuringProcessing
        }

        unowned let session: AVCaptureMultiCamSession
        private let quality = Quality.speed
        private let output = AVCapturePhotoOutput()
        private let input: AVCaptureDeviceInput
        private let device: AVCaptureDevice

        private var isCapturing = false
        private var connection: AVCaptureConnection?
        private(set) var inputPort: AVCaptureInput.Port?

        init(
            session: AVCaptureMultiCamSession,
            position: Position
        ) throws {
            self.session = session
            self.device = try Camera.getDevice(at: position.avPosition)
            self.input = try AVCaptureDeviceInput(device: device)

            output.maxPhotoQualityPrioritization = quality
        }
    }
}

nonisolated extension CameraSession.Camera {
    func capture() async throws -> Photo {
        if isCapturing {
            throw Failure.cannotCaptureDuringProcessing
        }
        isCapturing = true
        defer { isCapturing = false }

        let settings = AVCapturePhotoSettings()
        settings.photoQualityPrioritization = quality

        let pendingCapture = PendingCapture()
        output.capturePhoto(with: settings, delegate: pendingCapture)

        return try await pendingCapture.processingResult()
    }

    func connectPhotoOutput() throws {
        guard session.canAddOutput(output), session.canAddInput(input) else {
            throw Failure.unsupportedIO
        }
        session.addInputWithNoConnections(input)
        session.addOutputWithNoConnections(output)

        let port = try selectPort()

        let connection = AVCaptureConnection(
            inputPorts: [port],
            output: output,
        )
        guard session.canAddConnection(connection) else {
            throw Failure.connectionRefused
        }
        session.addConnection(connection)

        self.connection = connection
        self.inputPort = port
    }

    private func selectPort() throws -> AVCaptureInput.Port {
        let ports = input.ports(
            for: .video,
            sourceDeviceType: device.deviceType,
            sourceDevicePosition: device.position,
        )
        guard let port = ports.first else {
            throw Failure.noCompatiblePortsAvailable
        }
        return port
    }

    private static func getDevice(
        at position: AVCaptureDevice.Position
    ) throws -> AVCaptureDevice {
        let device = AVCaptureDevice.default(
            .builtInWideAngleCamera,
            for: .video,
            position: position,
        )
        guard let device else {
            throw Failure.deviceUnavailable
        }
        return device
    }
}
