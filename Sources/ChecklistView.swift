import SwiftUI

struct ChecklistItem: Identifiable {
    let id: String
    let title: String
    let why: String
    let path: String

    static let all: [ChecklistItem] = [
        ChecklistItem(
            id: "findmy",
            title: "Turn on Find My iPhone",
            why: "Lets you locate, lock and erase the phone, and enables Activation Lock.",
            path: "Settings > [your name] > Find My > Find My iPhone"
        ),
        ChecklistItem(
            id: "network",
            title: "Turn on Find My network",
            why: "Helps locate the phone when it's offline or, on supported models, powered off (for a limited time).",
            path: "Settings > [your name] > Find My > Find My iPhone > Find My network"
        ),
        ChecklistItem(
            id: "lastloc",
            title: "Turn on Send Last Location",
            why: "Sends the phone's location to Apple when the battery is critically low.",
            path: "Settings > [your name] > Find My > Find My iPhone > Send Last Location"
        ),
        ChecklistItem(
            id: "sdp",
            title: "Turn on Stolen Device Protection",
            why: "Away from familiar places, sensitive changes (Apple ID password, turning off Find My) need Face ID/Touch ID plus a delay. Requires iOS 17.3 or later.",
            path: "Settings > Face ID & Passcode > Stolen Device Protection"
        ),
        ChecklistItem(
            id: "cc",
            title: "Disable Control Center on the lock screen",
            why: "Stops a thief swiping down to switch on Airplane Mode before you can track the phone.",
            path: "Settings > Face ID & Passcode > Allow Access When Locked > Control Center (off)"
        ),
        ChecklistItem(
            id: "passcode",
            title: "Use a strong passcode",
            why: "Use a custom alphanumeric code or at least six random digits; avoid birthdays and repeats. Shoulder-surfed 4-digit codes are the most common way thieves get in.",
            path: "Settings > Face ID & Passcode > Change Passcode > Passcode Options"
        )
    ]
}

struct ChecklistView: View {
    @AppStorage("checklistDone") private var doneRaw = ""

    private var done: Set<String> {
        Set(doneRaw.split(separator: ",").map(String.init))
    }

    private func toggle(_ id: String) {
        var set = done
        if set.contains(id) { set.remove(id) } else { set.insert(id) }
        doneRaw = set.sorted().joined(separator: ",")
    }

    var body: some View {
        List {
            Section {
                let count = ChecklistItem.all.filter { done.contains($0.id) }.count
                ProgressView(value: Double(count), total: Double(ChecklistItem.all.count)) {
                    Text("\(count) of \(ChecklistItem.all.count) done")
                        .font(.subheadline)
                }
                Text("iOS only lets this app open its own Settings page, so each item shows the exact path to follow. Tick items yourself once you've checked them; the app can't read these settings.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            ForEach(ChecklistItem.all) { item in
                Section {
                    Button {
                        toggle(item.id)
                    } label: {
                        HStack(alignment: .top) {
                            Image(systemName: done.contains(item.id) ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(done.contains(item.id) ? .green : .secondary)
                                .font(.title3)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(item.title).font(.headline)
                                Text(item.why)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .buttonStyle(.plain)

                    Text(item.path)
                        .font(.footnote.monospaced())
                        .textSelection(.enabled)

                    Button("Open Settings") {
                        SettingsOpener.open()
                    }
                    .buttonStyle(.borderless)
                }
            }
        }
        .navigationTitle("Checklist")
    }
}
