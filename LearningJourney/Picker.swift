//
//  Picker.swift
//  LearningJourney
//
//  Created by saja khalid on 28/04/1447 AH.
//

import SwiftUI
struct MonthYearPickerView: View {
    @Binding var selectedDate: Date
    
    let months = Calendar.current.monthSymbols
    let years: [Int] = Array(2000...2100)
    
    @State private var selectedMonth: Int
    @State private var selectedYear: Int

    init(selectedDate: Binding<Date>) {
        _selectedDate = selectedDate
        let comps = Calendar.current.dateComponents([.month, .year], from: selectedDate.wrappedValue)
        _selectedMonth = State(initialValue: (comps.month ?? 1) - 1)
        _selectedYear = State(initialValue: comps.year ?? 2025)
    }

    var body: some View {
        ZStack {
            // Glass effect أصلي
            Color.black.opacity(0.25) // Dark overlay
                .ignoresSafeArea()
                .background(.ultraThinMaterial) // Material gives blur
            
            HStack(spacing: 0) {
                Picker("", selection: $selectedMonth) {
                    ForEach(0..<months.count, id: \.self) { index in
                        Text(months[index]).tag(index)
                    }
                }
                .pickerStyle(WheelPickerStyle())
                .frame(maxWidth: .infinity)
                
                Picker("", selection: $selectedYear) {
                    ForEach(years, id: \.self) { year in
                        Text("\(year)").tag(year)
                    }
                }
                .pickerStyle(WheelPickerStyle())
                .frame(maxWidth: .infinity)
            }
            .frame(height: 300)
            .onChange(of: selectedMonth) { _ in updateDate() }
            .onChange(of: selectedYear) { _ in updateDate() }
        }
    }

    func updateDate() {
        let comps = DateComponents(year: selectedYear, month: selectedMonth + 1)
        if let newDate = Calendar.current.date(from: comps) {
            selectedDate = newDate
        }
    }
}
