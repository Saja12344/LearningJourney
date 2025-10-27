//
//  NewGoalView.swift
//  LearningJourney
//
//  Created by saja khalid on 05/05/1447 AH.
//

import SwiftUI
import Combine

// MARK: - ViewModel
final class NewGoalViewModel: ObservableObject {
    @Published var goal: String = "Swift"
    @Published var selectedButton: String = "Month"

    func selectPeriod(_ title: String) {
        selectedButton = title
    }

    func save() {
        // احفظي الهدف هنا
    }
}

// MARK: - Button Style (Capsule, darker orange + softer border on press)
fileprivate struct PeriodButtonStyle: ButtonStyle {
    var isSelected: Bool

    private let darkOrange  = Color(red: 0.65, green: 0.22, blue: 0.00)
    private let gold1       = Color(red: 1.00, green: 0.90, blue: 0.55)
    private let gold2       = Color(red: 1.00, green: 0.78, blue: 0.25)

    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed

        return configuration.label
            .font(.system(size: 17, weight: .semibold))
            .foregroundColor(.white)
            .frame(width: 97, height: 48)
            .background(
                RoundedRectangle(cornerRadius: 100)
                    .fill(isSelected ? darkOrange : Color.white.opacity(0.10))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 100)
                    .stroke(
                        isSelected
                        ? LinearGradient(
                            gradient: Gradient(stops: [
                                .init(color: gold1.opacity(pressed ? 0.15 : 0.25), location: 0.0),
                                .init(color: gold2.opacity(pressed ? 0.35 : 0.90), location: 0.5),
                                .init(color: gold1.opacity(pressed ? 0.35 : 0.75), location: 1.0)
                            ]),
                            startPoint: .topLeading, endPoint: .bottomTrailing
                          )
                        : LinearGradient(
                            colors: [
                                .white.opacity(pressed ? 0.15 : 0.35),
                                .white.opacity(pressed ? 0.03 : 0.06)
                            ],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                          ),
                        lineWidth: isSelected ? 1.4 : 1
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 100)
                    .fill(
                        LinearGradient(
                            colors: [.white.opacity(pressed ? 0.06 : 0.12), .clear],
                            startPoint: .top, endPoint: .center
                        )
                    )
                    .padding(.horizontal, 2)
                    .padding(.vertical, 1)
                    .allowsHitTesting(false)
            )
            .shadow(
                color: (isSelected ? Color.orange.opacity(pressed ? 0.12 : 0.22) : .clear),
                radius: pressed ? 3 : 5, x: 0, y: pressed ? 0.5 : 1.5
            )
            .scaleEffect(pressed ? 0.985 : 1)
            .animation(.easeInOut(duration: 0.12), value: pressed)
            .glassEffect(.regular.interactive().tint(.black.opacity(0.08)))
    }
}

// MARK: - View
struct NewGoalView: View {
    @ObservedObject var viewModel: NewGoalViewModel
    @Environment(\.colorScheme) private var scheme
    @State private var showConfirm = false   // ← الكارد

