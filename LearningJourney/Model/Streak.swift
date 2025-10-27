import Foundation

struct Streak: Codable, Equatable {
    var learnedDates: Set<Date> = []
    var freezedDates: Set<Date> = []
    var streakDays: Int = 0
    var freezesUsed: Int = 0
    var lastLoggedDate: Date? = nil
}
