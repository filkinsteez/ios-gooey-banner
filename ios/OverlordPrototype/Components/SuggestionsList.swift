import SwiftUI

struct SuggestionsList: View {
    private struct Suggestion: Identifiable {
        let id = UUID()
        let icon: String
        let label: String
    }

    private let suggestions: [Suggestion] = [
        Suggestion(icon: "movieclapper", label: "Animate my photo"),
        Suggestion(icon: "photo.badge.plus", label: "Create an image"),
        Suggestion(icon: "graduationcap", label: "Learn and grow"),
        Suggestion(icon: "lightbulb", label: "Analyze for me")
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(suggestions) { suggestion in
                SuggestionChip(icon: suggestion.icon, label: suggestion.label)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    SuggestionsList()
        .padding()
        .background(Color.white)
}
