import SwiftUI

struct PostFeedLink: View {
    @Environment(\.postFeedViewModel)
    var model: PostFeedViewModel

    var body: some View {
        NavigationLink {
            PostFeedView()
        } label: {
            preview
        }
        .disabled(model.posts.isEmpty)
        .task { await model.load() }
    }

    @ViewBuilder
    private var preview: some View {
        if let post = model.posts.first {
            PhotoThumbnail(url: post.backPhoto)
                .aspectRatio(1, contentMode: .fill)
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .frame(width: 64, height: 64)
                .padding(.leading, -32)
        }
    }
}

#Preview {
    PostFeedLink()
}
