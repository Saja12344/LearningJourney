//import SwiftUI
//
//struct CalendarCardView: View {
//    @ObservedObject var manager: StreakManager
//    var learningTopic: String
//    @State var showMonthPicker: Bool = false
//
//    
//    @State private var currentDate = Date()
//    private let cal = Calendar.current
//    
//    private static let dayFmt: DateFormatter = {
//        let f = DateFormatter(); f.dateFormat = "d"; return f
//    }()
//    private static let dowFmt: DateFormatter = {
//        let f = DateFormatter(); f.dateFormat = "EEE"; return f
//    }()
//    private static let monthFmt: DateFormatter = {
//        let f = DateFormatter(); f.dateFormat = "LLLL yyyy"; return f
//    }()
//    
//    private var weekDays: [Date] {
//        guard let interval = cal.dateInterval(of: .weekOfYear, for: currentDate) else { return [] }
//        return (0..<7).compactMap { cal.date(byAdding: .day, value: $0, to: interval.start) }
//    }
//    
//    var body: some View {
//        
//        ZStack {
//            RoundedRectangle(cornerRadius: 18)
//                .fill(Color.white.opacity(0.06))
//                .overlay(RoundedRectangle(cornerRadius: 18).stroke(Color.white.opacity(0.12)))
//            
//
//            VStack(spacing: 16) {
//                // Header مع الأسهم
//                HStack(spacing: 8) {
//                    
//                    Button {
//                        // Action لما يضغط المستخدم
//                        withAnimation(.easeInOut) {
//                            showMonthPicker.toggle()
//                        }
//                    } label: {
//                        HStack(spacing: 6) {
//                            Text(Self.monthFmt.string(from: currentDate))
//                                .foregroundColor(.white)
//                                .font(.system(size: 16, weight: .semibold))
//                            Image(systemName: "chevron.down")
//                                .foregroundColor(.orange)
//                        }
//                    }
//
//
//                    Button { moveWeek(-1) } label: { Image(systemName: "chevron.left").foregroundColor(.orange) }
//                    
//                    
//                    Image(systemName: "chevron.right")
//                        .foregroundColor(.orange)
//                        .onTapGesture {
//                            moveWeek(+1)
//                        }
//                    
//                }
//                .padding(.horizontal, 20)
//                
//                if showMonthPicker {
//                    MonthYearPicker(selectedDate: $currentDate)
//                        .background(Color.gray.opacity(0.2))
//                        .cornerRadius(12)
//                        .padding(.horizontal)
//                        .transition(.move(edge: .bottom).combined(with: .opacity))
//                }
//
//                // MARK: Week Row
//                HStack(spacing: 12) {
//                    ForEach(weekDays, id: \.self) { date in
//                        let day = cal.startOfDay(for: date)
//                        let isLearned = manager.learnedDates.contains(day)
//                        let isFreezed = manager.freezedDates.contains(day)
//                        let isToday = cal.isDateInToday(date)
//                        
//                        VStack(spacing: 6) {
//                            Text(Self.dowFmt.string(from: date).uppercased())
//                                .font(.system(size: 12, weight: .semibold))
//                                .foregroundColor(.gray)
//                            
//                            Circle()
//                                .fill(isFreezed ? Color.cyan.opacity(0.4) :
//                                        isLearned ? Color.orange.opacity(0.4) :
//                                        isToday ? .orange :
//                                        Color.clear)
//                            
//                    
//                                .frame(width: 43, height: 43)
//                                .overlay(
//                                    Text(Self.dayFmt.string(from: date))
//                                        .font(.system(size: 22, weight: .semibold))
//                                        .foregroundColor(
//                                            isFreezed ? Color.cyan :      // اليوم فريز
//                                            isLearned ? Color.orange :    // اليوم متعلم
//                                            isToday ? Color.white :           // اليوم الحالي
//                                                .white                        // الافتراضي
//                                        )
//                                )
//                        }
//                        
//                    }
//                    
//                }
//                .padding(.horizontal, 16)
//                
//                Divider().background(Color.white.opacity(0.18)).padding(.horizontal, 16)
//                
//                Text("Learning \(learningTopic)")
//                    .foregroundColor(.white)
//                    .font(.system(size: 16, weight: .semibold))
//                    .padding(.horizontal, 16)
//                
//                HStack(spacing: 12) {
//                    statCard(icon: "flame.fill", color: .orange.opacity(0.8),
//                             value: manager.streakDays, text: "Days Learned")
//                    
//                    statCard(icon: "cube.fill", color: .cyan.opacity(0.8),
//                             value: manager.freezesUsed, text: "Days Freezed")
//                    
//                }
//                .padding(.horizontal, 12)
//                .padding(.bottom, 12)
//            }
//            
//            .frame(height: 212)
//            .padding(.horizontal, 16)
//        }}
//    
//    private func moveWeek(_ offset: Int) {
//        if let newDate = cal.date(byAdding: .weekOfYear, value: offset, to: currentDate) {
//            currentDate = newDate
//        }
//    }
//    
//    @ViewBuilder
//    private func statCard(icon: String, color: Color, value: Int, text: String) -> some View {
//        HStack(spacing: 10) {
//            Image(systemName: icon).foregroundColor(color).font(.system(size: 22, weight: .semibold))
//            VStack(alignment: .leading, spacing: 2) {
//                Text("\(value)").foregroundColor(.white).font(.system(size: 22, weight: .semibold))
//                Text(text).foregroundColor(.white.opacity(0.9)).font(.system(size: 12, weight: .medium))
//            }
//        }
//        .padding(.vertical, 12)
//        .padding(.horizontal, 14)
//        .frame(maxWidth: .infinity)
//        .background(color.opacity(0.35))
//        .clipShape(RoundedRectangle(cornerRadius: 40))
//    }
//    
//}
import SwiftUI

