import Foundation

struct CameraError: LocalizedError, ExpressibleByStringLiteral {
    let errorDescription: String?

    init(stringLiteral value: StringLiteralType) {
        self.errorDescription = value
    }

    static let accessDenied: Self = "Camera access is required to take photos."
    static let unavailable: Self = "A camera is not available on this device."
    static let captureFailed: Self = "The photo could not be captured."
}
