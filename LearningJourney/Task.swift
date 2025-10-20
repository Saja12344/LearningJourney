import SwiftUI
import SwiftUI

struct CalendarCardView: View {
    // MARK: - State
    @State private var selectedDate = Date()
    @State private var showMonthPicker = false
    
    // MARK: - Theme
    private let cardBg = Color(red: 0.10, green: 0.10, blue: 0.11)          // خلفية الكارد
    private let cardStroke = Color.white.opacity(0.08)                      // حد خفيف
    private let headline = Color.white
    private let subdued = Color.white.opacity(0.7)
    private let accent  = Color(hex: "#F58826")                             // اللون المطلوب
    
    var body: some View {
        ZStack{
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial.opacity(0.1)) // زجاج شفاف أساسي
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.08),
                                    Color.black.opacity(0.15)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.4),
                                    Color.black.opacity(0.2)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            ),
                            lineWidth: 1.5
                        )
                )
                .shadow(color: Color.black.opacity(0.2), radius: 8, x: 4, y: 4)
                .frame(width: 365, height: 300)

            
            
            VStack(alignment: .leading, spacing: 12) {
                
                // MARK: Header: Month / Year + arrows
                HStack {
                    Button {
                        showMonthPicker = true
                    } label: {
                        HStack(spacing: 8) {
                            Text(monthTitle(for: selectedDate))
                                .foregroundColor(headline)
                                .font(.headline)
                            Image(systemName: "chevron.right")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(accent)
                        }
                        .padding(.leading,14)

                    }
                    
                    Spacer()
                    
                    HStack(spacing: 10) {
                        ArrowButton(system: "chevron.left", accent: accent) {
                            withAnimation(.easeInOut(duration: 0.22)) {
                                selectedDate = Calendar.current.date(byAdding: .day, value: -7, to: weekStart(for: selectedDate))!
                            }
                        }
                        ArrowButton(system: "chevron.right", accent: accent) {
                            withAnimation(.easeInOut(duration: 0.22)) {
                                selectedDate = Calendar.current.date(byAdding: .day, value: 7, to: weekStart(for: selectedDate))!
                            }
                        }
                    }
                    .padding(.leading,-55)
                }
                .padding(.top,14)

                
                // MARK: Weekday symbols
                HStack (spacing: 11.5){
                    ForEach(weekDaySymbols(), id: \.self) { s in
                        Text(s)
                            .font(.caption2.weight(.semibold))
                            .foregroundColor(subdued)
//                            .frame(maxWidth: .infinity)
                            .padding(.leading,14)
                    }
                    
                }
                
                // MARK: Days row
                HStack(spacing: 5) {
                    ForEach(weekDays(from: selectedDate), id: \.self) { day in
                        let isSelected = Calendar.current.isDate(day, inSameDayAs: selectedDate)
                        let isSameMonth = Calendar.current.component(.month, from: day) ==
                        Calendar.current.component(.month, from: selectedDate)
                        
                        Button {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                                selectedDate = day
                            }
                        } label: {
                            /// HERE *** WE SHOUD ADD FREAZ AND STREAK BACKFROUND
                            ZStack {
                                Circle()
                                    .fill(isSelected
                                          ? accent
                                          : (isSameMonth ? Color.white.opacity(0.0) : Color.white.opacity(0.00)))
                                    .frame(width: 44, height: 44)
                                    .overlay(
                                        Circle()
                                            .stroke(Color.white.opacity(isSelected ? 0.00 : 0.00), lineWidth: 1)
                                    )
                                
                                Text(dayNumber(day))
                                    .foregroundColor(.white)
                                    .font(.system(size: 15, weight: .semibold))
                            }
                        }
                        .buttonStyle(.plain)
                        .scaleEffect(isSelected ? 1.06 : 1.0)
                    }
                    


                    }
                .padding(.leading,5)

                VStack{
                    Divider()
                        .background(Color.gray)
                        .frame(width: 330, height: 2) // width = length, height = thickness
                        .padding()
                                        Text("Learning Swift")
                                            .font(.title3.bold())
                                            .foregroundStyle(.white)
                                            .padding(.leading,-165)
                    
                                        HStack(spacing: 16) {
                                            Label("3 Days Learned", systemImage: "flame.fill")
                                                .font(.subheadline.bold())
                                                .padding(.horizontal, 18)
                                                .padding(.vertical, 10)
                                                .background(Color.orange.opacity(0.9))
                                                .clipShape(RoundedRectangle(cornerRadius: 12))
                                                .foregroundColor(.white)
                    
                                            Label("1 Day Freezed", systemImage: "cube.transparent.fill")
                                                .font(.subheadline.bold())
                                                .padding(.horizontal, 18)
                                                .padding(.vertical, 10)
                                                .background(Color.blue.opacity(0.8))
                                                .clipShape(RoundedRectangle(cornerRadius: 12))
                                                .foregroundColor(.white)
                                        }
                                    }
                .padding(.bottom,20)

                    
                    
                    
                    
                }
                .padding(.horizontal,10)
            


            }
           
            .sheet(isPresented: $showMonthPicker) {
                MonthYearPicker(selected: $selectedDate)
            }

        }


    }
    // MARK: - Helpers
    private func monthTitle(for date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale.current
        f.dateFormat = "MMMM yyyy"
        return f.string(from: date)
    }
    
    private func dayNumber(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "d"
        return f.string(from: date)
    }
    
    private func weekStart(for date: Date) -> Date {
        let cal = Calendar.current
        let comps = cal.dateComponents([.yearForWeekOfYear, .weekOfYear], from: date)
        return cal.date(from: comps) ?? date
    }
    
    private func weekDays(from anchor: Date) -> [Date] {
        let start = weekStart(for: anchor)
        let cal = Calendar.current
        return (0..<7).compactMap { cal.date(byAdding: .day, value: $0, to: start) }
    }
    
    private func weekDaySymbols() -> [String] {
        // SUN MON TUE ...
        let sym = Calendar.current.shortWeekdaySymbols
        // ترتيب البداية حسب إعدادات النظام
        let first = Calendar.current.firstWeekday - 1
        return Array(sym[first...] + sym[..<first]).map { $0.uppercased() }
    }
    
    
    private struct ArrowButton: View {
        let system: String
        let accent: Color
        var action: () -> Void
        
        var body: some View {
            Button(action: action) {
                Image(systemName: system)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(accent)
            }
            .buttonStyle(.plain)
        }
    }
    
    // MARK: - Month / Year wheel picker (Dark)
    struct MonthYearPicker: View {
        @Environment(\.dismiss) private var dismiss
        @Binding var selected: Date
        
        @State private var tempDate = Date()
        
        var body: some View {
            ZStack {
                Color.black.ignoresSafeArea()
                VStack(spacing: 18) {
                    HStack {
                        Text("Select Month")
                            .foregroundColor(.white)
                            .font(.headline)
                        Spacer()
                        Button("Done") {
                            selected = tempDate
                            dismiss()
                        }
                        .foregroundColor(Color(hex: "#F58826"))
                        .font(.headline)
                    }
                    .padding(.horizontal)
                    
                    DatePicker(
                        "",
                        selection: $tempDate,
                        displayedComponents: [.date]
                    )
                    .datePickerStyle(.wheel)
                    .labelsHidden()
                    .colorScheme(.dark)
                    .onAppear { tempDate = selected }
                    
                    Spacer(minLength: 10)
                }
                .padding(.top, 20)
            }
        }
    }

