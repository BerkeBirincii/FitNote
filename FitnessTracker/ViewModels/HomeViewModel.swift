import Foundation
import Observation
import SwiftData

@MainActor
@Observable
final class HomeViewModel {
    private let templateService: TemplatePersistenceService
    private let workoutStore: WorkoutStore

    var displayedMonth: Date
    var allWorkouts: [Workout] = []
    var recentWorkouts: [Workout] = []
    var selectedCreationDate: Date?
    var selectedWorkout: Workout?
    var isCreationPresented = false
    var isTemplateManagerPresented = false
    var errorMessage: String?

    init(modelContext: ModelContext) {
        self.displayedMonth = DateHelpers.monthStart(for: Date())
        self.templateService = TemplatePersistenceService(modelContext: modelContext)
        self.workoutStore = WorkoutStore(modelContext: modelContext)
    }

    var calendarDays: [CalendarDayState] {
        let workoutDates = Set(allWorkouts.map(\.date))
        return DateHelpers.monthDays(for: displayedMonth, workoutDates: workoutDates)
    }

    var monthTitle: String {
        DateHelpers.monthTitle(for: displayedMonth)
    }

    func bootstrap() async {
        do {
            try templateService.seedTemplatesIfNeeded()
            try await refresh()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func refresh() async throws {
        allWorkouts = try workoutStore.fetchAllWorkouts()
        recentWorkouts = try workoutStore.fetchRecentWorkouts(limit: 5)
    }

    func previousMonth() {
        displayedMonth = DateHelpers.monthDate(byAdding: -1, to: displayedMonth)
    }

    func nextMonth() {
        displayedMonth = DateHelpers.monthDate(byAdding: 1, to: displayedMonth)
    }

    func tapDay(_ day: CalendarDayState) {
        guard let date = day.date, !day.isFuture else { return }
        if let workout = allWorkouts.first(where: { $0.date == date }) {
            selectedCreationDate = nil
            isCreationPresented = false
            selectedWorkout = workout
        } else {
            selectedCreationDate = date
            isCreationPresented = true
        }
    }

    func tapFAB() {
        let today = DateHelpers.startOfDay(Date())
        if let workout = allWorkouts.first(where: { $0.date == today }) {
            selectedCreationDate = nil
            isCreationPresented = false
            selectedWorkout = workout
        } else {
            selectedCreationDate = today
            isCreationPresented = true
        }
    }

    func handleDeletedWorkout(id: UUID) {
        allWorkouts.removeAll { $0.id == id }
        recentWorkouts.removeAll { $0.id == id }

        if selectedWorkout?.id == id {
            selectedWorkout = nil
        }
    }
}
