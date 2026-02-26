import SwiftUI
import Shared

struct iOSSettingsView: View {
    @ObservedObject var settings: AppSettings
    @Environment(\.dismiss) private var dismiss
    @State private var apiKeyInput = ""
    @State private var showSaved = false

    var body: some View {
        NavigationStack {
            Form {
                Section("OpenAI API Key") {
                    SecureField("sk-...", text: $apiKeyInput)

                    Button("Save") {
                        settings.apiKey = apiKeyInput
                        showSaved = true
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            showSaved = false
                        }
                    }
                    .tint(.orange)

                    if showSaved {
                        Text("Saved!")
                            .foregroundColor(.green)
                    }
                }

                Section("Keyboard Extension") {
                    Text("To use HandyTranslate as a keyboard:")
                    Text("1. Go to Settings → General → Keyboard → Keyboards")
                        .font(.caption)
                    Text("2. Add New Keyboard → HandyTranslate")
                        .font(.caption)
                    Text("3. Enable \"Allow Full Access\" for network")
                        .font(.caption)
                }

                Section("About") {
                    Text("HandyTranslate translates between Turkish and English automatically.")
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("Settings")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .onAppear {
            apiKeyInput = settings.apiKey
        }
    }
}
