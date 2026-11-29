import SwiftUI
import MessageUI

struct MessageComposeView: UIViewControllerRepresentable {
    let recipients: [String]
    let body: String
    let onFinish: () -> Void

    func makeUIViewController(context: Context) -> MFMessageComposeViewController {
        let controller = MFMessageComposeViewController()
        controller.recipients = recipients
        controller.body = body
        controller.messageComposeDelegate = context.coordinator
        return controller
    }

    func updateUIViewController(_ uiViewController: MFMessageComposeViewController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(onFinish: onFinish) }

    final class Coordinator: NSObject, MFMessageComposeViewControllerDelegate {
        let onFinish: () -> Void
        init(onFinish: @escaping () -> Void) { self.onFinish = onFinish }

        func messageComposeViewController(
            _ controller: MFMessageComposeViewController,
            didFinishWith result: MessageComposeResult
        ) {
            onFinish()
        }
    }
}

struct TheftAlertView: View {
    @Environment(LocationStore.self) private var store
    @AppStorage("trustedContactName") private var contactName = ""
    @AppStorage("trustedContactNumber") private var contactNumber = ""

    @State private var isLocating = false
    @State private var alertText = ""
    @State private var showCompose = false
    @State private var statusMessage: String?

    var body: some View {
        Form {
            Section("Trusted contact") {
                TextField("Name (optional)", text: $contactName)
                    .textContentType(.name)
                TextField("Phone number", text: $contactNumber)
                    .textContentType(.telephoneNumber)
                    .keyboardType(.phonePad)
            }

            Section {
                Button {
                    sendAlert()
                } label: {
                    HStack {
                        if isLocating { ProgressView() }
                        Label(isLocating ? "Getting location…" : "Send Theft Alert",
                              systemImage: "exclamationmark.triangle.fill")
                    }
                }
                .disabled(isLocating || contactNumber.trimmingCharacters(in: .whitespaces).isEmpty)
                .tint(.red)

                if let statusMessage {
                    Text(statusMessage)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                if !alertText.isEmpty, !MFMessageComposeViewController.canSendText() {
                    ShareLink(item: alertText) {
                        Label("Share alert instead", systemImage: "square.and.arrow.up")
                    }
                }
            } footer: {
                Text("This gets a fresh location fix (or your last saved one) and opens a message to your contact with a map link. iOS requires you to tap Send yourself; apps can't send texts silently.")
            }

            Section("Want truly live sharing?") {
                InfoBox(
                    title: "Use Apple's own feature",
                    text: "For a continuously updating location, open Messages, tap your contact, tap their name, then Share > Share My Location > Share Indefinitely. Or use Find My > People. A third-party app can't keep a live location streaming to someone without its own server.",
                    systemImage: "location.fill"
                )
            }
        }
        .navigationTitle("Theft Alert")
        .sheet(isPresented: $showCompose) {
            MessageComposeView(
                recipients: [contactNumber],
                body: alertText,
                onFinish: { showCompose = false }
            )
            .ignoresSafeArea()
        }
    }

    private func sendAlert() {
        Task {
            isLocating = true
            statusMessage = nil
            let location = await store.currentLocation()
            isLocating = false

            guard let location else {
                statusMessage = "No location available. Check Location permission in the Last-known location screen."
                return
            }

            let who = contactName.isEmpty ? "" : "\(contactName), "
            alertText = """
            \(who)THEFT ALERT: my iPhone may be lost or stolen. \
            Location at \(location.timeText) (\(location.accuracyText)): \(location.webMapsURL.absoluteString)
            """

            if MFMessageComposeViewController.canSendText() {
                showCompose = true
            } else {
                statusMessage = "This device can't send texts from the app. Use “Share alert instead”."
            }
        }
    }
}
