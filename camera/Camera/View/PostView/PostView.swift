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
            }
            .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}
