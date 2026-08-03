import Foundation

struct CameraError: LocalizedError, ExpressibleByStringLiteral {
    let errorDescription: String?

    init(stringLiteral value: StringLiteralType) {
        self.errorDescription = value
    }

    static let accessDenied: Self = "Camera access is required to take photos."
    static let unavailable: Self = "A camera is not available on this device."
    static let multiCamUnavailable: Self = "This device does not support simultaneous front and back camera capture."
    static let captureFailed: Self = "The photo could not be captured."
}
