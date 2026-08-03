import Foundation
import Observation

@Observable
final class CameraViewModel {
    enum State {
        case idle, ready, active, capturing, inactive, error
    }

    private let camera = CameraSystem()
    private let postRepository = PostRepository.global

    private(set) var postFeed: PostFeedViewModel?
    private(set) var state = State.idle
    private(set) var frontCamera: CameraSystem.Session?
    private(set) var backCamera: CameraSystem.Session?

    var errorMessage: String?

    func load() async {
        do {
            try await camera.configure()
            (frontCamera, backCamera) = try await camera.sessions()
            state = .ready
            await camera.start()
            state = .active
        } catch {
            errorMessage = error.localizedDescription
            state = .error
        }

        postFeed = PostFeedViewModel(postRepository: postRepository)
    }

    func start() {
        Task {
            guard state == .inactive || state == .ready else { return }
            await camera.start()
            state = .active
        }
    }

    func stop() {
        Task {
            await camera.stop()
            state = .inactive
        }
    }

    func capture() {
        Task {
            guard state == .active else { return }
            state = .capturing
            do {
                let data = try await camera.capture()
                try await postRepository.createPost(front: data.front, back: data.back)
            } catch {
                errorMessage = error.localizedDescription
            }
            state = .active
        }
    }
}
