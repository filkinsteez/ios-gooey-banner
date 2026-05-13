import SwiftUI

struct MenuButton: View {
    var body: some View {
        Image(systemName: "line.3.horizontal")
            .font(.system(size: 18, weight: .medium))
            .foregroundColor(.black)
            .frame(width: 44, height: 44)
            .background(.white)
            .clipShape(Circle())
            .shadow(color: .black.opacity(0.08), radius: 20, x: 0, y: 8)
            .shadow(color: .black.opacity(0.02), radius: 6, x: 0, y: 2)
    }
}

#Preview {
    MenuButton()
        .padding()
        .background(Color(white: 0.95))
}
