import SwiftUI
import Shared

struct ContentView: View {
    @ObservedObject var settings: AppSettings
    @State private var apiKeyInput = ""
    @State private var showSaved = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                // Status
                VStack(spacing: 8) {
                    Image(systemName: settings.hasApiKey ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                        .font(.system(size: 48))
                        .foregroundColor(settings.hasApiKey ? .green : .orange)

                    Text(settings.hasApiKey ? "Ready to translate!" : "API key required")
                        .font(.title3)
                        .fontWeight(.medium)
                }
                .padding(.top, 20)

                // API Key
                VStack(alignment: .leading, spacing: 8) {
                    Text("OpenAI API Key")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    SecureField("sk-...", text: $apiKeyInput)
                        .textFieldStyle(.roundedBorder)

                    Button {
                        settings.apiKey = apiKeyInput
                        showSaved = true
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            showSaved = false
                        }
                    } label: {
                        HStack {
                            Text(showSaved ? "Saved!" : "Save API Key")
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(showSaved ? .green : .orange)
                }
                .padding(.horizontal)

                // Setup instructions
                VStack(alignment: .leading, spacing: 12) {
                    Text("Setup Keyboard")
                        .font(.headline)

                    VStack(alignment: .leading, spacing: 8) {
                        Label("Settings → General → Keyboard → Keyboards", systemImage: "1.circle.fill")
                        Label("Add New Keyboard → HandyTranslate", systemImage: "2.circle.fill")
                        Label("Enable \"Allow Full Access\"", systemImage: "3.circle.fill")
                    }
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                    Button("Open Keyboard Settings") {
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            UIApplication.shared.open(url)
                        }
                    }
                    .font(.subheadline)
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
                .padding(.horizontal)

                // Usage info
                Text("Type in any app, switch to HandyTranslate keyboard, tap **Translate**")
                    .font(.footnote)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                Spacer()
            }
            .navigationTitle("HandyTranslate")
        }
        .onAppear {
            apiKeyInput = settings.apiKey
        }
    }
}
