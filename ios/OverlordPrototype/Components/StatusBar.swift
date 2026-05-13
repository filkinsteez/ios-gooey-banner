import SwiftUI

struct StatusBar: View {
    var body: some View {
        HStack(spacing: 0) {
            Text("9:41")
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(.black)

            Spacer()

            HStack(spacing: 6) {
                Image(systemName: "cellularbars")
                Image(systemName: "wifi")
                Image(systemName: "battery.100")
            }
            .font(.system(size: 16, weight: .medium))
            .foregroundColor(.black)
        }
    }
}

#Preview {
    StatusBar()
        .frame(height: 44)
        .padding(.horizontal, 24)
        .background(.white)
}
