import SwiftUI

struct ComposerCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Ask Meta AI...")
                    .font(.system(size: 17))
                    .foregroundColor(Color.black.opacity(0.59))
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.top, 6)

            HStack {
                Image(systemName: "plus")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.black)
                    .frame(width: 40, height: 40)
                    .overlay(Circle().stroke(Color(white: 0.9), lineWidth: 1))

                Spacer()

                Text("Fast")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(.black)
                    .padding(.horizontal, 16)
                    .frame(height: 40)
                    .overlay(Capsule().stroke(Color(white: 0.9), lineWidth: 1))

                Image(systemName: "mic.fill")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(.black)
                    .frame(width: 40, height: 40)
                    .overlay(Circle().stroke(Color(white: 0.9), lineWidth: 1))
                    .padding(.leading, 8)
            }
            .padding(.horizontal, 14)
            .padding(.bottom, 10)
        }
        .background(.white)
        .clipShape(
            UnevenRoundedRectangle(
                topLeadingRadius: 28,
                bottomLeadingRadius: 0,
                bottomTrailingRadius: 0,
                topTrailingRadius: 28,
                style: .continuous
            )
        )
        .overlay(
            UnevenRoundedRectangle(
                topLeadingRadius: 28,
                bottomLeadingRadius: 0,
                bottomTrailingRadius: 0,
                topTrailingRadius: 28,
                style: .continuous
            )
            .stroke(Color.black.opacity(0.08), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.02), radius: 4, x: 0, y: -4)
    }
}

#Preview {
    VStack {
        Spacer()
        ComposerCard()
    }
    .background(Color(white: 0.95))
}
