//
//  MainView.swift
//  LearningJourney
//
//  Created by saja khalid on 02/05/1447 AH.
//

import SwiftUI
import Combine

struct MainView: View {
    @State private var learnedState: LearnedState = .notLearned
    @State private var isFreezeButtonPressed = false
    @StateObject var manager: StreakManager
    @Binding var showMonthPicker: Bool
    let learningTopic: String // 👈 خليها ثابتة هنا (مو State ولا Binding)

//    @Published var learnedDates: Set<Date> = []
//    @Published var freezedDates: Set<Date> = []
//
//    let isLearned = manager.learnedDates.contains(day)


      // ✅ نسمح بتمرير المانجر من الشاشة السابقة
      // وإذا ما انمرّر، نستخدم القيمة الافتراضية (أسبوع)

    
    @MainActor
    init(manager: StreakManager = StreakManager(duration: .week),
         showMonthPicker: Binding<Bool> = .constant(false),
         learningTopic: String

){
        _manager = StateObject(wrappedValue: manager)
        _showMonthPicker = showMonthPicker
        self.learningTopic = learningTopic // ✅ الآن تمام

   
    }



    enum LearnedState { case notLearned, learned, freezed }

    

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()
                
                VStack(spacing: 18) {
                    CalendarCardView(manager: manager, learningTopic: learningTopic)
                    
                    
                    // MARK: Big Circle
                    Button(action: handleCircleTap) {
                        
                        ZStack {
                            Circle()
                            
                            //                            manager.markAsLearned(date: Date())
                                .fill(bigCircleFill(for: learnedState))
                                .overlay(Circle().stroke(bigCircleStroke(for: learnedState), lineWidth: 1.5))
                            
                                .frame(width: 270, height: 270)
                            
                            Text(bigCircleTitle(for: learnedState))
                                .font(.system(size: 40, weight: .bold))
                                .foregroundColor(bigCircleText(for: learnedState))
                                .multilineTextAlignment(.center)
                        }
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 25)
                    
                    // MARK: Freeze Button
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) { isFreezeButtonPressed.toggle() }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                            isFreezeButtonPressed = false
                            manager.toggleFreeze() // ⚡️ نعدل على الـ manager مباشرة
                            learnedState = .freezed // ⚡️ تحديث الحالة للدائرة
                            
                        }
                    } label: {
                        Text("Log as Freezed")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 300)
                            .padding(.vertical, 14)
                            .background(isFreezeButtonPressed ? Gradients.freezePressed : Gradients.freezeNormal)
                            .clipShape(Capsule())
                            .overlay(Capsule().stroke(Gradients.capsuleStroke, lineWidth: 1.2))
                        
                    }
                    
                    .disabled(manager.isFreezeDisabled)
                    .opacity(manager.isFreezeDisabled ? 0.5 : 1)
                    
                    Text("\(manager.freezesUsed) out of \(manager.maxFreezes) Freezes used")
                        .font(.system(size: 13))
                        .foregroundColor(.gray)
                        .padding(.bottom, 6)
                    
                    
                    Spacer()
                }
            }
            
         
        }
        
    }

    // MARK: - Actions
    private func handleCircleTap() {

        switch learnedState {
        case .notLearned:
            manager.markAsLearned()
            learnedState = .learned
        case .learned:
            learnedState = .notLearned
        case .freezed:
            manager.toggleFreeze()
            learnedState = .freezed
        }
    }

    // MARK: - Styles
    private func bigCircleFill(for state: LearnedState) -> LinearGradient {
        switch state {
        case .notLearned: return Gradients.learnDefault
        case .learned: return Gradients.learned
        case .freezed: return Gradients.freezed
        }
    }

    private func bigCircleStroke(for state: LearnedState) -> LinearGradient {
        switch state {
        case .notLearned: return Gradients.strokeDefault
        case .learned: return Gradients.strokeLearned
        case .freezed: return Gradients.strokeFreezed
        }
    }

    private func bigCircleText(for state: LearnedState) -> Color {
        switch state {
        case .notLearned: return .white
        case .learned: return .orange
        case .freezed: return Color(red: 0/255, green: 210/255, blue: 224/255)
        }
    }

    private func bigCircleTitle(for state: LearnedState) -> String {
        switch state {
        case .notLearned: return "Log as\nLearned"
        case .learned: return "Learned\nToday"
        case .freezed: return "Day\nFreezed"
        }
    }
    
}

#Preview { MainView(learningTopic: "") }
