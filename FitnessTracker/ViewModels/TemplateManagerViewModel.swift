import Foundation
import Observation
import SwiftData

@MainActor
@Observable
final class TemplateEditorViewModel {
    private let templateService: TemplatePersistenceService

    let workoutType: WorkoutType
    var drafts: [TemplateExerciseDraft] = []
    private var initialDrafts: [TemplateExerciseDraft] = []
    var errorMessage: String?
    var toastMessage: String?
    var isLoading = false
    var isSaving = false
    private var blurredNumericFields: [UUID: Set<ExerciseNumericField>] = [:]
    private var hasAttemptedSave = false

    init(modelContext: ModelContext, workoutType: WorkoutType) {
        self.templateService = TemplatePersistenceService(modelContext: modelContext)
        self.workoutType = workoutType
        load()
    }

    func load() {
        isLoading = true
        defer { isLoading = false }
        do {
            drafts = try templateService.templateDrafts(for: workoutType)
            initialDrafts = drafts
            errorMessage = nil
            blurredNumericFields = [:]
            hasAttemptedSave = false
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func addExercise() {
        drafts.append(TemplateExerciseDraft(weightText: "0", setsText: "3", repsText: "8", order: drafts.count))
        normalizeOrders()
    }

    func delete(at offsets: IndexSet) {
        for offset in offsets.sorted(by: >) where drafts.indices.contains(offset) {
            drafts.remove(at: offset)
        }
        normalizeOrders()
    }

    func move(from source: IndexSet, to destination: Int) {
        guard !source.isEmpty else { return }

        let movingDrafts = source.compactMap { drafts.indices.contains($0) ? drafts[$0] : nil }
        var remainingDrafts = drafts.enumerated()
            .filter { !source.contains($0.offset) }
            .map(\.element)
        let destinationOffset = source.filter { $0 < destination }.count
        let adjustedDestination = max(0, min(destination - destinationOffset, remainingDrafts.count))
        remainingDrafts.insert(contentsOf: movingDrafts, at: adjustedDestination)
        drafts = remainingDrafts
        normalizeOrders()
    }

    func updateExerciseName(at index: Int, value: String) {
        guard drafts.indices.contains(index) else { return }
        drafts[index].exerciseName = value
    }

    func commitExerciseName(at index: Int) {
        guard drafts.indices.contains(index) else { return }
        drafts[index].exerciseName = ExerciseNormalizer.normalize(drafts[index].exerciseName)
    }

    func updateWeight(at index: Int, value: String) {
        guard drafts.indices.contains(index) else { return }
        drafts[index].weightText = sanitizeDecimalInput(value)
    }

    func updateSets(at index: Int, value: String) {
        guard drafts.indices.contains(index) else { return }
        drafts[index].setsText = value.filter(\.isNumber)
    }

    func updateReps(at index: Int, value: String) {
        guard drafts.indices.contains(index) else { return }
        drafts[index].repsText = value.filter(\.isNumber)
    }

    func markNumericFieldBlurred(exerciseID: UUID, field: ExerciseNumericField) {
        blurredNumericFields[exerciseID, default: []].insert(field)
    }

    func validation(at index: Int) -> TemplateFieldValidation {
        guard drafts.indices.contains(index) else { return TemplateFieldValidation() }
        let draft = drafts[index]
        let validation = rawValidation(for: draft)

        return TemplateFieldValidation(
            exerciseName: validation.exerciseName,
            weight: shouldShowNumericValidation(for: draft.id, field: .weight) ? validation.weight : nil,
            sets: shouldShowNumericValidation(for: draft.id, field: .sets) ? validation.sets : nil,
            reps: shouldShowNumericValidation(for: draft.id, field: .reps) ? validation.reps : nil
        )
    }

    var isValid: Bool {
        !drafts.isEmpty && drafts.allSatisfy { draft in
            let validation = rawValidation(for: draft)
            return validation.exerciseName == nil &&
                validation.weight == nil &&
                validation.sets == nil &&
                validation.reps == nil
        }
    }

    var hasUnsavedChanges: Bool {
        drafts != initialDrafts
    }

    var canAttemptSave: Bool {
        !drafts.isEmpty && hasUnsavedChanges && !isSaving
    }

    var exerciseCountText: String {
        Strings.Templates.exerciseCount(drafts.count)
    }

    var quickAddInfoText: String {
        Strings.Templates.quickAddUsesCurrentTemplate
    }

    func suggestions(for query: String) -> [String] {
        let normalizedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard normalizedQuery.count >= 2 else { return [] }

        let pool = Array(Set(ExerciseNormalizer.canonicalExercises + drafts.map(\.exerciseName))).sorted()
        let prefixMatches = pool.filter { $0.lowercased().hasPrefix(normalizedQuery) }.sorted()
        let containsMatches = pool.filter {
            !$0.lowercased().hasPrefix(normalizedQuery) && $0.lowercased().contains(normalizedQuery)
        }.sorted()
        let fuzzyMatches = pool.filter {
            !$0.lowercased().hasPrefix(normalizedQuery) &&
            !$0.lowercased().contains(normalizedQuery) &&
            isFuzzyMatch(query: normalizedQuery, candidate: $0.lowercased())
        }.sorted()

        return Array((prefixMatches + containsMatches + fuzzyMatches).uniqued().prefix(5))
    }

    func save() {
        guard canAttemptSave else { return }
        hasAttemptedSave = true
        guard isValid else { return }
        isSaving = true
        defer { isSaving = false }

        do {
            let normalizedDrafts = drafts.enumerated().map { index, draft in
                TemplateExerciseDraft(
                    id: draft.id,
                    exerciseName: ExerciseNormalizer.normalize(draft.exerciseName),
                    weightText: FormatHelpers.decimalString(FormatHelpers.parseWeight(draft.weightText) ?? 0),
                    setsText: "\(FormatHelpers.parsePositiveInt(draft.setsText) ?? 3)",
                    repsText: "\(FormatHelpers.parsePositiveInt(draft.repsText) ?? 8)",
                    order: index
                )
            }
            try templateService.saveTemplate(type: workoutType, drafts: normalizedDrafts)
            toastMessage = Strings.Templates.saveSuccess
            load()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func resetToDefault() {
        do {
            try templateService.resetTemplate(for: workoutType)
            toastMessage = Strings.Templates.resetSuccess
            load()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func normalizeOrders() {
        for index in drafts.indices {
            drafts[index].order = index
        }
        cleanupBlurredFields()
    }

    private func sanitizeDecimalInput(_ input: String) -> String {
        let allowedCharacters = CharacterSet(charactersIn: "0123456789,.")
        let filtered = input.unicodeScalars.filter { allowedCharacters.contains($0) }
        return String(String.UnicodeScalarView(filtered))
    }

    private func isFuzzyMatch(query: String, candidate: String) -> Bool {
        var candidateIndex = candidate.startIndex
        for character in query {
            if let found = candidate[candidateIndex...].firstIndex(of: character) {
                candidateIndex = candidate.index(after: found)
            } else {
                return false
            }
        }
        return true
    }

    private func rawValidation(for draft: TemplateExerciseDraft) -> TemplateFieldValidation {
        TemplateFieldValidation(
            exerciseName: ExerciseNormalizer.normalize(draft.exerciseName).isEmpty ? Strings.Validation.exerciseNameRequired : nil,
            weight: ExerciseInputValidation.weightError(for: draft.weightText),
            sets: ExerciseInputValidation.setsError(for: draft.setsText),
            reps: ExerciseInputValidation.repsError(for: draft.repsText)
        )
    }

    private func shouldShowNumericValidation(for exerciseID: UUID, field: ExerciseNumericField) -> Bool {
        hasAttemptedSave || blurredNumericFields[exerciseID]?.contains(field) == true
    }

    private func cleanupBlurredFields() {
        let validIDs = Set(drafts.map(\.id))
        blurredNumericFields = blurredNumericFields.filter { validIDs.contains($0.key) }
    }
}

private extension Array where Element: Hashable {
    func uniqued() -> [Element] {
        var seen = Set<Element>()
        return filter { seen.insert($0).inserted }
    }
}
