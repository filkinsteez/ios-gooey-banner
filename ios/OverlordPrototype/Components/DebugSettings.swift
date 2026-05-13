import SwiftUI

/// Debug-only sliders for tuning bounce / goo, mirroring the web prototype's
/// settings panel. Only included in DEBUG builds.
struct DebugSettings: View {
    @Binding var bounce: Double
    @Binding var goo: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            sliderRow(label: "Bounce", value: $bounce)
            sliderRow(label: "Goo", value: $goo)
        }
        .padding(12)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .frame(maxWidth: 320)
    }

    @ViewBuilder
    private func sliderRow(label: String, value: Binding<Double>) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(label)
                    .font(.system(size: 11, weight: .bold))
                    .tracking(1.4)
                    .foregroundColor(Color.black.opacity(0.6))
                    .textCase(.uppercase)
                Spacer()
                Text("\(Int(value.wrappedValue))")
                    .font(.system(size: 11, weight: .semibold).monospacedDigit())
                    .foregroundColor(Color.black.opacity(0.6))
            }
            Slider(value: value, in: 0...100)
                .tint(.black)
        }
    }
}

#Preview {
    DebugPreview()
}

private struct DebugPreview: View {
    @State private var bounce: Double = 42
    @State private var goo: Double = 74

    var body: some View {
        DebugSettings(bounce: $bounce, goo: $goo)
            .padding()
            .background(Color(white: 0.95))
    }
}
