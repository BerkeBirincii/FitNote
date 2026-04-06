import Observation
import SwiftUI
import UIKit

struct ExerciseTableView: View {
    @Bindable var editor: WorkoutEditorState
    let actionTitle: String
    let action: () -> Void
    let onClose: (() -> Void)?

    @State private var editMode: EditMode = .inactive
    @State private var isCalendarPresented = false
    @State private var displayedMonth = DateHelpers.monthStart(for: Date())

    private var primaryActionSubtitle: String {
        switch actionTitle {
        case Strings.General.preview:
            "Kaydetmeden önce tüm antrenmanı kontrol et"
        case Strings.General.saveChanges:
            "Yaptığın düzenlemeleri tek adımda uygula"
        default:
            "Bir sonraki adıma geçmeden önce son kontrolü yap"
        }
    }

    var body: some View {
        ScrollViewReader { proxy in
            List {
                Section {
                    VStack(spacing: 12) {
                        WorkoutDateCard(
                            date: editor.draft.date,
                            validationMessage: editor.dateValidationMessage,
                            onChangeDateTapped: {
                                displayedMonth = DateHelpers.monthStart(for: editor.draft.date)
                                isCalendarPresented = true
                            }
                        )

                        WorkoutTypeFocusCard(type: editor.draft.workoutType)
                    }
                    .padding(.vertical, 4)
                }

                if let workoutError = editor.workoutValidationMessage {
                    Section {
                        Text(workoutError)
                            .font(.caption)
                            .foregroundStyle(.red)
                    }
                }

                Section {
                    ForEach(Array(editor.draft.exercises.enumerated()), id: \.element.id) { index, exercise in
                        ExerciseRowView(
                            exerciseID: exercise.id,
                            index: index,
                            exerciseName: exercise.exerciseName,
                            setsText: exercise.setsText,
                            repsText: exercise.repsText,
                            validation: editor.exerciseValidation(at: index),
                            suggestions: editor.suggestions(for: exercise.exerciseName),
                            weight: Binding(
                                get: { editor.weightValue(at: index) },
                                set: { editor.updateWeight(at: index, value: $0) }
                            ),
                            showWeightError: editor.shouldShowWeightError(at: index),
                            showSetsError: editor.shouldShowSetsError(at: index),
                            showRepsError: editor.shouldShowRepsError(at: index),
                            weightShakeTrigger: editor.weightShakeTrigger(at: index),
                            setsShakeTrigger: editor.setsShakeTrigger(at: index),
                            repsShakeTrigger: editor.repsShakeTrigger(at: index),
                            onExerciseNameChanged: { editor.updateExerciseName(at: index, value: $0) },
                            onExerciseNameCommitted: { editor.commitExerciseName(at: index) },
                            onSuggestionSelected: { editor.updateExerciseName(at: index, value: $0) },
                            onSetsChanged: { editor.updateSets(at: index, value: $0) },
                            onRepsChanged: { editor.updateReps(at: index, value: $0) }
                        )
                        .listRowInsets(EdgeInsets(top: 8, leading: 0, bottom: 8, trailing: 0))
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                    }
                    .onDelete(perform: editor.deleteExercises)
                    .onMove(perform: editor.moveExercises)
                }

                Section {
                    VStack(spacing: 12) {
                        EditorActionCard(
                            title: Strings.General.addExercise,
                            subtitle: "Listeye yeni hareket ekle",
                            systemImage: "plus.circle.fill",
                            isPrimary: false,
                            accessibilityIdentifier: "editor.addExercise"
                        ) {
                            editor.addExercise()
                        }

                        EditorActionCard(
                            title: actionTitle,
                            subtitle: primaryActionSubtitle,
                            systemImage: "eye.fill",
                            isPrimary: true,
                            accessibilityIdentifier: "editor.primaryAction"
                        ) {
                            handleSubmit(with: proxy)
                        }
                        .disabled(editor.isBusy)
                    }
                    .listRowInsets(EdgeInsets(top: 8, leading: 0, bottom: 8, trailing: 0))
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .background {
                Color(uiColor: .systemGroupedBackground).ignoresSafeArea()
            }
        }
        .environment(\.editMode, $editMode)
        .sheet(isPresented: $isCalendarPresented) {
            NavigationStack {
                CalendarView(
                    monthTitle: DateHelpers.monthTitle(for: displayedMonth),
                    days: DateHelpers.monthDays(for: displayedMonth, workoutDates: Set<Date>()),
                    onPreviousMonth: {
                        displayedMonth = DateHelpers.monthDate(byAdding: -1, to: displayedMonth)
                    },
                    onNextMonth: {
                        displayedMonth = DateHelpers.monthDate(byAdding: 1, to: displayedMonth)
                    },
                    onDayTapped: { day in
                        guard let selectedDate = day.date else { return }
                        editor.setDate(selectedDate)
                        displayedMonth = DateHelpers.monthStart(for: selectedDate)
                        isCalendarPresented = false
                    }
                )
                .padding(16)
                .accessibilityIdentifier("editor.dateCalendar")
                .navigationTitle(Strings.WorkoutCreation.selectDate)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button(Strings.General.close) {
                            isCalendarPresented = false
                        }
                    }
                }
            }
            .presentationDetents([.large])
        }
        .onAppear {
            displayedMonth = DateHelpers.monthStart(for: editor.draft.date)
        }
        .onChange(of: editor.draft.date) { _, newDate in
            displayedMonth = DateHelpers.monthStart(for: newDate)
        }
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                if let onClose {
                    Button(Strings.General.close, action: onClose)
                        .accessibilityIdentifier("creation.close")
                }

                if !editor.draft.exercises.isEmpty {
                    Button(editMode == .active ? Strings.General.done : Strings.General.reorder) {
                        withAnimation(.easeInOut) {
                            editMode = editMode == .active ? .inactive : .active
                        }
                    }
                }
            }

            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button(Strings.General.done) {
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                }
            }
        }
    }

    private func handleSubmit(with proxy: ScrollViewProxy) {
        let scrollStartDelay = 0.2
        let scrollDuration = 0.4
        let scrollSettleDelay = 0.15

        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)

        guard !editor.prepareForSubmit() else {
            action()
            return
        }

        guard let firstInvalidExerciseID = editor.firstInvalidExerciseID else {
            return
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + scrollStartDelay) {
            withAnimation(.easeInOut(duration: scrollDuration)) {
                proxy.scrollTo(firstInvalidExerciseID, anchor: .top)
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + scrollStartDelay + scrollDuration + scrollSettleDelay) {
            editor.triggerShake(for: firstInvalidExerciseID)
        }
    }
}

