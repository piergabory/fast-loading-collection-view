import SwiftUI

struct ShutterButton: View {
    let action: () -> Void
    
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
    }
}

#Preview {
    ShutterButton {}
}
