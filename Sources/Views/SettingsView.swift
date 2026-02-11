import SwiftUI

struct SettingsView: View {
    @Environment(AppViewModel.self) private var viewModel
    @Environment(\.dismiss) private var dismiss
    @State private var apiKeyText = ""
    @State private var isAPIKeyVisible = false

    var body: some View {
        VStack(spacing: 16) {
            Text("Settings")
                .font(.headline)

            VStack(alignment: .leading, spacing: 4) {
                Text("OpenAI API Key")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                HStack(spacing: 4) {
                    ZStack {
                        SecureField("sk-...", text: $apiKeyText)
                            .opacity(isAPIKeyVisible ? 0 : 1)
                        TextField("sk-...", text: $apiKeyText)
                            .opacity(isAPIKeyVisible ? 1 : 0)
                    }
                    .textFieldStyle(.roundedBorder)
                    Button {
                        isAPIKeyVisible.toggle()
                    } label: {
                        Image(systemName: isAPIKeyVisible ? "eye.slash" : "eye")
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.borderless)
                    .help(isAPIKeyVisible ? "Hide API Key" : "Show API Key")
                }
                .frame(width: 360)
                Text("Stored locally. Falls back to OPENAI_API_KEY env var if empty.")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }

            HStack {
                Button("Cancel") { dismiss() }
                    .keyboardShortcut(.cancelAction)
                Button("Save") {
                    viewModel.storedAPIKey = apiKeyText
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding(24)
        .onAppear {
            apiKeyText = viewModel.storedAPIKey
        }
    }
}
