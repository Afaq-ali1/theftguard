import SwiftUI
import CoreLocation

struct TrackingView: View {
    @Environment(LocationStore.self) private var store

    private var statusText: String {
        switch store.authorization {
        case .notDetermined: return "Not asked yet"
        case .restricted: return "Restricted"
        case .denied: return "Denied"
        case .authorizedWhenInUse: return "While Using the App"
        case .authorizedAlways: return "Always"
        @unknown default: return "Unknown"
        }
    }

    var body: some View {
        Form {
            Section("Permission") {
                LabeledContent("Location access", value: statusText)

                switch store.authorization {
                case .notDetermined:
                    Button("Allow location") { store.requestWhenInUse() }
                case .authorizedWhenInUse:
                    Button("Upgrade to “Always”") { store.requestAlways() }
                    Text("If no prompt appears, open Settings > Location > Always.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                case .denied, .restricted:
                    Button("Open Settings") { SettingsOpener.open() }
                case .authorizedAlways:
                    Label("Background access granted", systemImage: "checkmark.seal.fill")
                        .foregroundStyle(.green)
                @unknown default:
                    EmptyView()
                }
            }

            Section {
                Toggle("Save location in background", isOn: Binding(
                    get: { store.monitoringEnabled },
                    set: { store.setMonitoring($0) }
                ))
                .disabled(store.authorization != .authorizedAlways)
            } footer: {
                Text("Uses significant-change monitoring: iOS wakes the app when you move roughly 500 m or more, or change cell towers, and the app saves the position. It's battery-friendly but coarse, and it can't run when the phone is powered off or if the app has been force-quit.")
            }

            Section("Last saved location") {
                if let loc = store.lastLocation {
                    LabeledContent("Time", value: loc.timeText)
                    LabeledContent("Accuracy", value: loc.accuracyText)
                    Link("Open in Apple Maps", destination: loc.appleMapsURL)
                    Link("Open in browser map", destination: loc.webMapsURL)
                } else {
                    Text("Nothing saved yet.")
                        .foregroundStyle(.secondary)
                }
            }

            if let error = store.lastError {
                Section("Status") {
                    Text(error)
                        .font(.footnote)
                        .foregroundStyle(.orange)
                }
            }

            Section {
                InfoBox(
                    title: "Where this is stored",
                    text: "The location is saved on this phone only. If the phone is stolen you can't read it from here, so use Find My for recovery. This is a local record, not a tracker.",
                    systemImage: "internaldrive"
                )
            }
        }
        .navigationTitle("Last-known location")
    }
}
