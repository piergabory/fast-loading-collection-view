import SwiftUI

struct PostFeedView: View {
    @Environment(\.postFeedViewModel)
    var model: PostFeedViewModel

    var body: some View {
        ScrollView {
            LazyVStack {
                ForEach(model.posts) { post in
                    postView(post)
                }
            }
        }
        .navigationTitle("Captured Photos")
        .task { await model.load() }
    }

    private func postView(_ post: Post) -> some View {
        let ts = post.captureDate.timeIntervalSinceReferenceDate
        let random = (ts * 1000).truncatingRemainder(dividingBy: 360) - 180
        return PostView(post)
            .rotationEffect(.degrees(random / 18))
            .scaleEffect(0.8)
    }
}

#Preview {
    PostFeedView()
}
