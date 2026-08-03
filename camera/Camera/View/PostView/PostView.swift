import SwiftUI

struct PostView: View {
    private let post: Post

    init(_ post: Post) {
        self.post = post
    }

    var body: some View {
        PhotoThumbnail(url: post.backPhoto)
            .overlay(alignment: .topLeading) {
                PhotoThumbnail(url: post.frontPhoto)
                    .frame(width: 64, height: 64)
            }
            .aspectRatio(3/4, contentMode: .fill)
            .frame(maxWidth: .infinity)
            .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}
