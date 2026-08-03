import SwiftUI

struct CameraView: View {
    @State
    private var model = CameraViewModel()

    var body: some View {
        VStack {
            Spacer()
            Viewfinder(
                session: model.backCamera,
                placeholder: Image(.backPlaceholder),
            )
            .overlay(alignment: .topLeading) {
                Viewfinder(
                    session: model.frontCamera,
                    placeholder: Image(.frontPlaceholder),
                )
                .padding(8)
                .frame(width: 120)
                .redacted(reason: .privacy)
            }
            .containerShape(.rect(cornerRadius: 24))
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

    private var controls: some View {
        HStack {
            Spacer()
                .frame(maxWidth: .infinity)
            ShutterButton {
                model.capture()
            }
            .disabled(model.state != .active)
            .padding(.horizontal)
            PostFeedLink()
                .frame(maxWidth: .infinity)
        }
    }
}

#Preview {
    NavigationStack {
        CameraView()
    }
    .colorScheme(.dark)
}
