import SwiftUI

struct MainView: View {
    @Environment(AppViewModel.self) private var viewModel
    @FocusState private var isURLFieldFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            ToolbarView(isURLFieldFocused: $isURLFieldFocused)

            Divider()

            ZStack(alignment: .bottom) {
                HSplitView {
                    ContentWebView(html: viewModel.currentContent?.htmlContent)
                        .frame(minWidth: 400)

                    if viewModel.isHistoryVisible {
                        HistoryPanel()
                    }
                }
                .overlay {
                    if viewModel.isGeneratingSpeech {
                        VStack(spacing: 12) {
                            ProgressView()
                                .scaleEffect(1.5)
                            Text("Generating speech...")
                                .font(.headline)
                                .foregroundStyle(.secondary)
                        }
                        .padding(24)
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
                    }
                }

                HStack(spacing: 16) {
                    Button {
                        viewModel.togglePlayPause()
                    } label: {
                        Image(systemName: viewModel.audioPlayer.state == .playing ? "pause.fill" : "play.fill")
                            .font(.title2)
                    }
                    .help(viewModel.audioPlayer.state == .playing ? "Pause" : "Play")

                    Button {
                        viewModel.resetPlayback()
                    } label: {
                        Image(systemName: "stop.fill")
                            .font(.title2)
                    }
                    .help("Stop")
                }
                .buttonStyle(.borderless)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(.regularMaterial, in: Capsule())
                .padding(.bottom, 16)
            }

            Divider()

            HStack {
                Text(viewModel.statusMessage)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
        }
        .frame(minWidth: 800, minHeight: 500)
        .sheet(isPresented: Bindable(viewModel).showSettings) {
            SettingsView()
                .environment(viewModel)
        }
        .alert("Error", isPresented: Bindable(viewModel).showError) {
            Button("OK") { viewModel.showError = false }
        } message: {
            Text(viewModel.errorMessage)
        }
        .background {
            // Keyboard shortcuts via hidden buttons
            Group {
                Button("") {
                    isURLFieldFocused = true
                }
                .keyboardShortcut("l", modifiers: .command)
                .hidden()

                Button("") {
                    viewModel.isHistoryVisible.toggle()
                }
                .keyboardShortcut("h", modifiers: .command)
                .hidden()

                Button("") {
                    viewModel.openFilePanel()
                }
                .keyboardShortcut("o", modifiers: .command)
                .hidden()
            }
        }
        .onAppear {
            NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
                if event.keyCode == 49 && !isURLFieldFocused { // Space key
                    viewModel.togglePlayPause()
                    return nil
                }
                return event
            }
        }
    }

}
