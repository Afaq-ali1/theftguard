import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            List {
                Section("Start here") {
                    NavigationLink {
                        LimitsView()
                    } label: {
                        Label("What iOS allows (and doesn't)", systemImage: "exclamationmark.shield")
                    }
                    NavigationLink {
                        ChecklistView()
                    } label: {
                        Label("Theft-protection checklist", systemImage: "checklist")
                    }
                }

                Section("Act") {
                    NavigationLink {
                        TheftAlertView()
                    } label: {
                        Label("Theft Alert", systemImage: "bell.badge")
                    }
                    NavigationLink {
                        TrackingView()
                    } label: {
                        Label("Last-known location", systemImage: "location.circle")
                    }
                }

                Section("Guides") {
                    NavigationLink {
                        ShortcutsGuideView()
                    } label: {
                        Label("Airplane Mode text automation", systemImage: "airplane")
                    }
                    NavigationLink {
                        LostPhoneGuideView()
                    } label: {
                        Label("Lost-phone emergency guide", systemImage: "lifepreserver")
                    }
                }
            }
            .navigationTitle("TheftGuard")
        }
    }
}

#Preview {
    ContentView()
        .environment(LocationStore.shared)
}
