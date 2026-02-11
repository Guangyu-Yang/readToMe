import SwiftUI

struct ToolbarView: View {
    @Environment(AppViewModel.self) private var viewModel
    @FocusState.Binding var isURLFieldFocused: Bool
    @State private var urlText = ""

    var body: some View {
        @Bindable var vm = viewModel

        HStack(spacing: 8) {
            TextField("Enter URL...", text: $urlText)
                .textFieldStyle(.roundedBorder)
                .focused($isURLFieldFocused)
                .onSubmit { fetchURL() }
                .disabled(viewModel.isFetching)

            Button("Fetch") { fetchURL() }
                .disabled(viewModel.isFetching || urlText.trimmingCharacters(in: .whitespaces).isEmpty)

            Button("Open File") { viewModel.openFilePanel() }
                .disabled(viewModel.isFetching)

            Picker("Voice", selection: $vm.selectedVoice) {
                ForEach(ttsVoices, id: \.self) { voice in
                    Text(voice.capitalized).tag(voice)
                }
            }
            .frame(width: 120)

            Button {
                viewModel.showSettings = true
            } label: {
                Image(systemName: "gearshape")
            }
            .help("Settings")

            Toggle(isOn: $vm.isHistoryVisible) {
                Image(systemName: "clock")
            }
            .toggleStyle(.button)
            .help("Toggle History")
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
    }

    private func fetchURL() {
        let url = urlText.trimmingCharacters(in: .whitespaces)
        guard !url.isEmpty else { return }
        viewModel.fetchURL(url)
    }

}
