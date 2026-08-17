import Foundation
import Observation

@Observable
final class CameraViewModel {
    enum State {
        case idle, ready, active, capturing, inactive, error
    }

    private let session = try! CameraSession()
    private let postRepository = PostRepository.global

    private(set) var state = State.idle
    private(set) var errorMessage: String?
    private(set) var postFeed: PostFeedViewModel?
    private(set) var frontPreview: PreviewViewModel?
    private(set) var backPreview: PreviewViewModel?

    func load() async {
        do {
            try await session.setup()
            state = .ready
            await session.start()
            state = .active

            frontPreview = PreviewViewModel(
                session: session,
                cameraPosition: .front
            )
            backPreview = PreviewViewModel(
                session: session,
                cameraPosition: .back
            )
        } catch {
            errorMessage = error.localizedDescription
            state = .error
        }

        postFeed = PostFeedViewModel(postRepository: postRepository)
    }

    func start() {
        Task {
            guard state == .inactive || state == .ready else { return }
            await session.start()
            state = .active
        }
    }

    func stop() {
        Task {
            await session.stop()
            state = .inactive
        }
    }

    func capture() {
        Task {
            guard state == .active else { return }
            state = .capturing
            do {
                let (id, frontPhoto, backPhoto) = try await session.capture()
            } catch {
                errorMessage = error.localizedDescription
            }
            state = .active
        }
    }
}
