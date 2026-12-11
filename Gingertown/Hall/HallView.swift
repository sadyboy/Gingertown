import SwiftUI

struct HallView: View {
    @EnvironmentObject var store: TownStore

    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    mayorCard

                    LazyVGrid(columns: columns, spacing: 12) {
                        stat(icon: "timer", value: "\(store.totalFocusMinutes / 60)h \(store.totalFocusMinutes % 60)m", label: "Focused", color: .candyRed)
                        stat(icon: "flame.fill", value: "\(store.focusStreak) days", label: "Focus streak", color: .gumdrop)
                        stat(icon: "star.fill", value: "\(store.masteredCount)", label: "Words mastered", color: .candyMint)
                        stat(icon: "character.book.closed.fill", value: "\(store.data.progress.count)", label: "Words met", color: .candyPink)
                        stat(icon: "list.bullet.rectangle.fill", value: "\(store.data.transactions.count)", label: "Money logs", color: .candyBlue)
                        stat(icon: "graduationcap.fill", value: "\(store.data.lessonsDone.count)/\(Lesson.all.count)", label: "Lessons", color: .candyPurple)
                    }

                    VStack(spacing: 0) {
                        NavigationLink { AchievementsView() } label: {
                            menuRow("Achievements", detail: "\(store.data.achievements.count)/\(TownStore.achievements.count)",
                                    icon: "rosette", color: .gumdrop)
                        }
                        Divider().background(Color.nightLine).padding(.leading, 58)
                        NavigationLink { TownStatsView() } label: {
                            menuRow("Town report", detail: nil, icon: "chart.bar.fill", color: .candyBlue)
                        }
                        Divider().background(Color.nightLine).padding(.leading, 58)
                        NavigationLink { LessonsView() } label: {
                            menuRow("Town Hall lessons", detail: nil, icon: "building.columns.fill", color: .candyMint)
                        }
                        Divider().background(Color.nightLine).padding(.leading, 58)
                        NavigationLink { SettingsView() } label: {
                            menuRow("Settings", detail: nil, icon: "gearshape.fill", color: .icingDim)
                        }
                    }
                    .buttonStyle(.plain)
                    .darkCard(padding: 6)
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 20)
            }
            .gtScreen()
            .navigationTitle("Town Hall")
        }
    }

    private var mayorCard: some View {
        HStack(spacing: 16) {
            GingerPerson(pose: .cheer)
                .frame(width: 86, height: 106)
            VStack(alignment: .leading, spacing: 6) {
                Text("Mayor of")
                    .font(.ui(13, .semibold))
                    .foregroundColor(.icing.opacity(0.8))
                Text(store.data.townName)
                    .font(.display(24))
                    .foregroundColor(.icing)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text("Level \(store.level) · \(store.data.xp) XP")
                    .font(.ui(13, .bold))
                    .foregroundColor(.icing.opacity(0.85))
                CaneProgress(value: store.levelProgress, color: .candyRed, height: 9)
                CrumbsPill(amount: store.data.crumbs)
            }
        }
        .gingerCard()
    }

    private func stat(icon: String, value: String, label: String, color: Color) -> some View {
        HStack(spacing: 10) {
            IconTile(icon: icon, color: color, size: 38)
            VStack(alignment: .leading, spacing: 1) {
                Text(value)
                    .font(.display(18))
                    .foregroundColor(.icing)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text(label)
                    .font(.ui(11, .semibold))
                    .foregroundColor(.icingDim)
            }
            Spacer(minLength: 0)
        }
        .darkCard(padding: 12)
    }

    private func menuRow(_ title: String, detail: String?, icon: String, color: Color) -> some View {
        HStack(spacing: 14) {
            IconTile(icon: icon, color: color, size: 36)
            Text(title)
                .font(.ui(16, .semibold))
                .foregroundColor(.icing)
            Spacer()
            if let detail {
                Text(detail).font(.ui(14, .bold)).foregroundColor(.icingDim)
            }
            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(.icingDim)
        }
        .padding(10)
        .contentShape(Rectangle())
    }
}

