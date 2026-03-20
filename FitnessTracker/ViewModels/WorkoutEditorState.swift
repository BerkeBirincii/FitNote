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
    var supportingDataErrorMessage: String?
    var isBusy = false
    private var blurredNumericFields: [UUID: Set<ExerciseNumericField>] = [:]
    private var hasAttemptedSubmit = false
    private var visibleWeightErrorIDs: Set<UUID> = []
    private var visibleSetsErrorIDs: Set<UUID> = []
    private var visibleRepsErrorIDs: Set<UUID> = []
    private(set) var firstInvalidExerciseID: UUID?
    private var shakingWeightExerciseID: UUID?
    private var shakingSetsExerciseID: UUID?
    private var shakingRepsExerciseID: UUID?
    private(set) var weightValidationRevision = 0
    private(set) var setsValidationRevision = 0
    private(set) var repsValidationRevision = 0
    private(set) var weightShakeRevision = 0
    private(set) var setsShakeRevision = 0
    private(set) var repsShakeRevision = 0

    init(modelContext: ModelContext, draft: WorkoutDraft, excludedWorkoutID: UUID? = nil) {
        self.workoutStore = WorkoutStore(modelContext: modelContext)
        self.templateService = TemplatePersistenceService(modelContext: modelContext)
        self.draft = draft
        self.excludedWorkoutID = excludedWorkoutID
        normalizeOrders()
        do {
            try refreshSupportingData()
        } catch {
            suggestionPool = Array(Set(ExerciseNormalizer.canonicalExercises)).sorted()
        }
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

        return draft.exercises.allSatisfy { exercise in
            let validation = rawValidation(for: exercise)
            return validation.exerciseName == nil &&
                validation.weight == nil &&
                validation.sets == nil &&
                validation.reps == nil
        }
    }

    func refreshSupportingData() throws {
        do {
            let names = Set(
                ExerciseNormalizer.canonicalExercises +
                (try workoutStore.allStoredExerciseNames()) +
                (try templateService.allTemplateExerciseNames())
            )
            suggestionPool = Array(names).sorted()
            supportingDataErrorMessage = nil
        } catch {
            supportingDataErrorMessage = error.localizedDescription
            throw error
        }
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

    func weightValue(at index: Int) -> Double {
        guard draft.exercises.indices.contains(index) else { return 0 }
        return FormatHelpers.parseWeight(draft.exercises[index].weightText) ?? 0
    }

    func updateWeight(at index: Int, value: Double) {
        guard draft.exercises.indices.contains(index) else { return }

        let normalizedValue = value > 0 ? FormatHelpers.decimalString(value) : "0"
        draft.exercises[index].weightText = normalizedValue

        let exerciseID = draft.exercises[index].id
        if ExerciseInputValidation.weightError(for: normalizedValue) == nil {
            visibleWeightErrorIDs.remove(exerciseID)
        }
    }

    func updateSets(at index: Int, value: String) {
        guard draft.exercises.indices.contains(index) else { return }
        let sanitized = value.filter(\.isNumber)
        draft.exercises[index].setsText = sanitized

        let exerciseID = draft.exercises[index].id
        if let sets = FormatHelpers.parsePositiveInt(sanitized), sets > 0 {
            visibleSetsErrorIDs.remove(exerciseID)
        }
    }

    func updateReps(at index: Int, value: String) {
        guard draft.exercises.indices.contains(index) else { return }
        let sanitized = value.filter(\.isNumber)
        draft.exercises[index].repsText = sanitized

        let exerciseID = draft.exercises[index].id
        if let reps = FormatHelpers.parsePositiveInt(sanitized), reps > 0 {
            visibleRepsErrorIDs.remove(exerciseID)
        }
    }

    func markNumericFieldBlurred(at index: Int, field: ExerciseNumericField) {
        guard draft.exercises.indices.contains(index) else { return }
        let exerciseID = draft.exercises[index].id
        blurredNumericFields[exerciseID, default: []].insert(field)
    }

    func prepareForSubmit() -> Bool {
        hasAttemptedSubmit = true
        visibleWeightErrorIDs = invalidWeightExerciseIDs()
        visibleSetsErrorIDs = invalidSetsExerciseIDs()
        visibleRepsErrorIDs = invalidRepsExerciseIDs()
        firstInvalidExerciseID = firstInvalidExerciseIDForSubmit()
        clearShakeTargets()
        weightValidationRevision += 1
        setsValidationRevision += 1
        repsValidationRevision += 1
        return isValid
    }

    func shouldShowWeightError(at index: Int) -> Bool {
        guard draft.exercises.indices.contains(index) else { return false }
        return visibleWeightErrorIDs.contains(draft.exercises[index].id)
    }

    func shouldShowSetsError(at index: Int) -> Bool {
        guard draft.exercises.indices.contains(index) else { return false }
        return visibleSetsErrorIDs.contains(draft.exercises[index].id)
    }

    func shouldShowRepsError(at index: Int) -> Bool {
        guard draft.exercises.indices.contains(index) else { return false }
        return visibleRepsErrorIDs.contains(draft.exercises[index].id)
    }

    func weightFieldID(at index: Int) -> String {
        guard draft.exercises.indices.contains(index) else { return "missing-weight-field-\(index)" }
        return "\(draft.exercises[index].id.uuidString)-\(weightValidationRevision)"
    }

    func setsFieldID(at index: Int) -> String {
        guard draft.exercises.indices.contains(index) else { return "missing-sets-field-\(index)" }
        return "\(draft.exercises[index].id.uuidString)-sets-\(setsValidationRevision)"
    }

    func repsFieldID(at index: Int) -> String {
        guard draft.exercises.indices.contains(index) else { return "missing-reps-field-\(index)" }
        return "\(draft.exercises[index].id.uuidString)-reps-\(repsValidationRevision)"
    }

    func weightShakeTrigger(at index: Int) -> Int {
        guard draft.exercises.indices.contains(index) else { return 0 }
        return draft.exercises[index].id == shakingWeightExerciseID ? weightShakeRevision : 0
    }

    func setsShakeTrigger(at index: Int) -> Int {
        guard draft.exercises.indices.contains(index) else { return 0 }
        return draft.exercises[index].id == shakingSetsExerciseID ? setsShakeRevision : 0
    }

    func repsShakeTrigger(at index: Int) -> Int {
        guard draft.exercises.indices.contains(index) else { return 0 }
        return draft.exercises[index].id == shakingRepsExerciseID ? repsShakeRevision : 0
    }

    func triggerShake(for exerciseID: UUID) {
        guard let exercise = draft.exercises.first(where: { $0.id == exerciseID }) else { return }
        clearShakeTargets()

        let validation = rawValidation(for: exercise)
        if validation.weight != nil {
            shakingWeightExerciseID = exerciseID
            weightShakeRevision += 1
        }
        if validation.sets != nil {
            shakingSetsExerciseID = exerciseID
            setsShakeRevision += 1
        }
        if validation.reps != nil {
            shakingRepsExerciseID = exerciseID
            repsShakeRevision += 1
        }
    }

    func exerciseValidation(at index: Int) -> ExerciseFieldValidation {
        guard draft.exercises.indices.contains(index) else { return ExerciseFieldValidation() }
        let exercise = draft.exercises[index]
        let validation = rawValidation(for: exercise)

        return ExerciseFieldValidation(
            exerciseName: validation.exerciseName,
            weight: shouldShowNumericValidation(for: exercise.id, field: .weight) ? validation.weight : nil,
            sets: shouldShowNumericValidation(for: exercise.id, field: .sets) ? validation.sets : nil,
            reps: shouldShowNumericValidation(for: exercise.id, field: .reps) ? validation.reps : nil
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
        guard isValid else {
            hasAttemptedSubmit = true
            return nil
        }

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
        cleanupBlurredFields()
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

    private func rawValidation(for exercise: ExerciseDraft) -> ExerciseFieldValidation {
        let normalizedName = ExerciseNormalizer.normalize(exercise.exerciseName)

        return ExerciseFieldValidation(
            exerciseName: normalizedName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? Strings.Validation.exerciseNameRequired : nil,
            weight: ExerciseInputValidation.weightError(for: exercise.weightText),
            sets: ExerciseInputValidation.setsError(for: exercise.setsText),
            reps: ExerciseInputValidation.repsError(for: exercise.repsText)
        )
    }

    private func shouldShowNumericValidation(for exerciseID: UUID, field: ExerciseNumericField) -> Bool {
        hasAttemptedSubmit || blurredNumericFields[exerciseID]?.contains(field) == true
    }

    private func cleanupBlurredFields() {
        let validIDs = Set(draft.exercises.map(\.id))
        blurredNumericFields = blurredNumericFields.filter { validIDs.contains($0.key) }
        visibleWeightErrorIDs = visibleWeightErrorIDs.filter { validIDs.contains($0) }
        visibleSetsErrorIDs = visibleSetsErrorIDs.filter { validIDs.contains($0) }
        visibleRepsErrorIDs = visibleRepsErrorIDs.filter { validIDs.contains($0) }
        if let firstInvalidExerciseID, !validIDs.contains(firstInvalidExerciseID) {
            self.firstInvalidExerciseID = nil
        }
        if let shakingWeightExerciseID, !validIDs.contains(shakingWeightExerciseID) {
            self.shakingWeightExerciseID = nil
        }
        if let shakingSetsExerciseID, !validIDs.contains(shakingSetsExerciseID) {
            self.shakingSetsExerciseID = nil
        }
        if let shakingRepsExerciseID, !validIDs.contains(shakingRepsExerciseID) {
            self.shakingRepsExerciseID = nil
        }
    }

    private func invalidWeightExerciseIDs() -> Set<UUID> {
        Set(
            draft.exercises.compactMap { exercise in
                guard isWeightInvalidForSubmit(exercise) else { return nil }
                return exercise.id
            }
        )
    }

    private func invalidSetsExerciseIDs() -> Set<UUID> {
        Set(
            draft.exercises.compactMap { exercise in
                guard isSetsInvalidForSubmit(exercise) else { return nil }
                return exercise.id
            }
        )
    }

    private func invalidRepsExerciseIDs() -> Set<UUID> {
        Set(
            draft.exercises.compactMap { exercise in
                guard isRepsInvalidForSubmit(exercise) else { return nil }
                return exercise.id
            }
        )
    }

    private func firstInvalidExerciseIDForSubmit() -> UUID? {
        draft.exercises.first { exercise in
            let validation = rawValidation(for: exercise)
            return validation.exerciseName != nil ||
                validation.weight != nil ||
                validation.sets != nil ||
                validation.reps != nil
        }?.id
    }

    private func clearShakeTargets() {
        shakingWeightExerciseID = nil
        shakingSetsExerciseID = nil
        shakingRepsExerciseID = nil
    }

    private func isWeightInvalidForSubmit(_ exercise: ExerciseDraft) -> Bool {
        guard let weight = FormatHelpers.parseWeight(exercise.weightText) else { return true }
        return weight <= 0
    }

    private func isSetsInvalidForSubmit(_ exercise: ExerciseDraft) -> Bool {
        guard let sets = FormatHelpers.parsePositiveInt(exercise.setsText) else { return true }
        return sets <= 0
    }

    private func isRepsInvalidForSubmit(_ exercise: ExerciseDraft) -> Bool {
        guard let reps = FormatHelpers.parsePositiveInt(exercise.repsText) else { return true }
        return reps <= 0
    }
}

private extension Array where Element: Hashable {
    func uniqued() -> [Element] {
        var seen = Set<Element>()
        return filter { seen.insert($0).inserted }
    }
}
