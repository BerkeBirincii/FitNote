import Observation
import SwiftUI
import UIKit

struct TemplateEditorView: View {
    @Bindable var viewModel: TemplateEditorViewModel
    @State private var editMode: EditMode = .inactive

    var body: some View {
        ScrollViewReader { proxy in
            List {
                Section {
                    TemplateWorkoutTypeFocusCard(type: viewModel.workoutType)
                        .padding(.vertical, 4)
                        .listRowInsets(EdgeInsets(top: 8, leading: 0, bottom: 4, trailing: 0))
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)

                    TemplateEditorInfoCard(
                        exerciseCountText: viewModel.exerciseCountText,
                        quickAddInfoText: viewModel.quickAddInfoText,
                        hasUnsavedChanges: viewModel.hasUnsavedChanges
                    )
                    .listRowInsets(EdgeInsets(top: 4, leading: 0, bottom: 4, trailing: 0))
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                }

                if viewModel.isLoading {
                    Section {
                        HStack {
                            Spacer()
                            ProgressView()
                            Spacer()
                        }
                        .padding(.vertical, 12)
                        .listRowInsets(EdgeInsets(top: 8, leading: 0, bottom: 8, trailing: 0))
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                    }
                } else if viewModel.drafts.isEmpty {
                    Section {
                        EmptyStateView(
                            icon: "list.bullet.clipboard",
                            title: "Henüz hareket yok",
                            message: Strings.Templates.emptyMessage
                        )
                        .listRowInsets(EdgeInsets(top: 8, leading: 0, bottom: 8, trailing: 0))
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)

                        TemplateAddExerciseButton {
                            handleAddExercise(with: proxy)
                        }
                        .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: 8, trailing: 0))
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                    }
                } else {
                    Section {
                        ForEach(Array(viewModel.drafts.enumerated()), id: \.element.id) { index, draft in
                            let validation = viewModel.exerciseValidation(at: index)

                            ExerciseRowView(
                                exerciseID: draft.id,
                                index: index,
                                exerciseName: draft.exerciseName,
                                setsText: draft.setsText,
                                repsText: draft.repsText,
                                validation: validation,
                                suggestions: viewModel.suggestions(for: draft.exerciseName),
                                weight: Binding(
                                    get: { viewModel.weightValue(at: index) },
                                    set: { viewModel.updateWeight(at: index, value: $0) }
                                ),
                                showWeightError: validation.weight != nil,
                                showSetsError: validation.sets != nil,
                                showRepsError: validation.reps != nil,
                                weightShakeTrigger: 0,
                                setsShakeTrigger: 0,
                                repsShakeTrigger: 0,
                                onExerciseNameChanged: { viewModel.updateExerciseName(at: index, value: $0) },
                                onExerciseNameCommitted: { viewModel.commitExerciseName(at: index) },
                                onSuggestionSelected: { viewModel.updateExerciseName(at: index, value: $0) },
                                onSetsChanged: { viewModel.updateSets(at: index, value: $0) },
                                onRepsChanged: { viewModel.updateReps(at: index, value: $0) }
                            )
                            .id(draft.id)
                            .listRowInsets(EdgeInsets(top: 8, leading: 0, bottom: 8, trailing: 0))
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                        }
                        .onDelete(perform: viewModel.delete)
                        .onMove(perform: viewModel.move)

                        TemplateAddExerciseButton {
                            handleAddExercise(with: proxy)
                        }
                        .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: 8, trailing: 0))
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                    }
                }

                Section {
                    TemplateProgramSwipeCard(
                        canSave: viewModel.canAttemptSave,
                        isBusy: viewModel.isSaving,
                        onSave: handleSaveSwipe,
                        onReset: handleResetSwipe
                    )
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
        .navigationTitle(viewModel.workoutType.rawValue)
        .environment(\.editMode, $editMode)
        .refreshable {
            viewModel.load()
        }
        .toolbar {
            if !viewModel.drafts.isEmpty {
                ToolbarItem(placement: .topBarTrailing) {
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
                    dismissKeyboard()
                }
            }
        }
        .overlay(alignment: .bottom) {
            if let toast = viewModel.toastMessage {
                ToastOverlayView(message: toast)
                    .task(id: toast) {
                        do {
                            try await Task.sleep(for: .seconds(2))
                        } catch {
                            return
                        }

                        guard !Task.isCancelled, viewModel.toastMessage == toast else { return }
                        viewModel.toastMessage = nil
                    }
            }
        }
        .overlay {
            if viewModel.isSaving {
                ZStack {
                    Color.black.opacity(0.12)
                        .ignoresSafeArea()
                    ProgressView(Strings.Templates.saving)
                        .padding(16)
                        .background(Color(uiColor: .systemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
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

    private func handleAddExercise(with proxy: ScrollViewProxy) {
        dismissKeyboard()
        if editMode == .active {
            withAnimation(.easeInOut) {
                editMode = .inactive
            }
        }

        viewModel.addExercise()

        guard let newExerciseID = viewModel.drafts.last?.id else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
            withAnimation(.easeInOut) {
                proxy.scrollTo(newExerciseID, anchor: .center)
            }
        }
    }

    private func handleSaveSwipe() -> Bool {
        dismissKeyboard()
        guard viewModel.canAttemptSave else { return false }
        viewModel.save()
        return viewModel.toastMessage == Strings.Templates.saveSuccess
    }

    private func handleResetSwipe() -> Bool {
        dismissKeyboard()
        guard !viewModel.isSaving else { return false }
        viewModel.resetToDefault()
        return viewModel.toastMessage == Strings.Templates.resetSuccess
    }

    private func dismissKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

private struct TemplateWorkoutTypeFocusCard: View {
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

private struct TemplateEditorInfoCard: View {
    let exerciseCountText: String
    let quickAddInfoText: String
    let hasUnsavedChanges: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .center, spacing: 12) {
                Label(exerciseCountText, systemImage: "dumbbell.fill")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)

                Spacer(minLength: 12)

                if hasUnsavedChanges {
                    Text(Strings.Templates.unsavedChanges)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.accentColor)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color.accentColor.opacity(0.10))
                        .clipShape(Capsule())
                }
            }

            Text(quickAddInfoText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color(uiColor: .systemBackground))
        }
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Color.primary.opacity(0.06), lineWidth: 1)
        }
        .shadow(color: .black.opacity(0.04), radius: 10, y: 4)
    }
}

