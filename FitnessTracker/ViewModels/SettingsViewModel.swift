import Foundation
import Observation
import SwiftData

@MainActor
@Observable
final class SettingsViewModel {
    private let backupExportService: BackupExportService

    var lastBackup: BackupExportResult?
    var errorMessage: String?
    var isPreparingBackup = false

    init(modelContext: ModelContext) {
        self.backupExportService = BackupExportService(modelContext: modelContext)
    }

    func prepareBackup() {
        guard !isPreparingBackup else { return }

        isPreparingBackup = true
        defer { isPreparingBackup = false }

        do {
            lastBackup = try backupExportService.prepareBackup()
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    var backupStatusTitle: String {
        Strings.Settings.backupReadyTitle
    }

    var backupCountsLine: String? {
        guard let lastBackup else { return nil }
        return Strings.Settings.backupCounts(
            workouts: lastBackup.workoutCount,
            templates: lastBackup.templateCount
        )
    }

    var backupExerciseLine: String? {
        guard let lastBackup else { return nil }
        return Strings.Settings.backupExerciseCounts(
            workoutExercises: lastBackup.workoutExerciseCount,
            templateExercises: lastBackup.templateExerciseCount
        )
    }

    var backupFileLine: String? {
        guard let lastBackup else { return nil }
        let sizeText = ByteCountFormatter.string(fromByteCount: Int64(lastBackup.fileSizeBytes), countStyle: .file)
        return Strings.Settings.backupFileSummary(sizeText)
    }
}