    var body: some View {
        ZStack {
            // خلفية سوداء مثبتة
            Color.black.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {   // زودنا spacing الأساسي

                    // ===== الهيدر (بدون خط تحته) =====
                    ZStack {
                        HStack {
                            // السهم القلاسي — أقصى اليسار
                            Button(action: {
                                // dismiss()
                            }) {
                                ZStack {
                                    Circle()
                                        .fill(.ultraThinMaterial)
                                        .overlay(Circle().fill(Color.black.opacity(0.20)))
                                        .overlay(Circle().stroke(Color.white.opacity(0.22), lineWidth: 1))
                                        .overlay(
                                            Circle().fill(
                                                LinearGradient(colors: [.white.opacity(0.16), .clear],
                                                               startPoint: .top, endPoint: .center)
                                            )
                                        )
                                    Image(systemName: "chevron.left")
                                        .foregroundColor(.white)
                                        .font(.system(size: 20, weight: .medium))
                                }
                                .frame(width: 50, height: 50)
                                .glassEffect(.regular.interactive().tint(.black.opacity(0.10)))
                            }
                            .padding(.leading, 1)

                            Spacer()

                            // زر الصح — أقصى اليمين
                            Button(action: {
                                // بدّلنا: افتحي الكارد بدل الحفظ المباشر
                                withAnimation(.spring(response: 0.25, dampingFraction: 0.9)) {
                                    showConfirm = true
                                }
                            }) {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.white)
                                    .font(.system(size: 20, weight: .medium))
                                    .frame(width: 50, height: 50)
                                    .background(
                                        Circle().fill(Color(red: 0.65, green: 0.22, blue: 0.00))
                                    )
                                    .overlay(
                                        Circle()
                                            .stroke(
                                                LinearGradient(
                                                    colors: [.yellow.opacity(0.45), .orange.opacity(0.65)],
                                                    startPoint: .topLeading, endPoint: .bottomTrailing
                                                ),
                                                lineWidth: 1.2
                                            )
                                    )
                                    .shadow(color: .orange.opacity(0.20), radius: 5, x: 0, y: 2)
                                    .glassEffect(.regular.interactive())
                            }
                        }

                        // العنوان بالنص وأكبر شوي
                        Text("Learning Goal")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.white)
                            .shadow(color: .black.opacity(0.55), radius: 1, x: 0, y: 0.5)
                    }
                    .padding(.horizontal)
                    .padding(.top, 12)      // نزلنا الهيدر شوي
                    .frame(height: 56)
                    .padding(.bottom, 16)   // مسافة بين الهيدر وما تحته (بدون خط)

                    // ===== باقي الصفحة (تباعد أريح) =====
                    Text("I want to learn")
                        .font(.system(size: 22))
                        .foregroundColor(.white)

                    TextField("Swift", text: $viewModel.goal)
                        .textInputAutocapitalization(.never)
                        .disableAutocorrection(true)
                        .foregroundColor(Color.white.opacity(0.55)) // شفاف شوي
                        .overlay(
                            Rectangle()
                                .frame(height: 1)
                                .foregroundColor(.white.opacity(0.18))
                                .padding(.top, 10),
                            alignment: .bottom
                        )
                        .padding(.bottom, 24)
                    
                    Text("I want to learn it in a")
                        .font(.system(size: 22))
                        .foregroundColor(.white)
                        .padding(.bottom, 6)

                    HStack(spacing: 16) {
                        ForEach(["Week", "Month", "Year"], id: \.self) { title in
                            let isSelected = viewModel.selectedButton == title

                            Button(title) {
                                withAnimation(.easeInOut(duration: 0.15)) {
                                    viewModel.selectPeriod(title)
                                }
                            }
                            .buttonStyle(PeriodButtonStyle(isSelected: isSelected))
                        }
                    }
                    .padding(.bottom, 40)
                }
                .padding(.horizontal)
                .padding(.top, 8)
            }

            // ===== Overlay: Confirm Card =====
            if showConfirm {
                // خلفية معتمة
                Color.black.opacity(0.35)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(.spring(response: 0.25, dampingFraction: 0.95)) {
                            showConfirm = false
                        }
                    }

                // الكارد
                VStack(spacing: 14) {
                    Text("Update Learning goal")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)

                    Text("If you update now, your streak will start over.")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.85))
                        .multilineTextAlignment(.center)

                    HStack(spacing: 12) {
                        // Dismiss (رمادي قلاسي)
                        Button("Dismiss") {
                            withAnimation(.spring(response: 0.25, dampingFraction: 0.95)) {
                                showConfirm = false
                            }
                        }
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(width: 120, height: 48)
                        .background(
                            Capsule()
                                .fill(Color.white.opacity(0.08))
                                .overlay(Capsule().stroke(Color.white.opacity(0.18), lineWidth: 1))
                        )
                        .glassEffect(.regular.interactive().tint(.black.opacity(0.10)))

                        // Update (برتقالي)
                        Button("Update") {
                            viewModel.save()
                            withAnimation(.spring(response: 0.25, dampingFraction: 0.95)) {
                                showConfirm = false
                            }
                        }
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(width: 120, height: 48)
                        .background(
                            Capsule()
                                .fill(Color(red: 0.80, green: 0.33, blue: 0.00))
                                .overlay(Capsule().stroke(Color.orange.opacity(0.25), lineWidth: 0.8))
                        )
                        .shadow(color: .orange.opacity(0.18), radius: 4, x: 0, y: 1)
                        .glassEffect(.regular.interactive().tint(.black.opacity(0.06)))
                    }
                }
                .padding(.vertical, 18)
                .padding(.horizontal, 16)
                .background(Color.white.opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: 20).stroke(Color.white.opacity(0.10), lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .padding(.horizontal, 20)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
            // ===== End Overlay =====
        }
    }
}

// MARK: - Preview
struct NewGoalView_Previews: PreviewProvider {
    static var previews: some View {
        NewGoalView(viewModel: NewGoalViewModel())
            .environment(\.colorScheme, .dark)
    }
}