private struct TemplateAddExerciseButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Spacer()
                ZStack {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 56, height: 56)

                    Circle()
                        .stroke(Color.black, lineWidth: 2)
                        .frame(width: 56, height: 56)

                    Image(systemName: "plus")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(.black)
                        .accessibilityHidden(true)
                }
                Spacer()
            }
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Strings.General.addExercise)
    }
}

private struct TemplateProgramSwipeCard: View {
    private enum CompletionState {
        case saved
        case reset

        var title: String {
            switch self {
            case .saved:
                "Program Kaydedildi"
            case .reset:
                "Program Varsayılana Döndü"
            }
        }

        var subtitle: String {
            switch self {
            case .saved:
                "Hızlı Ekle artık güncel sıralamayı kullanacak."
            case .reset:
                "Program başlangıç hareketlerine geri yüklendi."
            }
        }

        var icon: String {
            switch self {
            case .saved:
                "checkmark.seal.fill"
            case .reset:
                "arrow.triangle.2.circlepath.circle.fill"
            }
        }
    }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let canSave: Bool
    let isBusy: Bool
    let onSave: () -> Bool
    let onReset: () -> Bool

    @State private var dragOffset: CGFloat = 0
    @State private var completionState: CompletionState?
    @State private var isPerformingAction = false

