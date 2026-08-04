import SwiftUI

struct Viewfinder: View {
    private let shape = ConcentricRectangle(
        corners: .concentric,
        isUniform: true
    )

    let preview: PreviewViewModel?
    let placeholder: Image?

    var body: some View {
        ZStack {
            if let preview {
                PreviewView(model: preview)
                    .redactablePhoto()
            } else if let placeholder {
                placeholder
                    .resizable()
                    .redactablePhoto()
                    .redacted(reason: .placeholder)
            } else {
                ProgressView()
            }
        }
        .frame(maxWidth: .infinity)
        .aspectRatio(3 / 4, contentMode: .fit)
        .background(.black)
        .clipShape(shape)
        .overlay {
            shape
                .stroke(lineWidth: 2)
                .foregroundStyle(.foreground.secondary)
                .padding(1)
        }
    }
}

