import SwiftUI

struct ShortcutsGuideView: View {
    private let steps: [(title: String, detail: String)] = [
        ("Open Shortcuts",
         "Tap the Automation tab at the bottom, then the + button (New Automation)."),
        ("Choose the trigger",
         "Scroll to Airplane Mode, pick Is Turned On, then tap Next."),
        ("Add “Get Current Location”",
         "Tap Add Action, search “Get Current Location” and add it."),
        ("Add “Send Message”",
         "Add the Send Message action. Set the recipient to your trusted contact."),
        ("Write the message",
         "Type: “Airplane Mode was just turned on. My location:” then tap the message field and insert the Current Location variable (it becomes a map link)."),
        ("Run without asking",
         "Tap Next, choose Run Immediately, and turn off Notify When Run if you want it quiet. Tap Done."),
        ("Test it",
         "Switch Airplane Mode on from Control Center and check your contact received the message.")
    ]

    var body: some View {
        List {
            Section {
                InfoBox(
                    title: "Honest limits",
                    text: "Airplane Mode turns cellular off, so the message only sends if Wi-Fi is on (it goes as an iMessage) or when connectivity returns. A thief who turns off Wi-Fi too will block it. iOS may also ask for confirmation for Messages actions in some versions. Test it on your own phone. Disabling Control Center on the lock screen (see the checklist) is the better first defence.",
                    systemImage: "exclamationmark.triangle"
                )
            }

            Section("Setup steps") {
                ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                    HStack(alignment: .top, spacing: 12) {
                        Text("\(index + 1)")
                            .font(.headline)
                            .frame(width: 28, height: 28)
                            .background(Circle().fill(Color.accentColor.opacity(0.2)))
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

            Section {
                Link(destination: URL(string: "shortcuts://")!) {
                    Label("Open Shortcuts", systemImage: "arrow.up.forward.app")
                }
            } footer: {
                Text("There is no automation trigger for power-off, so Airplane Mode is the closest available event.")
            }
        }
        .navigationTitle("Airplane Mode text")
    }
}
