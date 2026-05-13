import SwiftUI

struct ContentView: View {
    @State private var expanded = false
    @State private var bounce: Double = 42
    @State private var goo: Double = 74
    @State private var liveNotesStartedAt = Date()

    var body: some View {
        ZStack(alignment: .top) {
            Color.white
                .ignoresSafeArea()

            VStack(spacing: 0) {
                StatusBar()
                    .frame(height: 44)
                    .padding(.horizontal, 24)
                    .padding(.top, 12)

                HStack(spacing: 0) {
                    MenuButton()
                    HeaderMetaballView(
                        expanded: $expanded,
                        liveNotesStartedAt: liveNotesStartedAt,
                        bounce: bounce,
                        goo: goo
                    )
                    .frame(maxWidth: .infinity)
                }
                .padding(.leading, 16)
                .frame(height: 60)
                .padding(.top, 8)

                SuggestionsList()
                    .padding(.top, 60)
                    .padding(.horizontal, 16)

                Spacer()

                ComposerCard()

                KeyboardView()
            }
            .ignoresSafeArea(.keyboard)

            #if DEBUG
            VStack {
                Spacer()
                DebugSettings(bounce: $bounce, goo: $goo)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 12)
            }
            .ignoresSafeArea()
            #endif
        }
        .onChange(of: expanded) { _, isExpanded in
            if isExpanded {
                liveNotesStartedAt = Date()
            }
        }
    }
}

#Preview {
    ContentView()
}