struct AchievementsView: View {
    @EnvironmentObject var store: TownStore
    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(TownStore.achievements) { a in
                    let unlocked = store.data.achievements.contains(a.id)
                    VStack(spacing: 10) {
                        ZStack {
                            Circle()
                                .fill(unlocked ? a.color : Color.nightLine)
                            Circle()
                                .strokeBorder(Color.icing.opacity(unlocked ? 0.8 : 0.2),
                                              style: StrokeStyle(lineWidth: 2, dash: [5, 4]))
                                .padding(4)
                            Image(systemName: unlocked ? a.icon : "lock.fill")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(unlocked ? .night : .icingDim)
                        }
                        .frame(width: 70, height: 70)
                        Text(a.title)
                            .font(.display(15))
                            .foregroundColor(unlocked ? .icing : .icingDim)
                            .multilineTextAlignment(.center)
                        Text(a.detail)
                            .font(.ui(12))
                            .foregroundColor(.icingDim)
                            .multilineTextAlignment(.center)
                            .lineLimit(2)
                            .frame(height: 32)
                    }
                    .frame(maxWidth: .infinity)
                    .darkCard(padding: 12)
                }
            }
            .padding(18)
        }
        .gtScreen()
        .navigationTitle("Achievements")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct SettingsView: View {
    @EnvironmentObject var store: TownStore
    @State private var name = ""
    @State private var reminderTime = Date()
    @State private var confirmReset = false
    @State private var denied = false

    var body: some View {
        Form {
            Section("Town") {
                TextField("Town name", text: $name)
                    .onSubmit(saveName)
                Picker("Currency", selection: $store.data.settings.currency) {
                    ForEach(Currencies.options(including: store.data.settings.currency), id: \.self) { code in
                        Text(code).tag(code)
                    }
                }
                HStack {
                    Text("Monthly budget")
                    Spacer()
                    TextField("1000", value: $store.data.settings.monthlyBudget, format: .number)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 120)
                }
            }
            .listRowBackground(Color.nightSoft)

            Section {
                Toggle("Strict focus mode", isOn: $store.data.settings.strictFocus)
                Stepper("New words per day: \(store.data.settings.newWordsPerDay)",
                        value: $store.data.settings.newWordsPerDay, in: 3...25)
                Toggle("Haptics", isOn: Binding(
                    get: { store.data.settings.haptics },
                    set: {
                        store.data.settings.haptics = $0
                        Haptics.enabled = $0
                    }
                ))
            } header: {
                Text("Play")
            } footer: {
                Text("Strict mode burns a focus batch if you leave the app for more than 10 seconds.")
            }
            .listRowBackground(Color.nightSoft)

            Section("Reminders") {
                Toggle("Daily reminder", isOn: Binding(
                    get: { store.data.settings.reminderOn },
                    set: { setReminder($0) }
                ))
                if store.data.settings.reminderOn {
                    DatePicker("Time", selection: $reminderTime, displayedComponents: .hourAndMinute)
                        .onChange(of: reminderTime) { t in
                            let c = Calendar.current.dateComponents([.hour, .minute], from: t)
                            store.data.settings.reminderHour = c.hour ?? 18
                            store.data.settings.reminderMinute = c.minute ?? 0
                            Notifier.scheduleDaily(hour: c.hour ?? 18, minute: c.minute ?? 0)
                        }
                }
                if denied {
                    Text("Notifications are off for \(AppInfo.name). Turn them on in iOS Settings.")
                        .font(.ui(13))
                        .foregroundColor(.candyRed)
                }
            }
            .listRowBackground(Color.nightSoft)

            Section("About") {
                VStack(alignment: .leading, spacing: 6) {
                    Text("\(AppInfo.name)")
                        .font(.display(17))
                    Text(AppInfo.tagline)
                        .font(.ui(13))
                        .foregroundColor(.icingDim)
                    Text("All data stays on this device. Money features are for personal tracking and education only — not financial advice. Built-in word definitions are written for learners.")
                        .font(.ui(12))
                        .foregroundColor(.icingDim)
                }
                .padding(.vertical, 4)
            }
            .listRowBackground(Color.nightSoft)

            Section {
                Button("Reset all progress", role: .destructive) { confirmReset = true }
            }
            .listRowBackground(Color.nightSoft)

            Color.clear.frame(height: 50).listRowBackground(Color.clear)
        }
        .scrollContentBackground(.hidden)
        .background(GTBackground())
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            name = store.data.townName
            var c = DateComponents()
            c.hour = store.data.settings.reminderHour
            c.minute = store.data.settings.reminderMinute
            reminderTime = Calendar.current.date(from: c) ?? Date()
        }
        .onDisappear(perform: saveName)
        .confirmationDialog("Reset everything?", isPresented: $confirmReset, titleVisibility: .visible) {
            Button("Reset progress", role: .destructive) { store.resetAll() }
        } message: {
            Text("Your town, focus history, words, transactions, savings jars and lessons will be permanently deleted. This can't be undone.")
        }
    }

    private func saveName() {
        let clean = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty, clean != store.data.townName else { return }
        store.data.townName = clean
    }

    private func setReminder(_ on: Bool) {
        guard on else {
            store.data.settings.reminderOn = false
            Notifier.cancelDaily()
            return
        }
        Notifier.requestPermission { granted in
            store.data.settings.reminderOn = granted
            denied = !granted
            if granted {
                Notifier.scheduleDaily(hour: store.data.settings.reminderHour,
                                       minute: store.data.settings.reminderMinute)
            }
        }
    }
}
