import SwiftUI

/// Mock iOS keyboard rendered with SwiftUI primitives. No real input.
struct KeyboardView: View {
    private let topRow: [String] = ["q", "w", "e", "r", "t", "y", "u", "i", "o", "p"]
    private let middleRow: [String] = ["a", "s", "d", "f", "g", "h", "j", "k", "l"]
    private let bottomRow: [String] = ["z", "x", "c", "v", "b", "n", "m"]

    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 0) {
                Spacer()
                Text("I").font(.system(size: 17))
                Spacer()
                Text("The").font(.system(size: 17))
                Spacer()
                Text("I'm").font(.system(size: 17))
                Spacer()
            }
            .frame(height: 36)
            .foregroundColor(.black)

            VStack(spacing: 10) {
                keyRow(letters: topRow)

                HStack(spacing: 6) {
                    Spacer().frame(width: 18)
                    keyRow(letters: middleRow)
                    Spacer().frame(width: 18)
                }

                HStack(spacing: 6) {
                    SystemKey(symbol: "shift")
                    keyRow(letters: bottomRow)
                    SystemKey(symbol: "delete.left")
                }

                HStack(spacing: 6) {
                    Text("123")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.black)
                        .frame(width: 90, height: 44)
                        .background(Color(white: 1.0).opacity(0.92))
                        .clipShape(RoundedRectangle(cornerRadius: 8))

                    Text("space")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(Color(white: 0.4))
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .background(Color(white: 1.0).opacity(0.92))
                        .clipShape(RoundedRectangle(cornerRadius: 8))

                    Text("return")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.black)
                        .frame(width: 90, height: 44)
                        .background(Color(white: 1.0).opacity(0.92))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }

            HStack {
                Image(systemName: "face.smiling")
                    .font(.system(size: 22))
                    .foregroundColor(Color(white: 0.4))
                Spacer()
                Image(systemName: "mic.fill")
                    .font(.system(size: 18))
                    .foregroundColor(Color(white: 0.4))
            }
            .padding(.horizontal, 8)
            .padding(.top, 6)
            .padding(.bottom, 18)
        }
        .padding(.horizontal, 4)
        .padding(.top, 12)
        .background(Color(red: 0.85, green: 0.85, blue: 0.85, opacity: 0.95))
    }

    @ViewBuilder
    private func keyRow(letters: [String]) -> some View {
        HStack(spacing: 6) {
            ForEach(letters, id: \.self) { letter in
                Text(letter)
                    .font(.system(size: 22, weight: .regular))
                    .foregroundColor(Color(white: 0.13))
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                    .background(Color(white: 1.0).opacity(0.92))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            }
        }
    }
}

private struct SystemKey: View {
    let symbol: String

    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: 16))
            .foregroundColor(Color(white: 0.4))
            .frame(width: 42, height: 44)
            .background(Color(white: 0.84).opacity(0.92))
            .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

#Preview {
    KeyboardView()
}
