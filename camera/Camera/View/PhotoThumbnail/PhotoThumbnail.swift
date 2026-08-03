import SwiftUI

struct PhotoThumbnail: View {
    let url: URL

    var body: some View {
        Image(uiImage: UIImage(contentsOfFile: url.path())!)
    }
}
