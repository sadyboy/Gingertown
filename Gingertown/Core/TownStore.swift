import SwiftUI

struct Toast: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
}

enum TownTab: CaseIterable, Hashable {
    case town, factory, words, bank, hall

    var title: String {
        switch self {
        case .town: return "Town"
        case .factory: return "Factory"
        case .words: return "Words"
        case .bank: return "Bank"
        case .hall: return "Hall"
        }
    }

    var icon: String {
        switch self {
        case .town: return "house.lodge.fill"
        case .factory: return "timer"
        case .words: return "character.book.closed.fill"
        case .bank: return "building.columns.fill"
        case .hall: return "person.crop.circle.fill"
        }
    }
}

struct CategorySpend: Identifiable {
    let category: MoneyCategory
    let amount: Double
    var id: String { category.rawValue }
}

struct Achievement: Identifiable {
    let id: String
    let title: String
    let detail: String
    let icon: String
    let color: Color
    let isMet: (SaveData) -> Bool
}

final class TownStore: ObservableObject {
    @Published var data: SaveData {
        didSet { persist() }
    }
    @Published var tab: TownTab = .town
    @Published var toast: Toast?

    private static var fileURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("gingertown-save.json")
    }

    init() {
        if let raw = try? Data(contentsOf: Self.fileURL),
           let decoded = try? JSONDecoder().decode(SaveData.self, from: raw) {
            data = decoded
        } else {
            data = SaveData()
        }
        Haptics.enabled = data.settings.haptics
    }

    private func persist() {
        do {
            try JSONEncoder().encode(data).write(to: Self.fileURL, options: .atomic)
        } catch {
            print("Save failed: \(error)")
        }
    }

    func show(_ toast: Toast) {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) { self.toast = toast }
        let id = toast.id
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.8) { [weak self] in
            guard let self, self.toast?.id == id else { return }
            withAnimation(.easeOut(duration: 0.25)) { self.toast = nil }
        }
    }

    // MARK: - Onboarding / reset

    func completeOnboarding(townName: String, budget: Double, currency: String) {
        var d = data
        let clean = townName.trimmingCharacters(in: .whitespacesAndNewlines)
        d.townName = clean.isEmpty ? "Gingertown" : clean
        d.settings.monthlyBudget = max(0, budget)
        d.settings.currency = currency
        d.onboarded = true
        data = d
        Haptics.success()
    }

    func resetAll() {
        Notifier.cancelDaily()
        Notifier.cancelBatch()
        data = SaveData()
        tab = .town
    }

    // MARK: - Economy

    var level: Int { Leveling.level(for: data.xp) }
    var levelProgress: Double { Leveling.progress(for: data.xp) }

    func reward(crumbs: Int, xp: Int) {
        let before = level
        var d = data
        d.crumbs += crumbs
        d.xp += xp
        data = d
        if level > before {
            Haptics.success()
            show(Toast(title: "Town level \(level)!", subtitle: "New buildings may be ready to build.",
                       icon: "crown.fill", color: .gumdrop))
        }
        checkAchievements()
    }

    // MARK: - Focus factory

    var totalFocusMinutes: Int {
        data.sessions.filter(\.completed).reduce(0) { $0 + $1.minutes }
    }

    func focusMinutes(on date: Date) -> Int {
        data.sessions
            .filter { $0.completed && Calendar.current.isDate($0.start, inSameDayAs: date) }
            .reduce(0) { $0 + $1.minutes }
    }

    var completedBatches: Int { data.sessions.filter(\.completed).count }
    var burnedBatches: Int { data.sessions.filter { !$0.completed }.count }

    var focusStreak: Int {
        var count = 0
        var day = Date()
        if focusMinutes(on: day) == 0 {
            day = Calendar.current.date(byAdding: .day, value: -1, to: day) ?? day
        }
        while focusMinutes(on: day) > 0 {
            count += 1
            guard let prev = Calendar.current.date(byAdding: .day, value: -1, to: day) else { break }
            day = prev
        }
        return count
    }

    func isUnlocked(_ machine: Machine) -> Bool {
        totalFocusMinutes >= machine.unlockMinutes
    }

    @discardableResult
    func recordFocus(minutes: Int, label: String, completed: Bool, start: Date) -> Int {
        let unlockedBefore = Machine.all.filter(isUnlocked).count
        data.sessions.append(FocusSession(start: start, minutes: minutes, label: label, completed: completed))
        guard completed else {
            Haptics.error()
            return 0
        }
        let firstToday = data.sessions.filter { $0.completed && Calendar.current.isDateInToday($0.start) }.count == 1
        let crumbs = minutes + (firstToday ? 5 : 0)
        reward(crumbs: crumbs, xp: minutes)
        let unlockedAfter = Machine.all.filter(isUnlocked)
        if unlockedAfter.count > unlockedBefore, let m = unlockedAfter.last {
            show(Toast(title: "New machine: \(m.name)", subtitle: m.blurb, icon: m.icon, color: m.color))
        }
        return crumbs
    }

    func addTask(_ title: String) {
        let clean = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return }
        data.tasks.insert(FocusTask(title: clean), at: 0)
    }

    func toggleTask(_ task: FocusTask) {
        guard let i = data.tasks.firstIndex(where: { $0.id == task.id }) else { return }
        data.tasks[i].done.toggle()
        Haptics.tap()
    }

    func deleteTask(_ task: FocusTask) {
        data.tasks.removeAll { $0.id == task.id }
    }

    // MARK: - Words

    var allWords: [Word] { WordDeck.builtIn + data.customWords }

    func words(in jar: WordJar) -> [Word] {
        allWords.filter { $0.jar == jar.id }
    }

    func progress(_ word: Word) -> WordProgress? {
        data.progress[word.id]
    }

    func isDue(_ word: Word, now: Date = Date()) -> Bool {
        guard let p = data.progress[word.id] else { return false }
        return p.due <= now
    }

    var dueWords: [Word] {
        allWords.filter { isDue($0) }
    }

    var newLeftToday: Int {
        max(0, data.settings.newWordsPerDay - data.newIntroducedOn[Day.key(), default: 0])
    }

    var masteredCount: Int {
        data.progress.values.filter { $0.box >= SRS.masteredBox }.count
    }

    var learningCount: Int {
        data.progress.values.filter { $0.box < SRS.masteredBox }.count
    }

    func reviewsToday() -> Int {
        data.reviewsByDay[Day.key(), default: 0]
    }

    func reviews(on date: Date) -> Int {
        data.reviewsByDay[Day.key(date), default: 0]
    }

    /// Due words first (most overdue first), then fresh words up to today's limit.
    func reviewQueue(jar: WordJar? = nil) -> [Word] {
        let pool = jar.map { words(in: $0) } ?? allWords
        let due = pool.filter { isDue($0) }.sorted {
            (data.progress[$0.id]?.due ?? Date()) < (data.progress[$1.id]?.due ?? Date())
        }
        let fresh = pool.filter { data.progress[$0.id] == nil }.prefix(newLeftToday)
        return Array(due.prefix(30)) + Array(fresh)
    }

    func grade(_ word: Word, _ grade: Grade) {
        let today = Day.key()
        var d = data
        let isNew = d.progress[word.id] == nil
        var p = d.progress[word.id] ?? WordProgress()
        switch grade {
        case .forgot:
            p.box = 0
            p.lapses += 1
        case .hard:
            p.box = max(1, p.box)
        case .easy:
            p.box = min(SRS.intervals.count - 1, p.box + 1)
        }
        p.due = SRS.nextDue(box: grade == .forgot ? 0 : p.box)
        p.reviews += 1
        p.last = Date()
        d.progress[word.id] = p
        if isNew { d.newIntroducedOn[today, default: 0] += 1 }
        d.reviewsByDay[today, default: 0] += 1
        data = d
        reward(crumbs: grade == .easy ? 2 : 1, xp: 2)
    }

    func addCustomWord(term: String, meaning: String, example: String) {
        let t = term.trimmingCharacters(in: .whitespacesAndNewlines)
        let m = meaning.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !t.isEmpty, !m.isEmpty else { return }
        let word = Word(id: "mine.\(UUID().uuidString)", term: t, meaning: m,
                        example: example.trimmingCharacters(in: .whitespacesAndNewlines), jar: WordJar.custom.id)
        data.customWords.insert(word, at: 0)
        Haptics.success()
        show(Toast(title: "New lollipop!", subtitle: "\"\(t)\" joined My Lollipops.", icon: "plus.circle.fill", color: .candyPurple))
        checkAchievements()
    }

    func deleteCustomWord(_ word: Word) {
        var d = data
        d.customWords.removeAll { $0.id == word.id }
        d.progress[word.id] = nil
        data = d
    }

    /// Words the player has met at least once — used to build quizzes.
    var knownWords: [Word] {
        allWords.filter { data.progress[$0.id] != nil }
    }

    @discardableResult
    func recordQuiz(correct: Int, total: Int) -> Int {
        data.quizzes += 1
        let crumbs = correct * 2 + (correct == total ? 10 : 0)
        reward(crumbs: crumbs, xp: correct * 2)
        return crumbs
    }

    // MARK: - Bank

    func money(_ value: Double) -> String {
        value.formatted(.currency(code: data.settings.currency).precision(.fractionLength(0...2)))
    }

    func transactions(in month: Date) -> [Transaction] {
        data.transactions.filter { Day.isSameMonth($0.date, month) }
    }

    func spent(in month: Date) -> Double {
        transactions(in: month).filter { $0.kind == .expense }.reduce(0) { $0 + $1.amount }
    }

    func earned(in month: Date) -> Double {
        transactions(in: month).filter { $0.kind == .income }.reduce(0) { $0 + $1.amount }
    }

    func spentByCategory(in month: Date) -> [CategorySpend] {
        let tx = transactions(in: month).filter { $0.kind == .expense }
        return MoneyCategory.expenseCases.compactMap { cat -> CategorySpend? in
            let sum = tx.filter { $0.category == cat }.reduce(0.0) { $0 + $1.amount }
            if sum > 0 { return CategorySpend(category: cat, amount: sum) }
            return nil
        }
        .sorted { $0.amount > $1.amount }
    }

    func spent(on date: Date) -> Double {
        data.transactions
            .filter { $0.kind == .expense && Calendar.current.isDate($0.date, inSameDayAs: date) }
            .reduce(0) { $0 + $1.amount }
    }

    func addTransaction(amount: Double, kind: TxKind, category: MoneyCategory, note: String, date: Date) {
        guard amount > 0 else { return }
        var d = data
        d.transactions.insert(Transaction(date: date, amount: amount, kind: kind,
                                          category: kind == .income ? .income : category,
                                          note: note.trimmingCharacters(in: .whitespacesAndNewlines)),
                              at: 0)
        d.transactions.sort { $0.date > $1.date }
        let firstToday = !d.checkInDays.contains(Day.key())
        if firstToday { d.checkInDays.insert(Day.key()) }
        data = d
        Haptics.success()
        if firstToday {
            reward(crumbs: 4, xp: 5)
            show(Toast(title: "Bank check-in", subtitle: "+4 crumbs for tracking today's money.",
                       icon: "building.columns.fill", color: .gumdrop))
        } else {
            checkAchievements()
        }
    }

    func deleteTransaction(_ tx: Transaction) {
        data.transactions.removeAll { $0.id == tx.id }
    }

    func addGoal(name: String, target: Double, icon: String, hex: UInt32) {
        let clean = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty, target > 0 else { return }
        data.goals.append(SavingsGoal(name: clean, target: target, icon: icon, hex: hex))
        Haptics.success()
    }

    func deposit(_ amount: Double, to goal: SavingsGoal) {
        guard amount != 0, let i = data.goals.firstIndex(where: { $0.id == goal.id }) else { return }
        let wasDone = data.goals[i].isDone
        data.goals[i].saved = max(0, data.goals[i].saved + amount)
        Haptics.success()
        if !wasDone && data.goals[i].isDone {
            reward(crumbs: 30, xp: 30)
            show(Toast(title: "Goal reached!", subtitle: "\(goal.name) is fully saved. +30 crumbs",
                       icon: "party.popper.fill", color: .candyMint))
        } else if amount > 0 {
            reward(crumbs: 2, xp: 2)
        }
    }

    func deleteGoal(_ goal: SavingsGoal) {
        data.goals.removeAll { $0.id == goal.id }
    }

    func completeLesson(_ lesson: Lesson) {
        guard !data.lessonsDone.contains(lesson.id) else { return }
        data.lessonsDone.insert(lesson.id)
        reward(crumbs: lesson.reward, xp: 20)
        show(Toast(title: "Lesson complete", subtitle: "\(lesson.title)  +\(lesson.reward) crumbs",
                   icon: lesson.icon, color: lesson.color))
    }

    // MARK: - Town

    func requirementMet(_ b: Building) -> Bool {
        b.requirement?.check(data) ?? true
    }

    func canBuild(_ b: Building) -> Bool {
        !data.built.contains(b.id) && requirementMet(b) && data.crumbs >= b.price
    }

    func build(_ b: Building) {
        guard canBuild(b) else {
            Haptics.error()
            return
        }
        var d = data
        d.crumbs -= b.price
        d.built.insert(b.id)
        data = d
        Haptics.success()
        reward(crumbs: 0, xp: b.price / 4)
        show(Toast(title: "\(b.name) built!", subtitle: b.blurb, icon: "hammer.fill", color: Color(hex: b.roof)))
    }

    // MARK: - Achievements

    static let achievements: [Achievement] = [
        Achievement(id: "first_batch", title: "First Batch", detail: "Finish your first focus batch.",
                    icon: "timer", color: .gingerLight) { $0.sessions.contains { $0.completed } },
        Achievement(id: "foreman", title: "Factory Foreman", detail: "Focus for 10 hours in total.",
                    icon: "gearshape.2.fill", color: .candyRed) { d in
            d.sessions.filter(\.completed).reduce(0) { $0 + $1.minutes } >= 600
        },
        Achievement(id: "collector", title: "Lollipop Collector", detail: "Meet 50 different words.",
                    icon: "character.book.closed.fill", color: .candyPink) { $0.progress.count >= 50 },
        Achievement(id: "wizard", title: "Word Wizard", detail: "Master 25 words.",
                    icon: "wand.and.stars", color: .candyPurple) { d in
            d.progress.values.filter { $0.box >= SRS.masteredBox }.count >= 25
        },
        Achievement(id: "quiz", title: "Quiz Whiz", detail: "Play 5 Lolly Match quizzes.",
                    icon: "questionmark.circle.fill", color: .candyBlue) { $0.quizzes >= 5 },
        Achievement(id: "word_baker", title: "Word Baker", detail: "Add 10 words of your own.",
                    icon: "pencil.tip", color: .candyPurple) { $0.customWords.count >= 10 },
        Achievement(id: "bookkeeper", title: "Bookkeeper", detail: "Log 30 transactions.",
                    icon: "list.bullet.rectangle.fill", color: .gumdrop) { $0.transactions.count >= 30 },
        Achievement(id: "goal_getter", title: "Goal Getter", detail: "Complete a savings goal.",
                    icon: "target", color: .candyMint) { $0.goals.contains { $0.isDone } },
        Achievement(id: "treasurer", title: "Town Treasurer", detail: "Finish every money lesson.",
                    icon: "graduationcap.fill", color: .gumdrop) { $0.lessonsDone.count >= Lesson.all.count },
        Achievement(id: "architect", title: "Architect", detail: "Build 3 things in town.",
                    icon: "hammer.fill", color: .gingerLight) { $0.built.count >= 3 },
        Achievement(id: "mayor", title: "Mayor of Gingertown", detail: "Build everything.",
                    icon: "crown.fill", color: .gumdrop) { $0.built.count >= Building.all.count },
        Achievement(id: "rising", title: "Rising Town", detail: "Reach town level 5.",
                    icon: "arrow.up.forward.circle.fill", color: .candyMint) { Leveling.level(for: $0.xp) >= 5 }
    ]

    func checkAchievements() {
        var d = data
        var fresh: [Achievement] = []
        for a in Self.achievements where !d.achievements.contains(a.id) && a.isMet(d) {
            d.achievements.insert(a.id)
            d.crumbs += 15
            fresh.append(a)
        }
        guard !fresh.isEmpty else { return }
        data = d
        if let a = fresh.last {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.3) { [weak self] in
                self?.show(Toast(title: "Achievement: \(a.title)", subtitle: "\(a.detail)  +15 crumbs",
                                 icon: a.icon, color: a.color))
            }
        }
    }
}
