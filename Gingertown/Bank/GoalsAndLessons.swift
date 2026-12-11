import SwiftUI

// MARK: - Savings jars

struct GoalsView: View {
    @EnvironmentObject var store: TownStore
    @State private var showNew = false
    @State private var depositGoal: SavingsGoal?

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                Button {
                    showNew = true
                } label: {
                    Label("New savings jar", systemImage: "plus")
                }
                .buttonStyle(CaneButtonStyle(color: .candyMint, textColor: .night))

                if store.data.goals.isEmpty {
                    EmptyHint(title: "No jars yet",
                              text: "Give your savings a name and a target. Watching a jar fill up makes saving fun.",
                              pose: .wave)
                }

                ForEach(store.data.goals) { goal in
                    GoalCard(goal: goal) { depositGoal = goal }
                        .contextMenu {
                            Button(role: .destructive) {
                                store.deleteGoal(goal)
                            } label: {
                                Label("Delete jar", systemImage: "trash")
                            }
                        }
                }

                Text("Savings jars track money you set aside. They don't move real money — they help you stay honest with your plan.")
                    .font(.ui(12))
                    .foregroundColor(.icingDim)
                    .multilineTextAlignment(.center)
                    .padding(.top, 6)
            }
            .padding(18)
        }
        .gtScreen()
        .navigationTitle("Savings jars")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showNew) {
            NewGoalView().presentationDetents([.large])
        }
        .sheet(item: $depositGoal) { g in
            DepositView(goal: g).presentationDetents([.medium])
        }
    }
}

struct GoalCard: View {
    @EnvironmentObject var store: TownStore
    let goal: SavingsGoal
    let onDeposit: () -> Void

    var body: some View {
        HStack(spacing: 16) {
            SavingsJarArt(fill: goal.progress, color: goal.color, icon: goal.icon)
                .frame(width: 74, height: 96)
            VStack(alignment: .leading, spacing: 6) {
                Text(goal.name)
                    .font(.display(18))
                    .foregroundColor(.icing)
                Text("\(store.money(goal.saved)) of \(store.money(goal.target))")
                    .font(.ui(14, .semibold))
                    .foregroundColor(.icingDim)
                CaneProgress(value: goal.progress, color: goal.color, height: 9)
                if goal.isDone {
                    Label("Jar full!", systemImage: "party.popper.fill")
                        .font(.ui(13, .heavy))
                        .foregroundColor(.candyMint)
                } else {
                    Button("Add money", action: onDeposit)
                        .buttonStyle(ChipButtonStyle(color: goal.color))
                }
            }
            Spacer(minLength: 0)
        }
        .darkCard()
    }
}

struct SavingsJarArt: View {
    var fill: Double
    var color: Color
    var icon: String

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let bodyH = h * 0.84
            VStack(spacing: 0) {
                ZStack {
                    RoundedRectangle(cornerRadius: 5).fill(Color.gingerDark)
                    StripesShape(spacing: 8, width: 3).fill(Color.white.opacity(0.2))
                        .clipShape(RoundedRectangle(cornerRadius: 5))
                }
                .frame(width: w * 0.8, height: h * 0.14)
                ZStack(alignment: .bottom) {
                    Rectangle().fill(Color.icing.opacity(0.08))
                    ZStack(alignment: .top) {
                        Rectangle().fill(color.opacity(0.85))
                        CoinStack(color: color)
                    }
                    .frame(height: bodyH * CGFloat(min(1, max(0.03, fill))))
                    Image(systemName: icon)
                        .font(.system(size: w * 0.26, weight: .bold))
                        .foregroundColor(.icing.opacity(0.9))
                        .frame(maxHeight: .infinity)
                }
                .frame(width: w, height: bodyH)
                .clipShape(RoundedRectangle(cornerRadius: w * 0.24, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: w * 0.24, style: .continuous)
                        .strokeBorder(Color.icing.opacity(0.6), lineWidth: 2)
                )
            }
            .animation(.spring(response: 0.6, dampingFraction: 0.7), value: fill)
        }
    }
}

private struct CoinStack: View {
    let color: Color

    var body: some View {
        HStack(spacing: 2) {
            ForEach(0..<4, id: \.self) { _ in
                Ellipse().fill(Color.gumdrop).frame(width: 12, height: 5)
            }
        }
        .padding(.top, 3)
    }
}

