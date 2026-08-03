import SwiftUI

struct PostFeedView: View {
    @Environment(\.postFeedViewModel)
    var model: PostFeedViewModel

    var body: some View {
        List(model.posts) { post in
            PostView(post)
        }
        .overlay {
            ContentUnavailableView(
                "No Photos Yet",
                systemImage: "camera",
                description: Text("Photos you take appear here."),
            )
        }
        .navigationTitle("Captured Photos")
        .task { await model.load() }
    }
}

#Preview {
    PostFeedView()
}
