import Foundation
import SwiftUI

enum WeightUnit: String, Codable, CaseIterable, Identifiable {
    case kg = "kg"
    case lbs = "lbs"
    
    var id: String { rawValue }
    
    static func convert(weightKg: Double, to unit: WeightUnit) -> Double {
        switch unit {
        case .kg:
            return weightKg
        case .lbs:
            return weightKg * 2.20462
        }
    }
    
    static func toKg(weight: Double, from unit: WeightUnit) -> Double {
        switch unit {
        case .kg:
            return weight
        case .lbs:
            return weight / 2.20462
        }
    }
}

enum DogGender: String, Codable, CaseIterable, Identifiable {
    case male = "Male"
    case female = "Female"
    
    var id: String { rawValue }
    
    var iconName: String {
        switch self {
        case .male: return "figure.stand"
        case .female: return "figure.stand.dress"
        }
    }
    
    var tintColor: Color {
        switch self {
        case .male: return DogTheme.primaryBlue
        case .female: return DogTheme.salmonPink
        }
    }
    
    var backgroundColor: Color {
        switch self {
        case .male: return DogTheme.softBlue
        case .female: return DogTheme.softSalmonPink
        }
    }
}

enum HabitCategory: String, Codable, CaseIterable, Identifiable {
    case walk = "Walk & Exercise"
    case nutrition = "Food & Water"
    case medication = "Medication"
    case hygiene = "Grooming & Teeth"
    case wellness = "Play & Wellness"
    
    var id: String { rawValue }
    
    var iconName: String {
        switch self {
        case .walk: return "figure.walk"
        case .nutrition: return "fork.knife"
        case .medication: return "pills.fill"
        case .hygiene: return "sparkles"
        case .wellness: return "heart.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .walk: return DogTheme.primaryGreen
        case .nutrition: return DogTheme.primaryBlue
        case .medication: return DogTheme.purpleAccent
        case .hygiene: return DogTheme.tealAccent
        case .wellness: return DogTheme.salmonPink
        }
    }
}

struct HabitComment: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var date: Date = Date()
    var text: String
}

struct DailyHabit: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var title: String
    var category: HabitCategory
    var targetFrequency: String = "Once Daily"
    var completedDateStrings: [String] = [] // format: yyyy-MM-dd
    var notes: String = "" // Instructions / guidelines
    var comments: [HabitComment] = []
    
    var targetCountPerDay: Int {
        if targetFrequency.contains("3x") {
            return 3
        } else if targetFrequency.contains("2x") {
            return 2
        }
        return 1
    }
    
    static func dateKey(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter.string(from: date)
    }
    
    static func date(from key: String) -> Date? {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter.date(from: key)
    }
    
    func completedCount(on date: Date = Date()) -> Int {
        let key = DailyHabit.dateKey(from: date)
        return completedDateStrings.filter { $0 == key }.count
    }
    
    func isCompleted(on date: Date = Date()) -> Bool {
        return completedCount(on: date) >= targetCountPerDay
    }
    
    mutating func toggleCompletion(for date: Date = Date()) {
        let key = DailyHabit.dateKey(from: date)
        let current = completedCount(on: date)
        if current >= targetCountPerDay {
            completedDateStrings.removeAll { $0 == key }
        } else {
            completedDateStrings.append(key)
        }
    }
    
    mutating func addComment(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        comments.append(HabitComment(text: trimmed))
    }
}

struct WeightLog: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var date: Date
    var weight: Double // stored in kg
    var notes: String = ""
    
    func formatted(for unit: WeightUnit) -> String {
        let val = WeightUnit.convert(weightKg: weight, to: unit)
        return String(format: "%.1f %@", val, unit.rawValue)
    }
    
    func value(for unit: WeightUnit) -> Double {
        WeightUnit.convert(weightKg: weight, to: unit)
    }
}

struct VetVisit: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var date: Date
    var reason: String
    var clinicName: String
    var notes: String = ""
    var nextDueDate: Date?
}

