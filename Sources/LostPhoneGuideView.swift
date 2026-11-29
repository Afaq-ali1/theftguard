import SwiftUI

struct LostPhoneGuideView: View {
    @Environment(LocationStore.self) private var store

    private let steps: [(title: String, detail: String)] = [
        ("Use another device",
         "Open icloud.com/find on any browser and sign in with your Apple ID. Or use Find My on a family member's Apple device."),
        ("Locate it",
         "Select your iPhone. If it's offline or off, you'll see its last known location, and you can turn on “Notify When Found”."),
        ("Mark As Lost",
         "This locks the phone, shows your message and number on screen, and suspends Apple Pay."),
        ("Call your carrier",
         "Ask them to suspend the line and block the SIM and IMEI."),
        ("Change passwords",
         "Change your Apple ID password, then email, banking and social accounts."),
        ("Report it",
         "File a police report with the serial number or IMEI. Don't confront a thief or go to a location alone."),
        ("Erase only as a last resort",
         "Erasing stops location tracking for that device. Activation Lock still stays on, but you lose the chance to find it.")
    ]

    var body: some View {
        List {
            Section {
                Link(destination: URL(string: "https://www.icloud.com/find")!) {
                    Label("Open icloud.com/find", systemImage: "safari")
                        .font(.headline)
                }
            }

            Section("Last location saved by this app") {
                if let loc = store.lastLocation {
                    Text("\(loc.timeText), \(loc.accuracyText)")
                    Link("Open in Apple Maps", destination: loc.appleMapsURL)
                } else {
                    Text("None saved yet. Enable it in Last-known location.")
                        .foregroundStyle(.secondary)
                }
            }

            Section("Step by step") {
                ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                    HStack(alignment: .top, spacing: 12) {
                        Text("\(index + 1)")
                            .font(.headline)
                            .frame(width: 28, height: 28)
                            .background(Circle().fill(Color.red.opacity(0.2)))
                        VStack(alignment: .leading, spacing: 4) {
                            Text(step.title).font(.headline)
                            Text(step.detail)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 2)
                }
            }
        }
        .navigationTitle("Lost phone guide")
    }
}
