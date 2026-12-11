import SwiftUI

// MARK: - Dates

enum Day {
    static func key(_ date: Date = Date()) -> String {
        let c = Calendar.current.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    static func last(_ count: Int, from date: Date = Date()) -> [Date] {
        (0..<count).reversed().compactMap { Calendar.current.date(byAdding: .day, value: -$0, to: date) }
    }

    static func weekday(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US")
        f.dateFormat = "EEE"
        return f.string(from: date)
    }

    static func isSameMonth(_ a: Date, _ b: Date) -> Bool {
        Calendar.current.isDate(a, equalTo: b, toGranularity: .month)
    }

    static func monthTitle(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US")
        f.dateFormat = "LLLL yyyy"
        return f.string(from: date)
    }
}

enum Leveling {
    static func start(of level: Int) -> Int { 30 * (level - 1) * level }

    static func level(for xp: Int) -> Int {
        var l = 1
        while start(of: l + 1) <= xp { l += 1 }
        return l
    }

    static func progress(for xp: Int) -> Double {
        let l = level(for: xp)
        let a = start(of: l)
        let b = start(of: l + 1)
        return Double(xp - a) / Double(max(1, b - a))
    }
}

// MARK: - Focus factory

enum BatchSize: Int, CaseIterable, Identifiable, Codable {
    case mini = 15, classic = 25, big = 45, grand = 60

    var id: Int { rawValue }
    var minutes: Int { rawValue }

    var name: String {
        switch self {
        case .mini: return "Mini batch"
        case .classic: return "Classic batch"
        case .big: return "Big batch"
        case .grand: return "Grand batch"
        }
    }

    var cookies: Int { rawValue / 5 }
}

struct FocusSession: Codable, Identifiable {
    var id = UUID()
    var start: Date
    var minutes: Int
    var label: String
    var completed: Bool
}

struct FocusTask: Codable, Identifiable, Hashable {
    var id = UUID()
    var title: String
    var done = false
    var created = Date()
}

struct Machine: Identifiable {
    let id: String
    let name: String
    let blurb: String
    let icon: String
    let color: Color
    let unlockMinutes: Int

    static let all: [Machine] = [
        Machine(id: "mixer", name: "Dough Mixer", blurb: "Where every batch begins.", icon: "tornado", color: .gingerLight, unlockMinutes: 0),
        Machine(id: "cutter", name: "Cookie Cutter", blurb: "Shapes your first hour of focus.", icon: "scissors", color: .candyBlue, unlockMinutes: 60),
        Machine(id: "icing", name: "Icing Robot", blurb: "Draws neat lines while you work.", icon: "pencil.and.outline", color: .icing, unlockMinutes: 180),
        Machine(id: "sprinkle", name: "Sprinkle Cannon", blurb: "Celebrates deep work streaks.", icon: "sparkles", color: .candyPink, unlockMinutes: 400),
        Machine(id: "ovens", name: "Twin Ovens", blurb: "Double the warmth, double the calm.", icon: "flame.fill", color: .candyRed, unlockMinutes: 800),
        Machine(id: "golden", name: "Golden Conveyor", blurb: "Reserved for true focus masters.", icon: "crown.fill", color: .gumdrop, unlockMinutes: 1500)
    ]
}

// MARK: - Lollipop words

struct WordJar: Identifiable, Hashable {
    let id: String
    let name: String
    let blurb: String
    let icon: String
    let hex: UInt32

    var color: Color { Color(hex: hex) }

    static let custom = WordJar(id: "mine", name: "My Lollipops", blurb: "Words you add yourself.", icon: "pencil.tip", hex: 0xA78BFA)

    static let all: [WordJar] = [
        WordJar(id: "feelings", name: "Feelings", blurb: "Name emotions precisely.", icon: "heart.fill", hex: 0xFF8FB1),
        WordJar(id: "work", name: "Work & Study", blurb: "Sound sharp in meetings and essays.", icon: "briefcase.fill", hex: 0x5AA9F5),
        WordJar(id: "travel", name: "Travel", blurb: "Words for the road and the airport.", icon: "airplane", hex: 0x3CC7A0),
        WordJar(id: "money", name: "Money", blurb: "Pairs perfectly with the Bank.", icon: "banknote.fill", hex: 0xFFC845),
        WordJar(id: "time", name: "Time & Habits", blurb: "Talk about routines and progress.", icon: "clock.fill", hex: 0xE5484D),
        WordJar(id: "nature", name: "Nature & Science", blurb: "Describe the world around you.", icon: "leaf.fill", hex: 0x8BC34A),
        WordJar.custom
    ]

