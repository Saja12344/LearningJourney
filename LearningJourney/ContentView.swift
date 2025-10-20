//
//  ContentView.swift
//  LearningJourney
//
//  Created by saja khalid on 24/04/1447 AH.
//


import SwiftUI

struct Onboarding: View {
    @State private var text = ""
    @State private var selectedPeriod: String? = "Week" // default selection
       let periods = ["Week", "Month", "Year"] // or ["أسبوع", "شهر", "سنة"]

    var body: some View {

        ZStack {
            // الخلفية السوداء
            Color.black.ignoresSafeArea()
            
            VStack {
                ZStack {
                    // 2️⃣ تأثير الزجاج الملون فوق الصورة
                    Circle()
                        .fill(Color(hex: "#613814").opacity(0.2))
                        .background(
                            Circle()
                                .fill(Color.black.opacity(80))
                                .blur(radius: 62)
                                .blendMode(.softLight)
                                .blendMode(.overlay) // الدمج مع الخلفية بدل ما يغطيها
                        )
                        .overlay(
                // ✨ الحافة (stroke) فيها لمعة خفيفة تعطي 3D
                            Circle()
                                .strokeBorder(
                                    LinearGradient(
                                        gradient: Gradient(colors: [
                                            Color.white.opacity(0.6), // لمعة فوق يسار
                                            Color.orange.opacity(0.3), // عمق أسفل يمين
                                            Color.black.opacity(0.2)   // ظل خفيف
                                        ]),
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 0.5
                                ))
                    // ظل خفيف من أسفل لرفع الشكل
                        .shadow(color: Color.black.opacity(0.4), radius: 10, x: 5, y: 8)
                    // لمعة داخلية ناعمة
                        .overlay(
                            Circle()
                                .stroke(Color.white.opacity(0.1), lineWidth: 0.5)
                                .blur(radius: 3)
                                .offset(x: -2, y: -2)
                                .mask(Circle())
                        )
                .frame(width: 109, height: 109)
                    // 3️⃣ الشعلة فوق كل شيء
                    Image(systemName: "flame.fill")
                        .font(.system(size: 36, weight: .bold))
                        .foregroundColor(Color(red: 255/255, green: 146/255, blue: 48/255))
                }
                .padding(.bottom,30)

                
                VStack(alignment: .leading) {
                    Text("Hello Learner")
                        .font(.largeTitle.bold())
                        .foregroundColor(.white)
                    
                    
                    Text("This app will help you learn everyday!")
                        .foregroundColor(.gray)
                        .padding(.bottom,30)
                    
                    Text("I want to learn ")
                        .foregroundColor(.white)
                        .font(.title3.bold())
                    ZStack(alignment: .leading) {
                        
                                   if text.isEmpty {
                                       Text("Wirte your goal here")
                                           .foregroundColor(Color.gray) // Placeholder رمادي
                                           .padding(.vertical, 8)
                                           .padding(.horizontal, 4)
                                   }
                                   
                                   TextField("", text: $text)
                                       .foregroundColor(.white) // النص أثناء الكتابة أبيض
                                       .padding(.vertical, 8)
                                       .padding(.horizontal, 4)
                               }

                               // الخط تحت
                               Rectangle()
                        .frame(height: 0.7)
                                   .foregroundColor(Color.gray.opacity(0.4))
                                   .padding(.bottom,30)

                    Text("I want to learn it in a ")
                        .padding(.bottom,8)
                        .foregroundColor(.white)
                        .font(.title3.bold())

                    
               

                                HStack(spacing: 8) {
                                    ForEach(periods, id: \.self) { period in
                                        Button(action: {
                                            selectedPeriod = period
                                        }) {
                                            Text(period)
                                          .fontWeight(.bold)
                                                .frame(width: 97, height: 48)
                                                .foregroundColor(selectedPeriod == period ? .white : .white)
                                                .glassEffect(
                                                    .clear
                                                        .tint(selectedPeriod == period ? Color(hex: "#FF9230").opacity(15)
                                                              : Color(hex: "#262626").opacity(0.40))
                                                    )
                                        }
                                        .buttonStyle(.plain)


                                    }
                         
                                }
                    Button("Start learning") {
                        // action هنا
                    }
                    .frame(width: 182, height: 48)
                    .fontWeight(.bold)
                    .foregroundColor(Color.white)

                    .glassEffect(.clear
                                    .tint(Color(hex: "#FF9230").opacity(15))
                                 
                          .interactive(),
                                 in: .capsule)
                    .padding(.top,150)
                    .padding(.horizontal,80)


                }
                        }
                    }
        
.padding(.horizontal)// الخلفية سوداء

.background(Color.black)
                   
                }
        
   

                    }
                


           
                   
                    

            
            
            // أداة مساعدة لتحويل كود HEX إلى Color
            extension Color {
                init(hex: String) {
                    let scanner = Scanner(string: hex)
                    _ = scanner.scanString("#")
                    var rgb: UInt64 = 0
                    scanner.scanHexInt64(&rgb)
                    let r = Double((rgb >> 16) & 0xFF) / 255.0
                    let g = Double((rgb >> 8) & 0xFF) / 255.0
                    let b = Double(rgb & 0xFF) / 255.0
                    self.init(red: r, green: g, blue: b)
                }
            }
            
            #Preview {
                Onboarding()
            }
        
