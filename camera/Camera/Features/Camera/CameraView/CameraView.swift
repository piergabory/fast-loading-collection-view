import SwiftUI

struct CameraView: View {
    @State
    private var model = CameraViewModel()

    var body: some View {
        VStack {
            Spacer()
            postPreview
            Spacer()
            controls
            Spacer()
        }
        .task {
            await model.load()
        }
        .onAppear() {
            model.start()
        }
        .onDisappear {
            model.stop()
        }
    }

    private var postPreview: some View {
        ZStack(alignment: .topLeading) {
            backViewFinder

            frontViewFinder
                .padding(8)
                .frame(width: 160)
                .redacted(reason: .privacy)
        }
        .containerShape(.rect(cornerRadius: 24))
    }

    private var backViewFinder: some View {
        Viewfinder(
            preview: model.backPreview,
            placeholder: Image(.backPlaceholder),
        )
    }

    private var frontViewFinder: some View {
        Viewfinder(
            preview: model.frontPreview,
            placeholder: Image(.frontPlaceholder),
        )
    }

    private var controls: some View {
        HStack {
            Spacer()
                .frame(maxWidth: .infinity)
            shutter
                .padding(.horizontal)
            postFeedLink
        }
    }

    private var shutter: some View {
        ShutterButton {
            model.capture()
        }
        .disabled(model.state != .active)
    }

    private var postFeedLink: some View {
        ZStack {
            if model.state != .idle {
                PostFeedLink()
            }
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    NavigationStack {
        CameraView()
    }
    .colorScheme(.dark)
}