    static func find(_ id: String) -> WordJar { all.first { $0.id == id } ?? custom }
}

struct Word: Identifiable, Hashable, Codable {
    var id: String
    var term: String
    var meaning: String
    var example: String
    var jar: String
}

struct WordProgress: Codable {
    var box: Int = 0
    var due: Date = Date()
    var reviews: Int = 0
    var lapses: Int = 0
    var last: Date = Date()
}

enum SRS {
    /// Leitner-style intervals in days for boxes 0...5.
    static let intervals: [Double] = [0, 1, 2, 4, 8, 16]
    static let masteredBox = 4

    static func nextDue(box: Int, from date: Date = Date()) -> Date {
        let days = intervals[max(0, min(intervals.count - 1, box))]
        if days == 0 { return date.addingTimeInterval(10 * 60) }
        return date.addingTimeInterval(days * 86_400)
    }

    /// 0 = fresh, 1 = fully melted (a week or more overdue).
    static func melt(_ p: WordProgress?, now: Date = Date()) -> Double {
        guard let p else { return 0 }
        let overdue = now.timeIntervalSince(p.due) / 86_400
        return min(1, max(0, overdue / 7))
    }
}

enum Grade {
    case forgot, hard, easy
}

// MARK: - Bank

enum TxKind: String, Codable {
    case expense, income
}

enum MoneyCategory: String, Codable, CaseIterable, Identifiable {
    case food, home, transport, fun, health, learning, shopping, other, income

    var id: String { rawValue }

    static var expenseCases: [MoneyCategory] {
        allCases.filter { $0 != .income }
    }

    var title: String {
        switch self {
        case .food: return "Food"
        case .home: return "Home & Bills"
        case .transport: return "Transport"
        case .fun: return "Fun"
        case .health: return "Health"
        case .learning: return "Learning"
        case .shopping: return "Shopping"
        case .other: return "Other"
        case .income: return "Income"
        }
    }

    var icon: String {
        switch self {
        case .food: return "fork.knife"
        case .home: return "house.fill"
        case .transport: return "tram.fill"
        case .fun: return "gamecontroller.fill"
        case .health: return "cross.case.fill"
        case .learning: return "graduationcap.fill"
        case .shopping: return "bag.fill"
        case .other: return "square.grid.2x2.fill"
        case .income: return "arrow.down.circle.fill"
        }
    }

    var color: Color {
        switch self {
        case .food: return .gumdrop
        case .home: return .candyBlue
        case .transport: return .candyPurple
        case .fun: return .candyPink
        case .health: return .candyRed
        case .learning: return .candyMint
        case .shopping: return .gingerLight
        case .other: return .icingDim
        case .income: return .candyMint
        }
    }
}

struct Transaction: Codable, Identifiable {
    var id = UUID()
    var date = Date()
    var amount: Double
    var kind: TxKind
    var category: MoneyCategory
    var note: String
}

struct SavingsGoal: Codable, Identifiable {
    var id = UUID()
    var name: String
    var target: Double
    var saved: Double = 0
    var icon: String
    var hex: UInt32
    var created = Date()

    var color: Color { Color(hex: hex) }
    var progress: Double { target <= 0 ? 0 : min(1, saved / target) }
    var isDone: Bool { saved >= target && target > 0 }

    static let icons = ["gift.fill", "airplane", "laptopcomputer", "bicycle", "house.fill", "graduationcap.fill",
                        "heart.fill", "camera.fill", "gamecontroller.fill", "shield.fill"]
    static let colors: [UInt32] = [0xE5484D, 0xFFC845, 0x3CC7A0, 0x5AA9F5, 0xA78BFA, 0xFF8FB1]
}

// MARK: - Town

enum BuildingKind: String {
    case cottage, tall, shop, tower, school, hall, decor
}

struct Building: Identifiable {
    let id: String
    let name: String
    let blurb: String
    let price: Int
    let kind: BuildingKind
    let roof: UInt32
    let requirement: Requirement?

