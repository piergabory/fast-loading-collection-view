import Observation
import SwiftUI

extension EnvironmentValues {
    @Entry
    var postFeedViewModel = PostFeedViewModel.shared
}

@Observable
final class PostFeedViewModel {
    static let shared = PostFeedViewModel()

    private let postRepository: PostRepository
    private(set) var posts: [Post] = []

    init(postRepository: PostRepository = .global) {
        self.postRepository = postRepository
    }

    func load() async {
        do {
            posts = try await postRepository.loadPosts()
        } catch {
            print(error)
        }
    }
}