struct NewGoalView: View {
    @EnvironmentObject var store: TownStore
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var target: Double = 300
    @State private var icon = SavingsGoal.icons[0]
    @State private var hex = SavingsGoal.colors[0]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack {
                        Spacer()
                        SavingsJarArt(fill: 0.35, color: Color(hex: hex), icon: icon)
                            .frame(width: 100, height: 130)
                        Spacer()
                    }
                    labeled("Saving for") {
                        TextField("e.g. New bike", text: $name)
                            .font(.ui(18, .semibold))
                            .foregroundColor(.icing)
                            .padding(12)
                            .background(RoundedRectangle(cornerRadius: 12).fill(Color.nightSoft))
                    }
                    labeled("Target (\(store.data.settings.currency))") {
                        TextField("300", value: $target, format: .number)
                            .keyboardType(.decimalPad)
                            .font(.display(28))
                            .foregroundColor(.icing)
                            .padding(12)
                            .background(RoundedRectangle(cornerRadius: 12).fill(Color.nightSoft))
                    }
                    labeled("Icon") {
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 5), spacing: 8) {
                            ForEach(SavingsGoal.icons, id: \.self) { i in
                                Button {
                                    icon = i
                                } label: {
                                    IconTile(icon: i, color: icon == i ? Color(hex: hex) : .icingDim, size: 48)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    labeled("Colour") {
                        HStack(spacing: 12) {
                            ForEach(SavingsGoal.colors, id: \.self) { c in
                                Circle()
                                    .fill(Color(hex: c))
                                    .frame(width: 34, height: 34)
                                    .overlay(Circle().strokeBorder(Color.icing, lineWidth: hex == c ? 3 : 0))
                                    .onTapGesture { hex = c }
                            }
                        }
                    }
                    Button("Create jar") {
                        store.addGoal(name: name, target: target, icon: icon, hex: hex)
                        dismiss()
                    }
                    .buttonStyle(CaneButtonStyle(color: .candyMint, textColor: .night))
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty || target <= 0)
                }
                .padding(20)
            }
            .background(Color.night.ignoresSafeArea())
            .navigationTitle("New savings jar")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    private func labeled<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.ui(13, .semibold)).foregroundColor(.icingDim)
            content()
        }
    }
}

struct DepositView: View {
    @EnvironmentObject var store: TownStore
    @Environment(\.dismiss) private var dismiss
    let goal: SavingsGoal
    @State private var amount: Double = 0
    @State private var withdraw = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(goal.name)
                .font(.display(26))
                .foregroundColor(.icing)
            Text("\(store.money(goal.saved)) saved · \(store.money(max(0, goal.target - goal.saved))) to go")
                .font(.ui(14))
                .foregroundColor(.icingDim)
            Picker("", selection: $withdraw) {
                Text("Add").tag(false)
                Text("Take out").tag(true)
            }
            .pickerStyle(.segmented)
            TextField("0", value: $amount, format: .number)
                .keyboardType(.decimalPad)
                .font(.system(size: 40, weight: .black, design: .serif))
                .foregroundColor(.icing)
                .padding(12)
                .background(RoundedRectangle(cornerRadius: 14).fill(Color.nightSoft))
            HStack(spacing: 8) {
                ForEach([10.0, 25, 50, 100], id: \.self) { v in
                    Button(store.money(v)) { amount = v }
                        .buttonStyle(ChipButtonStyle(color: goal.color, filled: amount == v))
                }
            }
            Spacer()
            Button(withdraw ? "Take out" : "Add to jar") {
                store.deposit(withdraw ? -amount : amount, to: goal)
                dismiss()
            }
            .buttonStyle(CaneButtonStyle(color: withdraw ? .gingerDark : goal.color, textColor: withdraw ? .icing : .night))
            .disabled(amount <= 0)
        }
        .padding(24)
        .background(Color.night.ignoresSafeArea())
    }
}

// MARK: - Lessons

struct LessonsView: View {
    @EnvironmentObject var store: TownStore

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                HStack(spacing: 14) {
                    GingerPerson(pose: .wave).frame(width: 64, height: 80)
                    Text("Short lessons from the Town Hall. Read three cards, answer one question, earn 25 crumbs.")
                        .font(.ui(14))
                        .foregroundColor(.icing)
                }
                .gingerCard()

