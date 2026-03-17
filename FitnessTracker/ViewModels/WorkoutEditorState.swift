import Foundation
import Observation
import SwiftData

@MainActor
@Observable
final class WorkoutEditorState {
    private let workoutStore: WorkoutStore
    private let templateService: TemplatePersistenceService

    var draft: WorkoutDraft
    var excludedWorkoutID: UUID?
    var suggestionPool: [String] = []
    var errorMessage: String?
    var isBusy = false

    init(modelContext: ModelContext, draft: WorkoutDraft, excludedWorkoutID: UUID? = nil) {
        self.workoutStore = WorkoutStore(modelContext: modelContext)
        self.templateService = TemplatePersistenceService(modelContext: modelContext)
        self.draft = draft
        self.excludedWorkoutID = excludedWorkoutID
        normalizeOrders()
        try? refreshSupportingData()
    }

    var dateRange: ClosedRange<Date> {
        Date.distantPast ... DateHelpers.startOfDay(Date())
    }

    var dateValidationMessage: String? {
        let normalized = DateHelpers.startOfDay(draft.date)
        if DateHelpers.isFuture(normalized) {
            return Strings.Validation.futureDate
        }
        let exists = (try? workoutStore.workoutExists(on: normalized, excluding: excludedWorkoutID)) ?? false
        return exists ? Strings.Validation.duplicateWorkoutDate : nil
    }

    var workoutValidationMessage: String? {
        draft.exercises.isEmpty ? Strings.Validation.atLeastOneExercise : nil
    }

    var isValid: Bool {
        if dateValidationMessage != nil || workoutValidationMessage != nil {
            return false
        }

        return draft.exercises.indices.allSatisfy { index in
            let validation = exerciseValidation(at: index)
            return validation.exerciseName == nil &&
                validation.weight == nil &&
                validation.sets == nil &&
                validation.reps == nil
        }
    }

    func refreshSupportingData() throws {
        let names = Set(
            ExerciseNormalizer.canonicalExercises +
            (try workoutStore.allStoredExerciseNames()) +
            (try templateService.allTemplateExerciseNames())
        )
        suggestionPool = Array(names).sorted()
    }

    func setDate(_ date: Date) {
        draft.date = DateHelpers.startOfDay(date)
    }

    func addExercise() {
        draft.exercises.append(ExerciseDraft(weightText: "0", setsText: "3", repsText: "8", order: draft.exercises.count))
        normalizeOrders()
    }

    func deleteExercises(at offsets: IndexSet) {
        draft.exercises.remove(atOffsets: offsets)
        normalizeOrders()
    }

    func moveExercises(from source: IndexSet, to destination: Int) {
        draft.exercises.move(fromOffsets: source, toOffset: destination)
        normalizeOrders()
    }

    func updateExerciseName(at index: Int, value: String) {
        guard draft.exercises.indices.contains(index) else { return }
        draft.exercises[index].exerciseName = value
    }

    func commitExerciseName(at index: Int) {
        guard draft.exercises.indices.contains(index) else { return }
        draft.exercises[index].exerciseName = ExerciseNormalizer.normalize(draft.exercises[index].exerciseName)
    }

    func updateWeight(at index: Int, value: String) {
        guard draft.exercises.indices.contains(index) else { return }
        draft.exercises[index].weightText = value
    }

    func updateSets(at index: Int, value: String) {
        guard draft.exercises.indices.contains(index) else { return }
        draft.exercises[index].setsText = value.filter(\.isNumber)
    }

    func updateReps(at index: Int, value: String) {
        guard draft.exercises.indices.contains(index) else { return }
        draft.exercises[index].repsText = value.filter(\.isNumber)
    }

    func exerciseValidation(at index: Int) -> ExerciseFieldValidation {
        guard draft.exercises.indices.contains(index) else { return ExerciseFieldValidation() }
        let exercise = draft.exercises[index]
        let normalizedName = ExerciseNormalizer.normalize(exercise.exerciseName)
        let weight = FormatHelpers.parseWeight(exercise.weightText)
        let sets = FormatHelpers.parsePositiveInt(exercise.setsText)
        let reps = FormatHelpers.parsePositiveInt(exercise.repsText)

        return ExerciseFieldValidation(
            exerciseName: normalizedName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? Strings.Validation.exerciseNameRequired : nil,
            weight: (weight == nil || weight ?? -1 < 0) ? Strings.Validation.weightNonNegative : nil,
            sets: (sets == nil || sets ?? 0 < 1) ? Strings.Validation.setsMinimum : nil,
            reps: (reps == nil || reps ?? 0 < 1) ? Strings.Validation.repsMinimum : nil
        )
    }

    func suggestions(for query: String) -> [String] {
        let normalizedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard normalizedQuery.count >= 2 else { return [] }

        let prefix = suggestionPool.filter { $0.lowercased().hasPrefix(normalizedQuery) }.sorted()
        let contains = suggestionPool.filter {
            !$0.lowercased().hasPrefix(normalizedQuery) && $0.lowercased().contains(normalizedQuery)
        }.sorted()
        let fuzzy = suggestionPool.filter {
            !$0.lowercased().hasPrefix(normalizedQuery) &&
            !$0.lowercased().contains(normalizedQuery) &&
            isFuzzyMatch(query: normalizedQuery, candidate: $0.lowercased())
        }.sorted()

        return Array((prefix + contains + fuzzy).uniqued().prefix(5))
    }

    func normalizedDraft() -> WorkoutDraft? {
        guard isValid else { return nil }

        let normalizedExercises = draft.exercises.enumerated().map { index, exercise in
            ExerciseDraft(
                id: exercise.id,
                exerciseName: ExerciseNormalizer.normalize(exercise.exerciseName),
                weightText: FormatHelpers.decimalString(FormatHelpers.parseWeight(exercise.weightText) ?? 0),
                setsText: "\(FormatHelpers.parsePositiveInt(exercise.setsText) ?? 1)",
                repsText: "\(FormatHelpers.parsePositiveInt(exercise.repsText) ?? 1)",
                order: index
            )
        }

        return WorkoutDraft(date: DateHelpers.startOfDay(draft.date), workoutType: draft.workoutType, exercises: normalizedExercises)
    }

    func previewRows() -> [(id: UUID, text: String)] {
        draft.exercises.enumerated().map { index, exercise in
            let name = ExerciseNormalizer.normalize(exercise.exerciseName)
            let weight = FormatHelpers.parseWeight(exercise.weightText) ?? 0
            let sets = FormatHelpers.parsePositiveInt(exercise.setsText) ?? 1
            let reps = FormatHelpers.parsePositiveInt(exercise.repsText) ?? 1
            return (exercise.id, "\(index + 1). \(name) — \(FormatHelpers.exerciseSummary(sets: sets, reps: reps, weightKg: weight))")
        }
    }

    private func normalizeOrders() {
        for index in draft.exercises.indices {
            draft.exercises[index].order = index
        }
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
}

private extension Array where Element: Hashable {
    func uniqued() -> [Element] {
        var seen = Set<Element>()
        return filter { seen.insert($0).inserted }
    }
}