private struct WorkoutDateCard: View {
    let date: Date
    let validationMessage: String?
    let onChangeDateTapped: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text(Strings.WorkoutCreation.selectDate)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)

                Text(DateHelpers.shortDate(date))
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .accessibilityIdentifier("editor.dateSummary")
            }

            Button(action: onChangeDateTapped) {
                Label("Tarihi Değiştir", systemImage: "calendar")
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .accessibilityIdentifier("editor.changeDate")

            if let validationMessage {
                Text(validationMessage)
                    .font(.caption)
                    .foregroundStyle(.red)
                    .accessibilityIdentifier("editor.dateError")
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(uiColor: .secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.06), lineWidth: 1)
        }
    }
}

private struct WorkoutTypeFocusCard: View {
    let type: WorkoutType

    var body: some View {
        HStack(alignment: .center, spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Hedef Kas Grubu")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)

                Text(type.rawValue)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(.primary)

                Text(type.illustrationSummary)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)

                Text(type.illustrationTargetLine)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tint)
                    .padding(.top, 4)

                Text(type.illustrationPerspectiveLabel)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 12)

            ZStack {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(Color(uiColor: .systemBackground))

                MuscleIconView(muscles: type.illustrationMuscles, side: type.illustrationSide)
                    .frame(width: 102, height: 172)
                    .padding(10)
                    .accessibilityHidden(true)
            }
            .frame(width: 126, height: 192)
            .overlay {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(Color.primary.opacity(0.05), lineWidth: 1)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(uiColor: .secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.06), lineWidth: 1)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(type.rawValue). \(type.illustrationSummary). \(type.illustrationTargetLine).")
    }
}

private struct EditorActionCard: View {
    let title: String
    let subtitle: String
    let systemImage: String
    let isPrimary: Bool
    let accessibilityIdentifier: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(iconBackground)

                    Image(systemName: systemImage)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(iconForeground)
                }
                .frame(width: 46, height: 46)

                VStack(alignment: .leading, spacing: 4) {
                    Text(isPrimary ? "Sonraki adım" : "Düzenleme")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(kickerForeground)

                    Text(title)
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(textForeground)

                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(subtitleForeground)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 12)

                Image(systemName: "arrow.right")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(chevronForeground)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(cardBackground)
            }
            .overlay {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(cardBorder, lineWidth: 1)

                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(topHighlight, lineWidth: 1)
                    .blur(radius: 0.2)
            }
            .shadow(color: shadowColor, radius: isPrimary ? 16 : 8, y: isPrimary ? 10 : 4)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(accessibilityIdentifier)
    }

    private var cardBackground: AnyShapeStyle {
        if isPrimary {
            return AnyShapeStyle(
                LinearGradient(
                    colors: [
                        Color.accentColor.opacity(0.96),
                        Color.accentColor.opacity(0.82)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
        } else {
            return AnyShapeStyle(Color(uiColor: .systemBackground))
        }
    }

    private var cardBorder: Color {
        isPrimary ? .accentColor.opacity(0.24) : Color.primary.opacity(0.07)
    }

    private var topHighlight: Color {
        isPrimary ? .white.opacity(0.28) : .white.opacity(0.72)
    }

    private var iconBackground: Color {
        isPrimary ? Color.white.opacity(0.18) : .accentColor.opacity(0.10)
    }

    private var iconForeground: Color {
        isPrimary ? .white : .accentColor
    }

    private var kickerForeground: Color {
        isPrimary ? .white.opacity(0.72) : .secondary
    }

    private var textForeground: Color {
        isPrimary ? .white : .primary
    }

    private var subtitleForeground: Color {
        isPrimary ? .white.opacity(0.86) : .secondary
    }

    private var chevronForeground: Color {
        isPrimary ? .white.opacity(0.92) : .secondary
    }

    private var shadowColor: Color {
        isPrimary ? .accentColor.opacity(0.22) : .primary.opacity(0.05)
    }
}