                ForEach(Array(Lesson.all.enumerated()), id: \.element.id) { i, lesson in
                    let done = store.data.lessonsDone.contains(lesson.id)
                    NavigationLink {
                        LessonView(lesson: lesson)
                    } label: {
                        HStack(spacing: 12) {
                            ZStack {
                                IconTile(icon: lesson.icon, color: lesson.color, size: 46)
                                if done {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.candyMint)
                                        .background(Circle().fill(Color.night))
                                        .offset(x: 18, y: -18)
                                }
                            }
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Lesson \(i + 1)")
                                    .font(.ui(11, .heavy))
                                    .foregroundColor(lesson.color)
                                Text(lesson.title)
                                    .font(.display(16))
                                    .foregroundColor(.icing)
                            }
                            Spacer()
                            if !done {
                                HStack(spacing: 3) {
                                    CookieCoin(size: 14)
                                    Text("+\(lesson.reward)").font(.ui(12, .heavy)).foregroundColor(.gumdrop)
                                }
                            }
                            Image(systemName: "chevron.right").foregroundColor(.icingDim)
                        }
                        .darkCard(padding: 12)
                    }
                    .buttonStyle(.plain)
                }

                Text("Lessons are general education, not personal financial advice.")
                    .font(.ui(12))
                    .foregroundColor(.icingDim)
                    .padding(.top, 6)
            }
            .padding(18)
        }
        .gtScreen()
        .navigationTitle("Town Hall")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct LessonView: View {
    @EnvironmentObject var store: TownStore
    @Environment(\.dismiss) private var dismiss
    let lesson: Lesson
    @State private var page = 0
    @State private var picked: Int?

    private var quizPage: Int { lesson.pages.count }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 6) {
                ForEach(0...quizPage, id: \.self) { i in
                    Capsule()
                        .fill(i <= page ? lesson.color : Color.nightLine)
                        .frame(height: 6)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 10)

            TabView(selection: $page) {
                ForEach(lesson.pages.indices, id: \.self) { i in
                    readingCard(lesson.pages[i], index: i)
                        .tag(i)
                }
                quiz.tag(quizPage)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))

            if page < quizPage {
                Button("Next") {
                    withAnimation { page += 1 }
                }
                .buttonStyle(CaneButtonStyle(color: lesson.color, textColor: .night))
                .padding(.horizontal, 20)
                .padding(.bottom, 16)
            }
        }
        .gtScreen()
        .navigationTitle(lesson.title)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func readingCard(_ text: String, index: Int) -> some View {
        VStack(spacing: 22) {
            Spacer()
            IconTile(icon: lesson.icon, color: lesson.color, size: 80)
            Text(text)
                .font(.system(size: 22, weight: .semibold, design: .serif))
                .foregroundColor(.icing)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 10)
            Spacer()
        }
        .padding(20)
    }

    private var quiz: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Quick check")
                    .font(.ui(13, .heavy))
                    .foregroundColor(lesson.color)
                Text(lesson.question)
                    .font(.display(22, .bold))
                    .foregroundColor(.icing)
                ForEach(lesson.options.indices, id: \.self) { i in
                    Button {
                        guard picked == nil else { return }
                        picked = i
                        if i == lesson.answer {
                            Haptics.success()
                            store.completeLesson(lesson)
                        } else {
                            Haptics.error()
                        }
                    } label: {
                        HStack {
                            Text(lesson.options[i])
                                .font(.ui(16, .semibold))
                                .multilineTextAlignment(.leading)
                            Spacer()
                            if let picked, i == lesson.answer || i == picked {
                                Image(systemName: i == lesson.answer ? "checkmark.circle.fill" : "xmark.circle.fill")
                            }
                        }
                        .foregroundColor(optionText(i))
                        .padding(14)
                        .background(RoundedRectangle(cornerRadius: 14).fill(optionFill(i)))
                    }
                    .buttonStyle(.plain)
                }

                if let picked {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(picked == lesson.answer ? "Correct!" : "Not quite")
                            .font(.display(20))
                            .foregroundColor(picked == lesson.answer ? .candyMint : .candyRed)
                        Text(lesson.takeaway)
                            .font(.ui(15))
                            .foregroundColor(.icing)
                    }
                    .darkCard()

                    if picked == lesson.answer {
                        Button("Back to Town Hall") { dismiss() }
                            .buttonStyle(CaneButtonStyle(color: lesson.color, textColor: .night))
                    } else {
                        Button("Try again") {
                            self.picked = nil
                            withAnimation { page = 0 }
                        }
                        .buttonStyle(CaneButtonStyle(color: .gingerDark))
                    }
                }
            }
            .padding(20)
        }
    }

    private func optionFill(_ i: Int) -> Color {
        guard let picked else { return .nightSoft }
        if i == lesson.answer { return .candyMint }
        if i == picked { return .candyRed }
        return .nightSoft
    }

    private func optionText(_ i: Int) -> Color {
        guard let picked else { return .icing }
        return i == lesson.answer || i == picked ? .night : .icingDim
    }
}
