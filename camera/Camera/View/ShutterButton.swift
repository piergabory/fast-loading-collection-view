import SwiftUI

struct ShutterButton: View {
    let action: () -> Void

    @State
    private var trigger = false

    var body: some View {
        Button {
            action()
        } label: {
            ZStack {
                Circle()
                    .stroke(lineWidth: 2)
                Circle()
                    .fill()
                    .padding(4)
            }
            .foregroundStyle(.foreground)
            .frame(height: 64)
        }
        .simultaneousGesture(
            LongPressGesture(minimumDuration: 0, maximumDistance: 64)
                .onChanged { trigger = $0 }
        )
        .sensoryFeedback(.impact, trigger: trigger)
    }
}

#Preview {
    ShutterButton {}
}
