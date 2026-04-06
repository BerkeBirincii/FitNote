import Observation
import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var viewModel: SettingsViewModel

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(Strings.Settings.backupTitle)
                            .font(.headline)

                        Text(Strings.Settings.backupMessage)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 4)

                    Button {
                        viewModel.prepareBackup()
                    } label: {
                        Label(
                            viewModel.isPreparingBackup ? Strings.Settings.preparingBackup : Strings.Settings.prepareBackup,
                            systemImage: "square.and.arrow.up"
                        )
                    }
                    .accessibilityIdentifier("settings.prepareBackup")
                    .disabled(viewModel.isPreparingBackup)

                    if let backup = viewModel.lastBackup {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(viewModel.backupStatusTitle)
                                .font(.headline)

                            if let backupCountsLine = viewModel.backupCountsLine {
                                Text(backupCountsLine)
                            }

                            if let backupExerciseLine = viewModel.backupExerciseLine {
                                Text(backupExerciseLine)
                            }

                            if let backupFileLine = viewModel.backupFileLine {
                                Text(backupFileLine)
                            }

                            Text(DateHelpers.shortDate(backup.generatedAt))
                                .font(.caption)
                                .foregroundStyle(.secondary)

                            ShareLink(
                                item: backup.fileURL,
                                preview: SharePreview(backup.fileURL.lastPathComponent)
                            ) {
                                Label(Strings.Settings.shareBackup, systemImage: "square.and.arrow.up.fill")
                            }
                            .accessibilityIdentifier("settings.shareBackup")
                        }
                        .padding(.vertical, 4)
                        .accessibilityIdentifier("settings.backupReady")
                    }
                }
            }
            .navigationTitle(Strings.Settings.title)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(Strings.General.done) {
                        dismiss()
                    }
                }
            }
            .alert(
                Strings.General.errorTitle,
                isPresented: Binding(
                    get: { viewModel.errorMessage != nil },
                    set: { if !$0 { viewModel.errorMessage = nil } }
                ),
                actions: {
                    Button(Strings.General.done) {
                        viewModel.errorMessage = nil
                    }
                },
                message: {
                    Text(viewModel.errorMessage ?? "")
                }
            )
        }
    }
}

#Preview {
    SettingsView(viewModel: SettingsViewModel(modelContext: PreviewData.previewContainer.mainContext))
}
