import SwiftUI

struct LimitsView: View {
    var body: some View {
        List {
            Section {
                InfoBox(
                    title: "The short version",
                    text: "No app can stop or fake a power-off. What you can do is make the phone findable even when it's off, and make it harder for a thief to get that far.",
                    systemImage: "lightbulb"
                )
            }

            Section("Not possible for any App Store app") {
                limit("Detect the power/side-button hold or the “slide to power off” screen.")
                limit("Block, delay or cancel shutdown.")
                limit("Fake a shutdown (a black screen would be a fake, and iOS gives apps no way to overlay the system UI).")
                limit("Run any code after the phone is powered off.")
                limit("Silently send an SMS, or toggle Airplane Mode / Find My for you.")
                limit("Open specific Settings pages (only this app's own page).")
            }

            Section("What this app does instead") {
                allowed("Checklist for Apple's own protections, with buttons that open Settings.")
                allowed("Theft Alert: gets a fresh location and opens a pre-filled message to your trusted contact (you tap Send; iOS requires that).")
                allowed("Saves your last known location in the background using significant-change monitoring.")
                allowed("Guides for a Shortcuts automation and for recovering a lost phone.")
            }

            Section("What actually keeps it traceable when it's off") {
                allowed("Find My network (Settings > [your name] > Find My > Find My iPhone). On supported iPhones (iPhone 11 or later, recent iOS) the phone can still be located for a limited time after power-off. It is not indefinite; check Apple's support page for your model.")
                allowed("Send Last Location, Stolen Device Protection, a strong passcode and Control Center off on the lock screen make it much harder to get the phone into Airplane Mode or turned off quietly.")
                limit("Stolen Device Protection does not prevent powering off; it protects what a thief can change.")
            }
        }
        .navigationTitle("Reality check")
    }

    private func limit(_ text: String) -> some View {
        Label(text, systemImage: "xmark.circle.fill")
            .foregroundStyle(.primary)
            .symbolRenderingMode(.multicolor)
    }

    private func allowed(_ text: String) -> some View {
        Label(text, systemImage: "checkmark.circle.fill")
            .foregroundStyle(.primary)
            .symbolRenderingMode(.multicolor)
    }
}
