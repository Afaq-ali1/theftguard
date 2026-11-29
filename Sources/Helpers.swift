import SwiftUI
import UIKit

enum SettingsOpener {
    /// iOS only allows third-party apps to open *this app's* page in Settings.
    /// Deep links to other Settings pages (App-Prefs:...) are private API and
    /// can get an app rejected, so the UI shows the manual path instead.
    @MainActor
    static func open() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }
}

struct InfoBox: View {
    let title: String
    let text: String
    var systemImage: String = "info.circle"

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(title, systemImage: systemImage)
                .font(.headline)
            Text(text)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
}