    var body: some View {
        GeometryReader { geometry in
            let horizontalLimit = max(120, (geometry.size.width - 92) / 2)

            ZStack {
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.red.opacity(0.22),
                                Color.red.opacity(0.08),
                                Color.white.opacity(0.98),
                                Color.white
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .overlay(alignment: .leading) {
                        if dragOffset > 0 {
                            RoundedRectangle(cornerRadius: 28, style: .continuous)
                                .fill(Color.white)
                                .frame(width: max(96, geometry.size.width * positiveProgress(horizontalLimit: horizontalLimit)))
                        }
                    }
                    .overlay(alignment: .trailing) {
                        if dragOffset < 0 {
                            RoundedRectangle(cornerRadius: 28, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            Color.red.opacity(0.98),
                                            Color.red.opacity(0.88)
                                        ],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: max(96, geometry.size.width * negativeProgress(horizontalLimit: horizontalLimit)))
                        }
                    }
                    .overlay {
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .strokeBorder(borderColor, lineWidth: 1)
                    }
                    .shadow(color: shadowColor, radius: 16, y: 10)

                Group {
                    if let completionState {
                        completionContent(for: completionState)
                    } else {
                        idleLabels
                    }
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 20)
            }
            .contentShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            .gesture(dragGesture(horizontalLimit: horizontalLimit, width: geometry.size.width))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Program aksiyon kartı")
            .accessibilityHint("Sağa kaydırarak kaydet, sola kaydırarak varsayılana dön.")
            .accessibilityAction(named: Text(Strings.WorkoutCreation.saveTemplate)) {
                guard canSave else { return }
                performAction(.saved, horizontalLimit: horizontalLimit)
            }
            .accessibilityAction(named: Text(Strings.General.resetToDefault)) {
                performAction(.reset, horizontalLimit: horizontalLimit)
            }
        }
        .frame(height: 132)
    }

    private var idleLabels: some View {
        HStack(spacing: 18) {
            VStack(alignment: .leading, spacing: -2) {
                Text("Varsayılana")
                Text("Dön")
            }
            .font(.title3.weight(.bold))
            .foregroundStyle(resetLabelColor)
            .scaleEffect(1 + negativeProgressValue * 0.06, anchor: .leading)
            .frame(maxWidth: .infinity, alignment: .leading)

            Text("Kaydet")
                .font(.title3.weight(.bold))
                .foregroundStyle(saveLabelColor)
                .scaleEffect(1 + positiveProgressValue * 0.06, anchor: .trailing)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
    }

    private func completionContent(for state: CompletionState) -> some View {
        HStack(spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(state == .saved ? Color.black.opacity(0.05) : Color.white.opacity(0.18))

                Image(systemName: state.icon)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(state == .saved ? .black : .white)
            }
            .frame(width: 58, height: 58)

            VStack(alignment: .leading, spacing: 6) {
                Text(state.title)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(state == .saved ? .black : .white)

                Text(state.subtitle)
                    .font(.subheadline)
                    .foregroundStyle(state == .saved ? .black.opacity(0.72) : .white.opacity(0.82))
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 12)
        }
    }

    private func dragGesture(horizontalLimit: CGFloat, width: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 12)
            .onChanged { value in
                guard completionState == nil, !isPerformingAction, !isBusy else { return }
                guard abs(value.translation.width) > abs(value.translation.height) else { return }

                let edgeInset = max(84, width * 0.28)
                let startsFromLeft = value.startLocation.x <= edgeInset
                let startsFromRight = value.startLocation.x >= (width - edgeInset)

                if startsFromLeft, value.translation.width > 0 {
                    let proposedOffset = min(horizontalLimit, value.translation.width)
                    dragOffset = canSave ? proposedOffset : min(20, proposedOffset * 0.18)
                } else if startsFromRight, value.translation.width < 0 {
                    dragOffset = max(-horizontalLimit, value.translation.width)
                } else {
                    dragOffset = 0
                }
            }
            .onEnded { value in
                guard completionState == nil, !isPerformingAction, !isBusy else { return }
                guard abs(value.translation.width) > abs(value.translation.height) else {
                    resetPosition()
                    return
                }

                if dragOffset > horizontalLimit * 0.70, canSave {
                    performAction(.saved, horizontalLimit: horizontalLimit)
                } else if dragOffset < -horizontalLimit * 0.70 {
                    performAction(.reset, horizontalLimit: horizontalLimit)
                } else {
                    resetPosition()
                }
            }
    }

    private func performAction(_ state: CompletionState, horizontalLimit: CGFloat) {
        guard !isPerformingAction else { return }
        isPerformingAction = true

        let success = switch state {
        case .saved:
            onSave()
        case .reset:
            onReset()
        }

        guard success else {
            isPerformingAction = false
            resetPosition()
            return
        }

        let targetOffset = state == .saved ? horizontalLimit : -horizontalLimit
        withAnimation(animation) {
            dragOffset = targetOffset
            completionState = state
        }

        Task { @MainActor in
            do {
                try await Task.sleep(for: .seconds(1.3))
            } catch {
                isPerformingAction = false
                return
            }

            isPerformingAction = false
            withAnimation(animation) {
                completionState = nil
                dragOffset = 0
            }
        }
    }

    private func resetPosition() {
        withAnimation(animation) {
            dragOffset = 0
        }
    }

    private func positiveProgress(horizontalLimit: CGFloat) -> CGFloat {
        min(max(dragOffset / horizontalLimit, 0), 1)
    }

    private func negativeProgress(horizontalLimit: CGFloat) -> CGFloat {
        min(max(-dragOffset / horizontalLimit, 0), 1)
    }

    private var positiveProgressValue: CGFloat {
        min(max(dragOffset / 140, 0), 1)
    }

    private var negativeProgressValue: CGFloat {
        min(max(-dragOffset / 140, 0), 1)
    }

    private var resetLabelColor: Color {
        if completionState == .reset || dragOffset < -8 {
            return .white
        }
        return .red.opacity(0.92)
    }

    private var saveLabelColor: Color {
        if completionState == .saved || dragOffset > 8 {
            return .black
        }
        return canSave ? .black.opacity(0.88) : .secondary.opacity(0.62)
    }

    private var borderColor: Color {
        if completionState == .saved || dragOffset > 8 {
            return Color.black.opacity(0.08)
        }
        if completionState == .reset || dragOffset < -8 {
            return Color.red.opacity(0.20)
        }
        return Color.black.opacity(0.06)
    }

    private var shadowColor: Color {
        if completionState == .reset || dragOffset < -8 {
            return Color.red.opacity(0.14)
        }
        return Color.black.opacity(0.06)
    }

    private var animation: Animation {
        reduceMotion ? .easeOut(duration: 0.18) : .spring(response: 0.34, dampingFraction: 0.82)
    }
}
