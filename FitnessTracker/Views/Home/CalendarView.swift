import SwiftUI

struct CalendarView: View {
    let monthTitle: String
    let days: [CalendarDayState]
    let onPreviousMonth: () -> Void
    let onNextMonth: () -> Void
    let onDayTapped: (CalendarDayState) -> Void

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 7)

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Button(action: onPreviousMonth) {
                    Label("Önceki ay", systemImage: "chevron.left")
                        .labelStyle(.iconOnly)
                        .frame(minWidth: 44, minHeight: 44)
                        .contentShape(Rectangle())
                }

                Spacer()

                Text(monthTitle)
                    .font(.title3.weight(.bold))

                Spacer()

                Button(action: onNextMonth) {
                    Label("Sonraki ay", systemImage: "chevron.right")
                        .labelStyle(.iconOnly)
                        .frame(minWidth: 44, minHeight: 44)
                        .contentShape(Rectangle())
                }
            }
            .buttonStyle(.plain)

            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(DateHelpers.weekdaySymbols(), id: \.self) { symbol in
                    Text(symbol)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                }

                ForEach(days) { day in
                    Button {
                        onDayTapped(day)
                    } label: {
                        VStack(spacing: 4) {
                            Text(day.dayNumber)
                                .font(.body.weight(day.isToday ? .bold : .regular))
                                .frame(width: 32, height: 32)
                                .background(
                                    Circle()
                                        .stroke(day.isToday ? Color.accentColor : .clear, lineWidth: 2)
                                )

                            Image(systemName: "dumbbell.fill")
                                .font(.caption2)
                                .foregroundStyle(day.hasWorkout ? Color.accentColor : .clear)
                        }
                        .frame(maxWidth: .infinity, minHeight: 52)
                        .padding(.vertical, 4)
                        .background(day.hasWorkout ? Color(uiColor: .systemGray5) : Color.clear)
                        .foregroundStyle(day.isFuture ? Color.secondary.opacity(0.5) : Color.primary)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .disabled(day.date == nil || day.isFuture)
                }
            }
        }
        .padding(16)
        .background(Color(uiColor: .secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

#Preview {
    CalendarView(
        monthTitle: DateHelpers.monthTitle(for: Date()),
        days: DateHelpers.monthDays(for: Date(), workoutDates: Set<Date>()),
        onPreviousMonth: {},
        onNextMonth: {},
        onDayTapped: { _ in }
    )
    .padding()
}
