import Foundation

struct Post: Identifiable, Sendable {
    let frontPhoto: URL
    let backPhoto: URL
    let captureDate: Date

    var id: Date { captureDate }
}