    struct Requirement {
        let text: String
        let check: (SaveData) -> Bool
    }

    static func find(_ id: String) -> Building? { all.first { $0.id == id } }

    static let houses: [Building] = [
        Building(id: "cocoa_cottage", name: "Cocoa Cottage", blurb: "A cosy first home for a new neighbour.",
                 price: 40, kind: .cottage, roof: 0xFF8FB1, requirement: nil),
        Building(id: "peppermint_house", name: "Peppermint House", blurb: "Tall, striped and very fresh.",
                 price: 80, kind: .tall, roof: 0xE5484D, requirement: nil),
        Building(id: "gumdrop_shop", name: "Gumdrop Corner Shop", blurb: "Neighbours trade tips on budgets here.",
                 price: 120, kind: .shop, roof: 0x3CC7A0,
                 requirement: Requirement(text: "Log 10 transactions") { $0.transactions.count >= 10 }),
        Building(id: "clock_tower", name: "Caramel Clock Tower", blurb: "Rings every time a batch is done.",
                 price: 200, kind: .tower, roof: 0xFFC845,
                 requirement: Requirement(text: "Finish 8 focus batches") { d in d.sessions.filter(\.completed).count >= 8 }),
        Building(id: "marzipan_school", name: "Marzipan School", blurb: "Where every new word gets a desk.",
                 price: 260, kind: .school, roof: 0x5AA9F5,
                 requirement: Requirement(text: "Master 20 words") { d in d.progress.values.filter { $0.box >= SRS.masteredBox }.count >= 20 }),
        Building(id: "savings_hall", name: "Sugar Savings Hall", blurb: "A monument to smart money.",
                 price: 320, kind: .hall, roof: 0xA78BFA,
                 requirement: Requirement(text: "Complete 6 money lessons") { $0.lessonsDone.count >= 6 })
    ]

    static let decor: [Building] = [
        Building(id: "pines", name: "Snowy Pines", blurb: "Frosted trees around town.", price: 25, kind: .decor, roof: 0x3CC7A0, requirement: nil),
        Building(id: "lamps", name: "Candy Cane Lamps", blurb: "Warm light on the main street.", price: 35, kind: .decor, roof: 0xE5484D, requirement: nil),
        Building(id: "fence", name: "Licorice Fence", blurb: "Neat little borders.", price: 30, kind: .decor, roof: 0x2B1C14, requirement: nil),
        Building(id: "lanterns", name: "Lantern String", blurb: "Lights across the sky.", price: 50, kind: .decor, roof: 0xFFC845, requirement: nil),
        Building(id: "rink", name: "Frosting Ice Rink", blurb: "Where neighbours skate on weekends.", price: 90, kind: .decor, roof: 0x5AA9F5, requirement: nil),
        Building(id: "aurora", name: "Sugar Aurora", blurb: "A shimmering sky above Gingertown.", price: 150, kind: .decor, roof: 0xA78BFA,
                 requirement: Requirement(text: "Reach town level 5") { Leveling.level(for: $0.xp) >= 5 })
    ]

    static var all: [Building] { houses + decor }
}

// MARK: - Settings & save file

struct AppSettings: Codable {
    var currency = Locale.current.currency?.identifier ?? "USD"
    var monthlyBudget: Double = 1000
    var newWordsPerDay = 8
    var strictFocus = true
    var haptics = true
    var reminderOn = false
    var reminderHour = 18
    var reminderMinute = 0
}

struct SaveData: Codable {
    var onboarded = false
    var townName = "Gingertown"
    var crumbs = 30
    var xp = 0
    var sessions: [FocusSession] = []
    var tasks: [FocusTask] = []
    var progress: [String: WordProgress] = [:]
    var customWords: [Word] = []
    var newIntroducedOn: [String: Int] = [:]
    var quizzes = 0
    var reviewsByDay: [String: Int] = [:]
    var transactions: [Transaction] = []
    var goals: [SavingsGoal] = []
    var lessonsDone: Set<String> = []
    var checkInDays: Set<String> = []
    var built: Set<String> = []
    var achievements: Set<String> = []
    var settings = AppSettings()
}
