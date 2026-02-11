import SwiftUI

struct HistoryPanel: View {
    @Environment(AppViewModel.self) private var viewModel

    var body: some View {
        VStack(spacing: 0) {
            List(viewModel.historyStore.entries) { entry in
                Button {
                    viewModel.selectHistoryEntry(entry)
                } label: {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(entry.title)
                            .font(.body)
                            .lineLimit(2)
                        Text(String(entry.date.prefix(10)))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .listStyle(.sidebar)

            Divider()

            Button("Clear History") {
                viewModel.clearHistory()
            }
            .padding(8)
        }
        .frame(minWidth: 200, idealWidth: 250)
    }
}