struct Medication: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var name: String
    var dosage: String
    var frequency: String = "Once Daily"
    var isActive: Bool = true
    var completedDateStrings: [String] = [] // format: yyyy-MM-dd
    var givenDates: [Date] = []
    var lastGivenDate: Date? = nil
    var nextDueDate: Date? = nil
    
    enum CodingKeys: String, CodingKey {
        case id, name, dosage, frequency, isActive, completedDateStrings, givenDates, lastGivenDate, nextDueDate
    }
    
    init(
        id: UUID = UUID(),
        name: String,
        dosage: String,
        frequency: String = "Once Daily",
        isActive: Bool = true,
        completedDateStrings: [String] = [],
        givenDates: [Date] = [],
        lastGivenDate: Date? = nil,
        nextDueDate: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.dosage = dosage
        self.frequency = frequency
        self.isActive = isActive
        self.completedDateStrings = completedDateStrings
        
        var resolvedGivenDates = givenDates
        var resolvedLastGiven = lastGivenDate ?? resolvedGivenDates.max()
        if resolvedLastGiven == nil,
           let latestKey = completedDateStrings.sorted().last,
           let parsedDate = DailyHabit.date(from: latestKey) {
            resolvedLastGiven = parsedDate
        }
        if let last = resolvedLastGiven, resolvedGivenDates.isEmpty {
            resolvedGivenDates = [last]
        }
        
        self.givenDates = resolvedGivenDates
        self.lastGivenDate = resolvedLastGiven
        
        let targetPerDay = Medication.targetCount(for: frequency)
        if let explicitNext = nextDueDate {
            self.nextDueDate = explicitNext
        } else if frequency == "As Needed" {
            self.nextDueDate = nil
        } else if let last = resolvedLastGiven {
            let todayKey = DailyHabit.dateKey(from: last)
            let countOnLast = completedDateStrings.filter { $0 == todayKey }.count
            if targetPerDay > 1 && Calendar.current.isDateInToday(last) && countOnLast < targetPerDay {
                self.nextDueDate = Calendar.current.startOfDay(for: last)
            } else {
                self.nextDueDate = Medication.calculateNextDueDate(from: last, frequency: frequency)
            }
        } else {
            self.nextDueDate = Calendar.current.startOfDay(for: Date())
        }
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let id = try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        let name = try container.decode(String.self, forKey: .name)
        let dosage = try container.decodeIfPresent(String.self, forKey: .dosage) ?? ""
        let frequency = try container.decodeIfPresent(String.self, forKey: .frequency) ?? "Once Daily"
        let isActive = try container.decodeIfPresent(Bool.self, forKey: .isActive) ?? true
        let completedDateStrings = try container.decodeIfPresent([String].self, forKey: .completedDateStrings) ?? []
        let givenDates = try container.decodeIfPresent([Date].self, forKey: .givenDates) ?? []
        let lastGivenDate = try container.decodeIfPresent(Date.self, forKey: .lastGivenDate)
        let nextDueDate = try container.decodeIfPresent(Date.self, forKey: .nextDueDate)
        
        self.init(
            id: id,
            name: name,
            dosage: dosage,
            frequency: frequency,
            isActive: isActive,
            completedDateStrings: completedDateStrings,
            givenDates: givenDates,
            lastGivenDate: lastGivenDate,
            nextDueDate: nextDueDate
        )
    }
    
    static func targetCount(for frequency: String) -> Int {
        if frequency.contains("3x") {
            return 3
        } else if frequency.contains("2x") {
            return 2
        }
        return 1
    }
    
    static func calculateNextDueDate(from date: Date, frequency: String) -> Date? {
        let calendar = Calendar.current
        let baseDay = calendar.startOfDay(for: date)
        switch frequency {
        case "Once Daily", "2x a Day", "3x a Day":
            return calendar.date(byAdding: .day, value: 1, to: baseDay)
        case "Weekly":
            return calendar.date(byAdding: .day, value: 7, to: baseDay)
        case "Monthly":
            return calendar.date(byAdding: .month, value: 1, to: baseDay)
        case "As Needed":
            return nil
        default:
            return calendar.date(byAdding: .day, value: 1, to: baseDay)
        }
    }
    
    var targetCountPerDay: Int {
        Medication.targetCount(for: frequency)
    }
    
    func completedCount(on date: Date = Date()) -> Int {
        let key = DailyHabit.dateKey(from: date)
        return completedDateStrings.filter { $0 == key }.count
    }
    
    func isCompleted(on date: Date = Date()) -> Bool {
        return completedCount(on: date) >= targetCountPerDay
    }
    
    /// Returns true if this active medication is due on or before the given date.
    func isDue(on date: Date = Date()) -> Bool {
        guard isActive else { return false }
        let calendar = Calendar.current
        let checkDay = calendar.startOfDay(for: date)
        
        if let due = nextDueDate {
            return calendar.startOfDay(for: due) <= checkDay
        }
        if frequency == "As Needed" {
            return false
        }
        if let last = lastGivenDate,
           let computedNext = Medication.calculateNextDueDate(from: last, frequency: frequency) {
            return calendar.startOfDay(for: computedNext) <= checkDay
        }
        return true
    }
    
    /// Returns true if this medication should appear in Today's Healthy Routine (either due now or completed earlier today).
    func isIncludedInRoutine(on date: Date = Date()) -> Bool {
        guard isActive else { return false }
        if isDue(on: date) {
            return true
        }
        if frequency != "As Needed" && completedCount(on: date) > 0 {
            return true
        }
        return false
    }
    
    mutating func toggleCompletion(for date: Date = Date()) {
        let calendar = Calendar.current
        let key = DailyHabit.dateKey(from: date)
        let current = completedCount(on: date)
        
        if current >= targetCountPerDay {
            // Undo doses recorded on this day
            completedDateStrings.removeAll { $0 == key }
            givenDates.removeAll { calendar.isDate($0, inSameDayAs: date) }
            lastGivenDate = givenDates.max()
            
            if frequency == "As Needed" {
                nextDueDate = nil
            } else if let prev = lastGivenDate,
                      let candidate = Medication.calculateNextDueDate(from: prev, frequency: frequency) {
                let todayStart = calendar.startOfDay(for: date)
                nextDueDate = calendar.startOfDay(for: candidate) > todayStart ? todayStart : candidate
            } else {
                nextDueDate = calendar.startOfDay(for: date)
            }
        } else {
            // Record a dose given now
            completedDateStrings.append(key)
            givenDates.append(date)
            lastGivenDate = givenDates.max() ?? date
            
            if frequency == "As Needed" {
                nextDueDate = nil
            } else if completedCount(on: date) >= targetCountPerDay {
                nextDueDate = Medication.calculateNextDueDate(from: date, frequency: frequency)
            } else {
                nextDueDate = calendar.startOfDay(for: date)
            }
        }
    }
    
    var lastGivenDisplayString: String {
        guard let last = lastGivenDate else {
            return "Not given yet"
        }
        let calendar = Calendar.current
        if calendar.isDateInToday(last) {
            return "Today, \(last.formatted(date: .omitted, time: .shortened))"
        } else if calendar.isDateInYesterday(last) {
            return "Yesterday, \(last.formatted(date: .omitted, time: .shortened))"
        } else {
            return last.formatted(date: .abbreviated, time: .shortened)
        }
    }
    
    func nextDueStatus(relativeTo referenceDate: Date = Date()) -> (label: String, isOverdue: Bool, isDueToday: Bool) {
        if !isActive {
            return ("Paused", false, false)
        }
        if frequency == "As Needed" && nextDueDate == nil {
            return ("As needed", false, false)
        }
        guard let due = nextDueDate else {
            return ("Due today", false, true)
        }
        let calendar = Calendar.current
        let refDay = calendar.startOfDay(for: referenceDate)
        let dueDay = calendar.startOfDay(for: due)
        let daysDiff = calendar.dateComponents([.day], from: refDay, to: dueDay).day ?? 0
        
        if daysDiff < 0 {
            return ("Overdue • \(due.formatted(date: .abbreviated, time: .omitted))", true, true)
        } else if daysDiff == 0 {
            let count = completedCount(on: referenceDate)
            if targetCountPerDay > 1 && count > 0 && count < targetCountPerDay {
                return ("Later today (\(count)/\(targetCountPerDay))", false, true)
            }
            return ("Due today", false, true)
        } else if daysDiff == 1 {
            return ("Tomorrow", false, false)
        } else if daysDiff <= 14 {
            return ("\(due.formatted(date: .abbreviated, time: .omitted)) (in \(daysDiff)d)", false, false)
        } else {
            return (due.formatted(date: .abbreviated, time: .omitted), false, false)
        }
    }
}

