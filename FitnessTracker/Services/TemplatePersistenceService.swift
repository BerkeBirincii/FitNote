import Foundation
import SwiftData

@MainActor
struct TemplatePersistenceService {
    let modelContext: ModelContext

    func seedTemplatesIfNeeded() throws {
        for type in WorkoutType.allCases {
            let template = try ensureSingleTemplate(for: type)
            if template.exercises.isEmpty {
                replaceExercises(in: template, with: normalizedTemplateDrafts(for: type, drafts: []))
            }
        }
        try modelContext.save()
    }

    func quickAddDrafts(for type: WorkoutType) throws -> [ExerciseDraft] {
        let template = try hydratedTemplate(for: type)
        let usesSavedTemplateValues = template.updatedAt != template.createdAt

        return template.orderedExercises.enumerated().map { index, exercise in
            ExerciseDraft(
                exerciseName: ExerciseNormalizer.displayName(for: exercise.exerciseName),
                weightText: usesSavedTemplateValues ? FormatHelpers.decimalString(exercise.defaultWeightKg) : "",
                setsText: usesSavedTemplateValues ? "\(exercise.defaultSets)" : "",
                repsText: usesSavedTemplateValues ? "\(exercise.defaultReps)" : "",
                order: index
            )
        }
    }

    func templateDrafts(for type: WorkoutType) throws -> [TemplateExerciseDraft] {
        let template = try hydratedTemplate(for: type)

        return template.orderedExercises.map {
            TemplateExerciseDraft(
                id: $0.id,
                exerciseName: ExerciseNormalizer.displayName(for: $0.exerciseName),
                weightText: FormatHelpers.decimalString($0.defaultWeightKg),
                setsText: "\($0.defaultSets)",
                repsText: "\($0.defaultReps)",
                order: $0.order
            )
        }
    }

    private func hydratedTemplate(for type: WorkoutType) throws -> WorkoutTemplate {
        let template = try ensureSingleTemplate(for: type)
        if template.exercises.isEmpty {
            replaceExercises(in: template, with: normalizedTemplateDrafts(for: type, drafts: []))
            try modelContext.save()
        }
        return template
    }

    func saveTemplate(type: WorkoutType, drafts: [TemplateExerciseDraft]) throws {
        let template = try ensureSingleTemplate(for: type)
        template.updatedAt = .now
        template.workoutType = type.rawValue
        replaceExercises(in: template, with: normalizedTemplateDrafts(for: type, drafts: drafts))
        try modelContext.save()
    }

    func resetTemplate(for type: WorkoutType) throws {
        try saveTemplate(type: type, drafts: DefaultExerciseProvider.templateDrafts(for: type))
    }

    func allTemplateExerciseNames() throws -> [String] {
        let templates = try modelContext.fetch(FetchDescriptor<WorkoutTemplate>())
        let names = templates.flatMap { $0.orderedExercises.map(\.exerciseName) }
        return Array(Set(names)).sorted()
    }

    private func ensureSingleTemplate(for type: WorkoutType) throws -> WorkoutTemplate {
        let typeRawValue = type.rawValue
        let templates = try modelContext.fetch(FetchDescriptor<WorkoutTemplate>())
            .filter { $0.workoutType == typeRawValue }
            .sorted { lhs, rhs in
                lhs.updatedAt > rhs.updatedAt
            }

        if let first = templates.first {
            if templates.count > 1 {
                for duplicate in templates.dropFirst() {
                    modelContext.delete(duplicate)
                }
                try modelContext.save()
            }
            return first
        }

        let template = WorkoutTemplate(workoutType: typeRawValue)
        modelContext.insert(template)
        return template
    }

    private func normalizedTemplateDrafts(for type: WorkoutType, drafts: [TemplateExerciseDraft]) -> [TemplateExerciseDraft] {
        let sourceDrafts = drafts.isEmpty ? DefaultExerciseProvider.templateDrafts(for: type) : drafts

        let normalized = sourceDrafts.enumerated().compactMap { index, draft -> TemplateExerciseDraft? in
            let normalizedName = ExerciseNormalizer.normalize(draft.exerciseName)
            guard !normalizedName.isEmpty else { return nil }

            let weight = max(0, FormatHelpers.parseWeight(draft.weightText) ?? 0)
            let sets = max(1, FormatHelpers.parsePositiveInt(draft.setsText) ?? 3)
            let reps = max(1, FormatHelpers.parsePositiveInt(draft.repsText) ?? 8)

            return TemplateExerciseDraft(
                id: draft.id,
                exerciseName: normalizedName,
                weightText: FormatHelpers.decimalString(weight),
                setsText: "\(sets)",
                repsText: "\(reps)",
                order: index
            )
        }

        if normalized.isEmpty {
            return DefaultExerciseProvider.templateDrafts(for: type).enumerated().map { index, draft in
                TemplateExerciseDraft(
                    id: draft.id,
                    exerciseName: ExerciseNormalizer.normalize(draft.exerciseName),
                    weightText: draft.weightText,
                    setsText: draft.setsText,
                    repsText: draft.repsText,
                    order: index
                )
            }
        }

        return normalized.enumerated().map { index, draft in
            TemplateExerciseDraft(
                id: draft.id,
                exerciseName: draft.exerciseName,
                weightText: draft.weightText,
                setsText: draft.setsText,
                repsText: draft.repsText,
                order: index
            )
        }
    }

    private func replaceExercises(in template: WorkoutTemplate, with drafts: [TemplateExerciseDraft]) {
        let oldExercises = template.exercises
        template.exercises.removeAll()
        for entry in oldExercises {
            modelContext.delete(entry)
        }

        template.exercises = drafts.enumerated().map { index, draft in
            TemplateExerciseEntry(
                id: draft.id,
                exerciseName: draft.exerciseName,
                defaultWeightKg: FormatHelpers.parseWeight(draft.weightText) ?? 0,
                defaultSets: FormatHelpers.parsePositiveInt(draft.setsText) ?? 3,
                defaultReps: FormatHelpers.parsePositiveInt(draft.repsText) ?? 8,
                order: index,
                template: template
            )
        }
    }
}
