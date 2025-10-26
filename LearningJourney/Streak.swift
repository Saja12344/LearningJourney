import Foundation
import Combine

class StreakManager: ObservableObject {
    // MARK: - Published Properties
    @Published var streakDays: Int = 0
    @Published var freezesUsed: Int = 0
    @Published var learnedDates: Set<Date> = []
    @Published var freezedDates: Set<Date> = []
    @Published var lastLoggedDate: Date? = nil
//    @Published var streakDays: [Date] = [] // الأيام اللي تعلم فيها المستخدم
     private var duration: Duration

    // MARK: - Constants
    enum Duration { case week, month, year }
//    private var duration: Duration
    
    private let timer = Timer.publish(every: 60, on: .main, in: .common).autoconnect()
    private let cal = Calendar.current
    private var lastRefreshDay: Date = Calendar.current.startOfDay(for: Date())

    init(duration: Duration = .week) {
         self.duration = duration
         loadData() // تحميل البيانات المناسبة حسب المدة
        observeTimers()

     }
     
    // MARK: - UserDefaults Keys
    private enum Key {
        static let learned = "learnedDates"
        static let freezed = "freezedDates"
        static let streak = "streakDays"
        static let used = "freezesUsed"
        static let last = "lastLoggedDate"
    }
    //
    private func observeTimers() {
          timer
              .sink { [weak self] _ in
                  guard let self = self else { return }
                  self.checkStreakExpiration() // check for last active in 32 hours
                  self.checkMidnightRefresh() // check is it 12 AM?
              }
              .store(in: &cancellables)
      }

    func checkStreakExpiration() {
          guard let last = lastLoggedDate else { return }
        //check for last active in 32 hours remove all
          if Date().timeIntervalSince(last) > 32 * 3600 {
              streakDays = 0
              learnedDates.removeAll()
              freezedDates.removeAll()
              freezesUsed = 0
              saveData()
          }
      }
    private func checkMidnightRefresh() {
            let currentDay = cal.startOfDay(for: Date())
            if currentDay > lastRefreshDay {
                objectWillChange.send()
                lastRefreshDay = currentDay
            }
        }


    // MARK: - Logic
      var maxFreezes: Int {
        switch duration {
        case .week: return 2
        case .month: return 8
        case .year: return 96
        }
    }
    
   static func durationFromString(_ period: String) -> Duration {
        switch period {
        case "Week": return .week
        case "Month": return .month
        case "Year": return .year
        default: return .week
        }}

    var isFreezeDisabled: Bool {
        let today = Calendar.current.startOfDay(for: Date())
        return freezesUsed >= maxFreezes || freezedDates.contains(today)
    }

    var today: Date { cal.startOfDay(for: .now) }

    // MARK: - Actions
    func markAsLearned() {
        let today = Calendar.current.startOfDay(for: Date())
        guard !learnedDates.contains(today) else { return }
        learnedDates.insert(today)
        freezedDates.remove(today)
        recomputeStreak()
        saveData()
    }


    func toggleFreeze() {
        let today = Calendar.current.startOfDay(for: Date())
        
        // إذا اليوم متجمد بالفعل أو تجاوز الحد الأقصى للفريز → نوقف
        guard !freezedDates.contains(today) else { return }
        guard !isFreezeDisabled else { return }

        // إذا اليوم متعلم مسبقًا → نحذفه ونحدث الستريك
        if learnedDates.contains(today) {
            learnedDates.remove(today)
            recomputeStreak()
        }

        // إضافة اليوم للفريز وزيادة العداد
        freezedDates.insert(today)
        freezesUsed += 1
        
        // تحديث تاريخ آخر نشاط
        lastLoggedDate = Date()
        
        // حفظ البيانات
        saveData()
    }



    func unfreezeDay() {
        if freezedDates.contains(today) && freezesUsed > 0 {
            freezedDates.remove(today)
            freezesUsed -= 1
            saveData()
        }
    }

    // MARK: - Streak
//    func recomputeStreak() {
//        let dates = learnedDates.map { cal.startOfDay(for: $0) }.sorted()
//        guard !dates.isEmpty else { streakDays = 0; return }
//        var count = 1
//        for i in 1..<dates.count {
//            let gap = cal.dateComponents([.day], from: dates[i - 1], to: dates[i]).day ?? 0
//            count = (gap == 1) ? (count + 1) : 1
//        }
//        streakDays = count
//    }
    func recomputeStreak() {
        // نجمع الأيام المتعلمة + الفريز
        let activeDays = learnedDates.union(freezedDates)
        let dates = activeDays.map { cal.startOfDay(for: $0) }.sorted()
        guard !dates.isEmpty else { streakDays = 0; return }

        var count = 1
        for i in 1..<dates.count {
            let gap = cal.dateComponents([.day], from: dates[i - 1], to: dates[i]).day ?? 0
            // نحافظ على الستريك إذا كان الفرق يوم أو أقل
            count = (gap <= 1) ? (count + 1) : 1
        }
        streakDays = count
    }
    private var cancellables = Set<AnyCancellable>()

    private func observeTimer() {
        timer
            .sink { [weak self] _ in
                self?.checkStreakExpiration()
            }
            .store(in: &cancellables)
    }

//
//    func checkStreakExpiration() {
//        guard let last = lastLoggedDate else { return }
//        if Date().timeIntervalSince(last) > 32 * 3600 {
//            streakDays = 0
//            saveData()
//        }
//    }

    // MARK: - Persistence
    private func saveData() {
        let encoder = JSONEncoder()
        let defaults = UserDefaults.standard
        defaults.set(try? encoder.encode(Array(learnedDates)), forKey: Key.learned)
        defaults.set(try? encoder.encode(Array(freezedDates)), forKey: Key.freezed)
        defaults.set(streakDays, forKey: Key.streak)
        defaults.set(freezesUsed, forKey: Key.used)
        if let lastLoggedDate { defaults.set(lastLoggedDate, forKey: Key.last) }
    }

    private func loadData() {
        let decoder = JSONDecoder()
        let defaults = UserDefaults.standard
        if let data = defaults.data(forKey: Key.learned),
           let decoded = try? decoder.decode([Date].self, from: data) {
            learnedDates = Set(decoded)
        }
        if let data = defaults.data(forKey: Key.freezed),
           let decoded = try? decoder.decode([Date].self, from: data) {
            freezedDates = Set(decoded)
        }
        streakDays = defaults.integer(forKey: Key.streak)
        freezesUsed = defaults.integer(forKey: Key.used)
        lastLoggedDate = defaults.object(forKey: Key.last) as? Date
        recomputeStreak()
    }
}