struct Dog: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var name: String
    var breed: String
    var birthDate: Date
    var gender: DogGender
    var weightKg: Double
    var iconName: String = "pawprint.fill"
    var avatarColorHex: String = "#28A745"
    var photoData: Data? = nil
    var microchipId: String = ""
    var allergies: [String] = []
    var dailyHabits: [DailyHabit] = []
    var weightLogs: [WeightLog] = []
    var vetVisits: [VetVisit] = []
    var medications: [Medication] = []
    
    var ageString: String {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month], from: birthDate, to: Date())
        let years = components.year ?? 0
        let months = components.month ?? 0
        
        if years > 0 {
            if months > 0 {
                return "\(years) yr\(years == 1 ? "" : "s") \(months) mo"
            }
            return "\(years) yr\(years == 1 ? "" : "s")"
        } else {
            return "\(max(1, months)) mo\(months == 1 ? "" : "s")"
        }
    }
    
    var avatarColor: Color {
        Color(hex: avatarColorHex) ?? DogTheme.primaryGreen
    }
    
    var activeMedications: [Medication] {
        medications.filter { $0.isActive }
    }
    
    /// Medications that are due today (or already completed earlier today) and belong in today's routine.
    var dueMedicationsForToday: [Medication] {
        let today = Date()
        return medications
            .filter { $0.isIncludedInRoutine(on: today) }
            .sorted { m1, m2 in
                let c1 = m1.isCompleted(on: today)
                let c2 = m2.isCompleted(on: today)
                if c1 != c2 {
                    return !c1 && c2
                }
                return false
            }
    }
    
    var todayHabitsCompletedCount: Int {
        dailyHabits.filter { $0.isCompleted(on: Date()) }.count
    }
    
    var todayMedicationsCompletedCount: Int {
        dueMedicationsForToday.filter { $0.isCompleted(on: Date()) }.count
    }
    
    var todayTotalTargetSteps: Int {
        let habitSteps = dailyHabits.reduce(0) { $0 + $1.targetCountPerDay }
        let medSteps = dueMedicationsForToday.reduce(0) { $0 + $1.targetCountPerDay }
        return habitSteps + medSteps
    }
    
    var todayCompletedSteps: Int {
        let habitDone = dailyHabits.reduce(0) { $0 + min($1.completedCount(on: Date()), $1.targetCountPerDay) }
        let medDone = dueMedicationsForToday.reduce(0) { $0 + min($1.completedCount(on: Date()), $1.targetCountPerDay) }
        return habitDone + medDone
    }
    
    var todayHabitProgress: Double {
        guard todayTotalTargetSteps > 0 else { return 0.0 }
        return Double(todayCompletedSteps) / Double(todayTotalTargetSteps)
    }
    
    var isFullyCaredForToday: Bool {
        guard todayTotalTargetSteps > 0 else { return true }
        return todayCompletedSteps >= todayTotalTargetSteps
    }
    
    /// Habits sorted so that completed habits for the given date appear at the bottom
    func sortedDailyHabits(for date: Date = Date()) -> [DailyHabit] {
        dailyHabits.sorted { h1, h2 in
            let c1 = h1.isCompleted(on: date)
            let c2 = h2.isCompleted(on: date)
            if c1 != c2 {
                return !c1 && c2 // uncompleted first, completed at the bottom
            }
            return false // preserve relative order
        }
    }
    
    var latestWeight: Double {
        if let latest = weightLogs.sorted(by: { $0.date > $1.date }).first {
            return latest.weight
        }
        return weightKg
    }
    
    func displayWeight(for unit: WeightUnit) -> Double {
        WeightUnit.convert(weightKg: latestWeight, to: unit)
    }
    
    func formattedWeight(for unit: WeightUnit) -> String {
        let val = displayWeight(for: unit)
        return String(format: "%.1f %@", val, unit.rawValue)
    }
}

// Color hex helper
extension Color {
    init?(hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")
        
        var rgb: UInt64 = 0
        guard Scanner(string: hexSanitized).scanHexInt64(&rgb) else { return nil }
        
        let red = Double((rgb & 0xFF0000) >> 16) / 255.0
        let green = Double((rgb & 0x00FF00) >> 8) / 255.0
        let blue = Double(rgb & 0x0000FF) / 255.0
        
        self.init(red: red, green: green, blue: blue)
    }
    
    func toHex() -> String {
        let uic = UIColor(self)
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        uic.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        return String(format: "#%02lX%02lX%02lX",
                      lroundf(Float(red * 255)),
                      lroundf(Float(green * 255)),
                      lroundf(Float(blue * 255)))
    }
}
