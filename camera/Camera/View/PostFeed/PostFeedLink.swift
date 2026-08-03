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
        .task { await model.load() }
    }

    private var preview: some View {
        HStack {
            ForEach(model.posts.prefix(3)) { post in
                preview(for: post)
            }
        }
    }

    private func preview(for post: Post) -> some View {
        PhotoThumbnail(url: post.backPhoto)
            .aspectRatio(1, contentMode: .fill)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .frame(width: 64, height: 64)
            .padding(.leading, -32)
    }
}

#Preview {
    PostFeedLink()
}
