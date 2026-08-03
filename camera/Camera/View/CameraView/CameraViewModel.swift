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
            state = .ready
            await camera.start()
            state = .active
        } catch {
            state = .error
        }

        (frontCamera, backCamera) = await camera.sessions()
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
            } catch {
                print(error)
            }
            state = .active
        }
    }
}
