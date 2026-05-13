import SwiftUI

/// The full pill content: pencil icon + "Live notes . MM:SS" + pause + stop.
/// Always rendered at `finalPillWidth` so the parent overlay can clip it
/// to the current pill width as the metaball expands.
struct LiveNotesPillContent: View {
    let startDate: Date

    var body: some View {
        TimelineView(.periodic(from: startDate, by: 1)) { timeline in
            ZStack(alignment: .leading) {
                Image("PencilSquiggle")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)
                    .position(x: 24, y: 22)

                HStack(alignment: .center, spacing: 9) {
                    Text("Live notes")
                        .lineLimit(1)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.black)

                    Circle()
                        .fill(Color.black.opacity(0.59))
                        .frame(width: 3.2, height: 3.2)

                    Text(formattedElapsedTime(at: timeline.date))
                        .lineLimit(1)
                        .font(.system(size: 15, weight: .regular).monospacedDigit())
                        .foregroundColor(Color.black.opacity(0.59))
                        .frame(width: 48, alignment: .leading)
                }
                .fixedSize(horizontal: true, vertical: true)
                .position(x: 117, y: 22)

                Image("PauseButton")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 36, height: 36)
                    .position(x: 194, y: 22)

                Image("StopButton")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 36, height: 36)
                    .position(x: 236, y: 22)
            }
            .frame(width: 256, height: 44, alignment: .leading)
        }
    }

    private func formattedElapsedTime(at date: Date) -> String {
        let totalSeconds = max(0, Int(date.timeIntervalSince(startDate)))
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

#Preview {
    LiveNotesPillContent(startDate: Date().addingTimeInterval(-2))
        .background(Capsule().fill(.white))
        .shadow(color: .black.opacity(0.08), radius: 20, x: 0, y: 8)
        .padding()
        .background(Color(white: 0.95))
}
