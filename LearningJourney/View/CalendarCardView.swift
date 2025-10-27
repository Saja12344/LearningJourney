import SwiftUI

struct CalendarCardView: View {
    @ObservedObject var manager: StreakViewModel
    var learningTopic: String
    @State private var showMonthPicker: Bool = false
    @State private var currentDate = Date()

     let cal = Calendar.current
    private var days: [Date] {
        WeakDaysHelper.weekDays(for: currentDate)
    }

    private var monthText: String {
        WeakDaysHelper.monthFmt.string(from: currentDate)
    }


 

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18)
                .fill(.ultraThinMaterial.opacity(0.2)) // ← زجاجي جاهز من Apple
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(Color.white.opacity(0.2), lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.3), radius: 6, x: 0, y: 4)
                .padding(.horizontal, 26)

            VStack(spacing: 16) {
                VStack(spacing: 8) {
                    HStack(spacing: 25) {
                        Text(monthText)
                            .foregroundColor(.white)
                            .font(.system(size: 16, weight: .semibold))

                        Image(systemName: "chevron.down")
                            .foregroundColor(.orange)
                            .onTapGesture {
                                withAnimation(.easeInOut) {
                                    showMonthPicker.toggle()
                                }
                            }

                        Spacer()

                        Button { moveWeek(-1) } label: { Image(systemName: "chevron.left").foregroundColor(.orange) }
                        Button { moveWeek(+1) } label: { Image(systemName: "chevron.right").foregroundColor(.orange) }
                    }
                    .padding(.horizontal, 30)

                    if showMonthPicker {
                        MonthYearPicker(selectedDate: $currentDate)
                            .background(Color.gray.opacity(0.2))
                            .cornerRadius(12)
                            .padding(.horizontal)
                            .frame(height: 180)
                            .clipped()
                            .transition(.move(edge: .top).combined(with: .opacity))
                            .animation(.easeInOut(duration: 0.25), value: showMonthPicker)
                    }
                }

                HStack(spacing: 12) {
                    ForEach(days, id: \.self) { date in
                        let day = cal.startOfDay(for: date)
                        let isLearned = manager.learnedDates.contains(day)
                        let isFreezed = manager.freezedDates.contains(day)
                        let isToday = cal.isDateInToday(date)

                        VStack(spacing: 6) {
                            Text(WeakDaysHelper.dowFmt.string(from: date).uppercased())
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.gray)

                            Circle()
                                .fill(isFreezed ? Color.cyan.opacity(0.4) :
                                        isLearned ? Color.orange.opacity(0.4) :
                                        isToday ? .orange :
                                        Color.clear)
                                .frame(width: 43, height: 43)
                                .overlay(
                                    Text(WeakDaysHelper.dayFmt.string(from: date))
                                        .font(.system(size: 22, weight: .semibold))
                                        .foregroundColor(
                                            isFreezed ? Color.cyan :
                                                isLearned ? Color.orange :
                                                isToday ? Color.white :
                                                    .white
                                        )
                                )
                        }
                    }
                }
                .padding(.horizontal, 16)

                Divider().background(Color.white.opacity(0.18)).padding(.horizontal, 30)

                Text("Learning \(learningTopic)")
                    .foregroundColor(.white)
                    .font(.system(size: 16, weight: .semibold))
                    .padding(.leading, -170)

                HStack(spacing: 12) {
                    statCard(icon: "flame.fill", color: .orange.opacity(0.8),
                             value: manager.streakDays, text: "Days Learned")

                    statCard(icon: "cube.fill", color: .cyan.opacity(0.8),
                             value: manager.freezesUsed, text: "Days Freezed")
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 12)
            }
            .padding(.horizontal, 16)
        }
    }

    private func moveWeek(_ offset: Int) {
        if let newDate = cal.date(byAdding: .weekOfYear, value: offset, to: currentDate) {
            currentDate = newDate
        }
    }

    @ViewBuilder
    private func statCard(icon: String, color: Color, value: Int, text: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .foregroundColor(color)
                .font(.system(size: 22, weight: .semibold))

            VStack(alignment: .leading, spacing: 2) {
                Text("\(value)")
                    .foregroundColor(.white)
                    .font(.system(size: 22, weight: .semibold))
                Text(text)
                    .foregroundColor(.white.opacity(0.9))
                    .font(.system(size: 12, weight: .medium))
            }
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 14)
        .frame(width: 170 )
        .background(color.opacity(0.35))
        .clipShape(RoundedRectangle(cornerRadius: 40))
    }
}
