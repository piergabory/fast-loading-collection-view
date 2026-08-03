import SwiftUI

@main
struct CameraApp: App {
    var body: some Scene {
        WindowGroup {
            NavigationStack {
                CameraView()
            }
            .colorScheme(.dark)
        }
    }
}