struct CalendarCardView: View {
    @ObservedObject var manager: StreakManager
    var learningTopic: String
    @State private var showMonthPicker: Bool = false
    @State private var currentDate = Date()
    
    private let cal = Calendar.current
    
    private static let dayFmt: DateFormatter = {
        let f = DateFormatter(); f.dateFormat = "d"; return f
    }()
    
    private static let dowFmt: DateFormatter = {
        let f = DateFormatter(); f.dateFormat = "EEE"; return f
    }()
    
    private static let monthFmt: DateFormatter = {
        let f = DateFormatter(); f.dateFormat = "LLLL yyyy"; return f
    }()
    
    private var weekDays: [Date] {
        guard let interval = cal.dateInterval(of: .weekOfYear, for: currentDate) else { return [] }
        return (0..<7).compactMap { cal.date(byAdding: .day, value: $0, to: interval.start) }
    }
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.white.opacity(0.06))
                .overlay(RoundedRectangle(cornerRadius: 18).stroke(Color.white.opacity(0.12)))
                .padding(.horizontal,26)
             
                VStack(spacing: 16) {
                    // MARK: Header مع الأسهم والـ Month Picker
                    VStack(spacing: 8) {
                        HStack(spacing: 6) {
                            Text(Self.monthFmt.string(from: currentDate))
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
                        .padding(.horizontal, 20)
                        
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
                    
                    // MARK: Week Row
                    HStack(spacing: 12) {
                        ForEach(weekDays, id: \.self) { date in
                            let day = cal.startOfDay(for: date)
                            let isLearned = manager.learnedDates.contains(day)
                            let isFreezed = manager.freezedDates.contains(day)
                            let isToday = cal.isDateInToday(date)
                            
                            VStack(spacing: 6) {
                                Text(Self.dowFmt.string(from: date).uppercased())
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(.gray)
                                
                                Circle()
                                    .fill(isFreezed ? Color.cyan.opacity(0.4) :
                                            isLearned ? Color.orange.opacity(0.4) :
                                            isToday ? .orange :
                                            Color.clear)
                                    .frame(width: 43, height: 43)
                                    .overlay(
                                        Text(Self.dayFmt.string(from: date))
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
                    
                    // MARK: Learning Topic
                    Text("Learning \(learningTopic)")
                        .foregroundColor(.white)
                        .font(.system(size: 16, weight: .semibold))
                        .padding(.horizontal, 16)
                    
                    // MARK: Stats Cards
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
    
    // MARK: Functions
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