// MARK: - Hex color helper
//extension Color {
//    init(hex: String) {
//        var hex = hex
//        if hex.hasPrefix("#") { hex.removeFirst() }
//        var int: UInt64 = 0
//        Scanner(string: hex).scanHexInt64(&int)
//        let r = Double((int >> 16) & 0xFF) / 255.0
//        let g = Double((int >> 8) & 0xFF) / 255.0
//        let b = Double(int & 0xFF) / 255.0
//        self.init(red: r, green: g, blue: b)
//    }
//}

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        CalendarCardView()
            .padding()
    }
}

//
//struct WeeklyProgressCalendarView: View {
//  
//    @State private var currentWeekStart = Calendar.current.startOfWeek(for: Date())
//       @State private var showMonthYearPicker = false
//       
//    @State private var selectedDate = Date()
//    @State private var showDatePicker = false  // ✅ متغير للتحكم بالـ sheet
//
//    // بيانات وهمية
//    let streakDays: [Date] = Calendar.current.generateDates(from: Date().addingTimeInterval(-4*24*60*60), count: 3)
//    let freezeDays: [Date] = Calendar.current.generateDates(from: Date().addingTimeInterval(-1*24*60*60), count: 1)
//    
//    var body: some View {
//        ZStack {
//            Color.black.ignoresSafeArea()
//            
//            // Glass background behind content
//            RoundedRectangle(cornerRadius: 16)
//                .fill(.ultraThinMaterial.opacity(0.2)) // زجاج شفاف أساسي
//                .background(
//                    RoundedRectangle(cornerRadius: 16)
//                        .fill(
//                            LinearGradient(
//                                colors: [
//                                    Color.white.opacity(0.08),
//                                    Color.black.opacity(0.15)
//                                ],
//                                startPoint: .topLeading,
//                                endPoint: .bottomTrailing
//                            )
//                        )
//                )
//                .overlay(
//                    RoundedRectangle(cornerRadius: 16)
//                        .stroke(
//                            LinearGradient(
//                                colors: [
//                                    Color.white.opacity(0.4),
//                                    Color.black.opacity(0.2)
//                                ],
//                                startPoint: .top,
//                                endPoint: .bottom
//                            ),
//                            lineWidth: 1.5
//                        )
//                )
//                .shadow(color: Color.black.opacity(0.2), radius: 8, x: 4, y: 4)
//                .frame(width: 365, height: 254)
//
//            VStack(spacing: 16) {
//                // MARK: Header
//                    HStack {
//                        Text(currentWeekStart.formatted("MMMM yyyy"))
//                            .font(.headline)
//                            .foregroundColor(.white)
//                            .onTapGesture {
//                                showDatePicker = true
//                            }
//
//                       
//
//                    Spacer()
//                    
//                    HStack(spacing: 12) {
//                        Button { changeWeek(by: -1) } label: {
//                            Image(systemName: "chevron.left")
//                                .foregroundColor(.orange)
//                        }
//                        Button { changeWeek(by: 1) } label: {
//                            Image(systemName: "chevron.right")
//                                .foregroundColor(.orange)
//                        }
//                    }
//                }
//                .padding(.horizontal)
//                
//                // MARK: Days Row
//                HStack(spacing: 10) {
//                    ForEach(0..<7, id: \.self) { i in
//                        let day = Calendar.current.date(byAdding: .day, value: i, to: currentWeekStart)!
//                        let isSelected = Calendar.current.isDate(day, inSameDayAs: selectedDate)
//                        
//                        VStack(spacing: 6) {
//                            Text(day.shortWeekday)
//                                .font(.caption)
//                                .foregroundColor(.gray)
//                            
//                            Text(day.dayNumber)
//                                .font(.headline)
//                                .frame(width: 38, height: 38)
//                                .background(
//                                    ZStack {
//                                        if streakDays.contains(where: { Calendar.current.isDate($0, inSameDayAs: day) }) {
//                                            Circle().fill(Color.orange)
//                                        } else if freezeDays.contains(where: { Calendar.current.isDate($0, inSameDayAs: day) }) {
//                                            Circle().fill(Color.blue)
//                                        } else {
//                                            Circle().fill(Color.gray.opacity(0.15))
//                                        }
//                                        
//                                        if isSelected {
//                                            Circle()
//                                                .strokeBorder(.white, lineWidth: 2)
//                                        }
//                                    }
//                                )
//                                .onTapGesture { selectedDate = day }
//                        }
//                    }
//                }
//                .padding(.vertical, 8)
//                .frame(maxWidth: 360)
//                
//                // MARK: Task Summary
//                VStack{
//                    Text("Learning Swift")
//                        .font(.title3.bold())
//                        .foregroundStyle(.white)
//                    
//                    HStack(spacing: 16) {
//                        Label("3 Days Learned", systemImage: "flame.fill")
//                            .font(.subheadline.bold())
//                            .padding(.horizontal, 18)
//                            .padding(.vertical, 10)
//                            .background(Color.orange.opacity(0.9))
//                            .clipShape(RoundedRectangle(cornerRadius: 12))
//                            .foregroundColor(.white)
//                        
//                        Label("1 Day Freezed", systemImage: "cube.transparent.fill")
//                            .font(.subheadline.bold())
//                            .padding(.horizontal, 18)
//                            .padding(.vertical, 10)
//                            .background(Color.blue.opacity(0.8))
//                            .clipShape(RoundedRectangle(cornerRadius: 12))
//                            .foregroundColor(.white)
//                    }
//                }
//            }
//            .frame(width: 365, height: 254) // match glass frame
//            .padding()
//            .sheet(isPresented: $showMonthYearPicker) {
//                MonthYearPickerView(selectedDate: $currentWeekStart)
//            }}}
//
//
//    // MARK: - Change Week
//    func changeWeek(by value: Int) {
//        if let newWeek = Calendar.current.date(byAdding: .weekOfYear, value: value, to: currentWeekStart) {
//            currentWeekStart = newWeek
//        }
//    }
//
//}
//
//// MARK: - Extensions
//extension Calendar {
//    func startOfWeek(for date: Date) -> Date {
//        let comps = dateComponents([.yearForWeekOfYear, .weekOfYear], from: date)
//        return self.date(from: comps)!
//    }
//    
//    func generateDates(from startDate: Date, count: Int) -> [Date] {
//        (0..<count).compactMap { date(byAdding: .day, value: $0, to: startDate) }
//    }
//}
//
//extension Date {
//    var shortWeekday: String {
//        let f = DateFormatter()
//        f.dateFormat = "E"
//        return f.string(from: self)
//    }
//    
//    var dayNumber: String {
//        let f = DateFormatter()
//        f.dateFormat = "d"
//        return f.string(from: self)
//    }
//    
//    func formatted(_ format: String) -> String {
//        let f = DateFormatter()
//        f.dateFormat = format
//        return f.string(from: self)
//    }
//}
//
//#Preview {
//    WeeklyProgressCalendarView()
//}
//
////    struct NativeCalendarFallback: View {
////        @State private var selectedDate = Date()
////
////        var body: some View {
////            MultiDatePicker(
////                
////                "Select a date",
////                selection: $selectedDate,
////                displayedComponents: [.date]
////            )
////            .frame(width: 365,height: 254)
////            .datePickerStyle(.graphical) // looks like the iOS calendar
////            .padding()
////        }
////    }
////#Preview {
////    NativeCalendarFallback()
////}
