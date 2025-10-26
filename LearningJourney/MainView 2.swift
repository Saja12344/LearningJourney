////
////  MainView.swift
////  LearningJourney
////
////  Created by شهد عبدالله القحطاني on 30/04/1447 AH.
////
//
//import SwiftUI
//import Combine
//
//// MARK: - MAIN VIEW
//struct MainVieww: View {
//    // MARK: - Input
//    var learningTopic: String = "Swift"
//    var selectedDuration: String = "Week"
//
//    // MARK: - State
//    @State private var learnedState: LearnedState = .notLearned
//    @State private var streakDays = 0
//    @State private var freezesUsed = 0
//    @State private var lastLoggedDate: Date? = nil
//    @State private var learnedDates: Set<Date> = []
//    @State private var freezedDates: Set<Date> = []
//    @State private var isFreezeButtonPressed = false
//
//    // Picker
//    @State private var showMonthPicker = false
//    @State private var calendarCurrentDate = Date()
//
//    private let timer = Timer.publish(every: 60, on: .main, in: .common).autoconnect()
//
//    enum LearnedState { case notLearned, learned, freezed }
//
//    private var today: Date { Calendar.current.startOfDay(for: .now) }
//
//    var body: some View {
//        NavigationStack {
//            ZStack {
//                Color.black.ignoresSafeArea()
//
//                VStack(spacing: 18) {
//                    headerSection
//
//                    // Calendar Card
//                    CalendarCardView(
//                        streakDays: streakDays,
//                        freezesUsed: freezesUsed,
//                        learningTopic: learningTopic,
//                        learnedDates: learnedDates,
//                        freezedDates: freezedDates,
//                        currentDate: $calendarCurrentDate,
//                        showMonthPicker: $showMonthPicker
//                    )
//
//                    // Big Circle
//                    Button(action: handleCircleTap) {
//                        ZStack {
//                            Circle()
//                                .fill(LinearGradient(colors: [.orange.opacity(0.4), .red.opacity(0.4)], startPoint: .topLeading, endPoint: .bottomTrailing))
//                                .frame(width: 300, height: 300)
//                            Text(bigCircleTitle(for: learnedState))
//                                .font(.system(size: 38, weight: .bold))
//                                .foregroundColor(.white)
//                                .multilineTextAlignment(.center)
//                        }
//                    }
//                    .padding(.top, 25)
//
//                    Spacer(minLength: 0)
//                }
//            }
//        }
//        .onReceive(timer) { _ in checkStreakExpiration() }
//    }
//
//    private var headerSection: some View {
//        HStack(spacing: 16) {
//            Text("Activity")
//                .foregroundColor(.white)
//                .font(.system(size: 40, weight: .bold))
//            Spacer()
//            NavigationLink(destination: Text("EditView")) { Image(systemName: "pencil.and.outline").foregroundColor(.white) }
//        }
//        .padding(.horizontal, 24)
//        .padding(.bottom, 35)
//    }
//
//    private func handleCircleTap() {
//        withAnimation {
//            switch learnedState {
//            case .notLearned: learnedState = .learned
//            case .learned: learnedState = .freezed
//            case .freezed: learnedState = .notLearned
//            }
//        }
//    }
//
//    private func checkStreakExpiration() {}
//    private func bigCircleTitle(for state: LearnedState) -> String {
//        switch state {
//        case .notLearned: return "Log as\nLearned"
//        case .learned: return "Learned\nToday"
//        case .freezed: return "Day\nFreezed"
//        }
//    }
//}
//
//// MARK: - CalendarCardView
//struct CalendarCardView: View {
//    var streakDays: Int
//    var freezesUsed: Int
//    var learningTopic: String
//    var learnedDates: Set<Date>
//    var freezedDates: Set<Date>
//
//    @Binding var currentDate: Date
//    @Binding var showMonthPicker: Bool
//
//    private let cal = Calendar.current
//
//    private static let monthFmt: DateFormatter = {
//        let f = DateFormatter(); f.dateFormat = "LLLL yyyy"; return f
//    }()
//    private static let dayFmt: DateFormatter = {
//        let f = DateFormatter(); f.dateFormat = "d"; return f
//    }()
//    private static let dowFmt: DateFormatter = {
//        let f = DateFormatter(); f.dateFormat = "EEE"; return f
//    }()
//
//    private var weekDays: [Date] {
//        guard let interval = cal.dateInterval(of: .weekOfYear, for: currentDate) else { return [] }
//        return (0..<7).compactMap { cal.date(byAdding: .day, value: $0, to: interval.start) }
//    }
//
//    var body: some View {
//        ZStack(alignment: .top) {
//            RoundedRectangle(cornerRadius: 18)
//                .fill(Color.white.opacity(0.07))
//                .overlay(RoundedRectangle(cornerRadius: 18).stroke(Color.white.opacity(0.1)))
//
//            VStack(alignment: .leading, spacing: 14) {
//                // MARK: - Month Header
//                HStack(spacing: 6) {
//                    Text(Self.monthFmt.string(from: currentDate))
//                        .foregroundColor(.white)
//                        .font(.system(size: 16, weight: .semibold))
//                    Image(systemName: "chevron.down")
//                        .foregroundColor(.orange)
//                        .font(.system(size: 14, weight: .bold))
//                        .onTapGesture { withAnimation { showMonthPicker.toggle() } }
//
//                    Spacer()
//                }
//                .padding(.horizontal, 20)
//                .padding(.top, 14)
//
//                if showMonthPicker {
//                    VStack {
//                        DatePicker("", selection: $currentDate, displayedComponents: [.date])
//                            .datePickerStyle(.wheel)
//                            .labelsHidden()
//                            .colorScheme(.dark)
//                            .background(Color.black.opacity(0.7))
//                            .clipShape(RoundedRectangle(cornerRadius: 16))
//                            .padding(.horizontal, 20)
//                            .transition(.move(edge: .top).combined(with: .opacity))
//                    }
//                }
//
//                // MARK: - Weekdays Row
//                HStack(spacing: 12) {
//                    ForEach(weekDays, id: \.self) { date in
//                        VStack(spacing: 5) {
//                            Text(Self.dowFmt.string(from: date).uppercased())
//                                .font(.system(size: 11, weight: .semibold))
//                                .foregroundColor(.gray)
//
//                            Circle()
//                                .fill(cal.isDateInToday(date) ? .orange :
//                                      learnedDates.contains(date) ? .brown :
//                                      freezedDates.contains(date) ? .cyan.opacity(0.5) :
//                                      .clear)
//                                .frame(width: 40, height: 40)
//                                .overlay(
//                                    Text(Self.dayFmt.string(from: date))
//                                        .foregroundColor(.white)
//                                        .font(.system(size: 20, weight: .semibold))
//                                )
//                        }
//                    }
//                }
//                .padding(.horizontal, 16)
//                .padding(.bottom, 10)
//            }
//            .padding(.bottom, 8)
//        }
//        .frame(maxWidth: .infinity)
//        .frame(height: showMonthPicker ? 320 : 200)
//        .padding(.horizontal, 16)
//        .animation(.easeInOut(duration: 0.25), value: showMonthPicker)
//    }
//}
//
//#Preview { MainVieww() }
