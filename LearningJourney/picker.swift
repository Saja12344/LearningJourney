////
////  picker.swift
////  LearningJourney
////
////  Created by saja khalid on 03/05/1447 AH.
////
//
//import Foundation
//import SwiftUI
//
//struct MonthYearPicker: View {
//    @Binding var selectedDate: Date
//    @State private var selectedMonth: Int
//    @State private var selectedYear: Int
//
//    private let months = Calendar.current.monthSymbols
//    private let years: [Int]
//
//    init(selectedDate: Binding<Date>, yearRange: ClosedRange<Int> = 2000...2030) {
//        self._selectedDate = selectedDate
//
//        let comps = Calendar.current.dateComponents([.year, .month], from: selectedDate.wrappedValue)
//        self._selectedMonth = State(initialValue: (comps.month ?? 1) - 1) // صفر based
//        self._selectedYear = State(initialValue: comps.year ?? Calendar.current.component(.year, from: Date()))
//        self.years = Array(yearRange)
//    }
//
//    var body: some View {
//        HStack(spacing: 0) {
//            // Month Picker
//            Picker("", selection: $selectedMonth) {
//                ForEach(0..<months.count, id: \.self) { index in
//                    Text(months[index]).tag(years)
//                }
//            }
//            .pickerStyle(WheelPickerStyle())
//            .frame(maxWidth: .infinity)
//            .clipped()
//
//            // Year Picker
//            Picker("", selection: $selectedYear) {
//                ForEach(years, id: \.self) { year in
//                    Text("\(year)").tag(year)
//                }
//            }
//            .pickerStyle(WheelPickerStyle())
//            .frame(maxWidth: .infinity)
//            .clipped()
//        }
//        .onChange(of: selectedMonth) { _ in updateDate() }
//        .onChange(of: selectedYear) { _ in updateDate() }
//    }
//    
//
//    private func updateDate() {
//        var comps = DateComponents()
//        comps.year = selectedYear
//        comps.month = selectedMonth + 1
//        comps.day = 1 // اليوم ثابت
//        if let newDate = Calendar.current.date(from: comps) {
//            selectedDate = newDate
//        }
//    }
//}
import SwiftUI

struct MonthYearPicker: View {
    @Binding var selectedDate: Date
    @State private var selectedMonth: Int
    @State private var selectedYear: Int

    private let months = Calendar.current.monthSymbols
    private let years: [Int]

    init(selectedDate: Binding<Date>, yearRange: ClosedRange<Int> = 2000...2030) {
        self._selectedDate = selectedDate

        let comps = Calendar.current.dateComponents([.year, .month], from: selectedDate.wrappedValue)
        self._selectedMonth = State(initialValue: (comps.month ?? 1) - 1) // صفر-based
        self._selectedYear = State(initialValue: comps.year ?? Calendar.current.component(.year, from: Date()))
        self.years = Array(yearRange)
    }

    var body: some View {
        HStack(spacing: 0) {
            // Month Picker
            Picker("", selection: $selectedMonth) {
                ForEach(0..<months.count, id: \.self) { index in
                    Text(months[index]).tag(index)
                }
            }
            .pickerStyle(WheelPickerStyle())
            .frame(maxWidth: .infinity)
            .clipped()

            // Year Picker
            Picker("", selection: $selectedYear) {
                ForEach(years, id: \.self) { year in
                    Text(String(format: "%d", year)) // ✅ يظهر بدون أي فواصل
                             .tag(year)
                }
            }
            .pickerStyle(WheelPickerStyle())
            
            .frame(maxWidth: .infinity)
            .clipped()
        }
//        .padding(8)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.07))
                .shadow(color: Color.black.opacity(0.3), radius: 3, x: 0, y: 2)
        )
        .onChange(of: selectedMonth) { _ in updateDate() }
        .onChange(of: selectedYear) { _ in updateDate() }
        .frame(height: 120) // حجم Wheel موحد
    }

    private func updateDate() {
        var comps = DateComponents()
        comps.year = selectedYear
        comps.month = selectedMonth + 1
        comps.day = 1 // اليوم ثابت دائماً
        if let newDate = Calendar.current.date(from: comps) {
            selectedDate = newDate
        }
    }
}
