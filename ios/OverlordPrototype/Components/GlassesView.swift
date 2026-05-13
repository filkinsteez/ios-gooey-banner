import SwiftUI

/// Static glasses image that sits over the metaball source circle.
struct GlassesView: View {
    var body: some View {
        Image("Glasses")
            .resizable()
            .scaledToFit()
    }
}

#Preview {
    GlassesView()
        .frame(width: 44, height: 44)
        .padding()
        .background(Color.white)
}
