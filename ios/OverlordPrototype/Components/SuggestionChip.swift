import SwiftUI

struct SuggestionChip: View {
    let icon: String
    let label: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(Color(red: 0.392, green: 0.149, blue: 1.0))
                .frame(width: 20, height: 20)

            Text(label)
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(.black)
        }
        .padding(.leading, 12)
        .padding(.trailing, 16)
        .padding(.vertical, 12)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .shadow(color: .black.opacity(0.06), radius: 15, x: 0, y: 6)
        .shadow(color: .black.opacity(0.02), radius: 1.5, x: 0, y: 1)
    }
}

#Preview {
    SuggestionChip(icon: "movieclapper", label: "Animate my photo")
        .padding()
        .background(Color(white: 0.95))
}
