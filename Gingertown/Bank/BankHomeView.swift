import SwiftUI
import Charts

struct BankHomeView: View {
    @EnvironmentObject var store: TownStore
    @State private var showAdd = false
    @State private var editBudget = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    vault
                    Button {
                        Haptics.tap()
                        showAdd = true
                    } label: {
                        Label("Log money", systemImage: "plus")
                    }
                    .buttonStyle(CaneButtonStyle(color: .gumdrop, textColor: .night))

                    categoriesCard
                    goalsPreview
                    lessonsPreview
                    recentCard
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 20)
            }
            .gtScreen()
            .navigationTitle("Gingerbread Bank")
            .sheet(isPresented: $showAdd) {
                AddTransactionView()
                    .presentationDetents([.large])
            }
            .sheet(isPresented: $editBudget) {
                BudgetEditView()
                    .presentationDetents([.medium])
            }
        }
    }

    private var vault: some View {
        let month = Date()
        let spent = store.spent(in: month)
        let budget = store.data.settings.monthlyBudget
        let left = budget - spent
        let ratio = budget > 0 ? spent / budget : 0
        let color: Color = ratio < 0.75 ? .candyMint : (ratio < 1 ? .gumdrop : .candyRed)

        return VStack(spacing: 14) {
            HStack {
                Text(Day.monthTitle(month))
                    .font(.display(18))
                    .foregroundColor(.icing)
                Spacer()
                Button {
                    editBudget = true
                } label: {
                    Label("Budget", systemImage: "slider.horizontal.3")
                }
                .buttonStyle(ChipButtonStyle(color: .icing))
            }
            HStack(spacing: 18) {
                ZStack {
                    Circle().stroke(Color.black.opacity(0.25), lineWidth: 16)
                    Circle()
                        .trim(from: 0, to: CGFloat(min(1, ratio)))
                        .stroke(color, style: StrokeStyle(lineWidth: 16, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    Circle()
                        .trim(from: 0, to: CGFloat(min(1, ratio)))
                        .stroke(Color.white.opacity(0.6), style: StrokeStyle(lineWidth: 16, dash: [3, 9]))
                        .rotationEffect(.degrees(-90))
                    VStack(spacing: 0) {
                        Text("\(Int((ratio * 100).rounded()))%")
                            .font(.display(26))
                            .foregroundColor(.icing)
                        Text("used")
                            .font(.ui(11, .bold))
                            .foregroundColor(.icing.opacity(0.75))
                    }
                }
                .frame(width: 120, height: 120)

                VStack(alignment: .leading, spacing: 10) {
                    row("Spent", store.money(spent), .icing)
                    row(left >= 0 ? "Left" : "Over by", store.money(abs(left)), left >= 0 ? .candyMint : .candyRed)
                    row("Income", store.money(store.earned(in: month)), .gumdrop)
                }
            }
            Text(advice(ratio: ratio))
                .font(.ui(13, .semibold))
                .foregroundColor(.icing.opacity(0.85))
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .gingerCard()
    }

    private func row(_ title: String, _ value: String, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(title).font(.ui(12, .semibold)).foregroundColor(.icing.opacity(0.7))
            Text(value).font(.ui(18, .heavy)).foregroundColor(color).lineLimit(1).minimumScaleFactor(0.6)
        }
    }

    private func advice(ratio: Double) -> String {
        let dayOfMonth = Double(Calendar.current.component(.day, from: Date()))
        let daysInMonth = Double(Calendar.current.range(of: .day, in: .month, for: Date())?.count ?? 30)
        let pace = dayOfMonth / daysInMonth
        if store.data.settings.monthlyBudget <= 0 { return "Set a monthly budget to see your pace." }
        if ratio > 1 { return "You're over budget. Pause the wants for a few days." }
        if ratio > pace + 0.1 { return "Spending faster than the month is passing. Slow down a little." }
        return "Nice pace — you're on track for this month."
    }

    private var categoriesCard: some View {
        let data = store.spentByCategory(in: Date())
        return VStack(alignment: .leading, spacing: 12) {
            GTHeader(title: "Where it went", subtitle: "Spending by category this month")
            if data.isEmpty {
                Text("No spending logged this month yet.")
                    .font(.ui(14))
                    .foregroundColor(.icingDim)
            } else {
                Chart(data) { item in
                    BarMark(x: .value("Amount", item.amount), y: .value("Category", item.category.title))
                        .foregroundStyle(item.category.color)
                        .cornerRadius(6)
                        .annotation(position: .trailing) {
                            Text(store.money(item.amount))
                                .font(.ui(11, .bold))
                                .foregroundColor(.icingDim)
                        }
                }
                .chartXAxis(.hidden)
                .chartYAxis {
                    AxisMarks { _ in
                        AxisValueLabel().foregroundStyle(Color.icing)
                    }
                }
                .frame(height: CGFloat(data.count) * 34 + 10)
            }
        }
        .darkCard()
    }

    private var goalsPreview: some View {
        NavigationLink {
            GoalsView()
        } label: {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    GTHeader(title: "Savings jars", subtitle: "\(store.data.goals.count) goals")
                    Image(systemName: "chevron.right").foregroundColor(.icingDim)
                }
                if store.data.goals.isEmpty {
                    Text("Create a jar for something you're saving toward.")
                        .font(.ui(14))
                        .foregroundColor(.icingDim)
                } else {
                    ForEach(store.data.goals.prefix(3)) { g in
                        HStack(spacing: 10) {
                            IconTile(icon: g.icon, color: g.color, size: 34)
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text(g.name).font(.ui(14, .bold)).foregroundColor(.icing)
                                    Spacer()
                                    Text("\(Int(g.progress * 100))%").font(.ui(12, .heavy)).foregroundColor(g.color)
                                }
                                CaneProgress(value: g.progress, color: g.color, height: 7)
                            }
                        }
                    }
                }
            }
            .darkCard()
        }
        .buttonStyle(.plain)
    }

    private var lessonsPreview: some View {
        NavigationLink {
            LessonsView()
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    BankBuilding().frame(width: 70, height: 60)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text("Town Hall lessons")
                        .font(.display(17))
                        .foregroundColor(.icing)
                    Text("\(store.data.lessonsDone.count) of \(Lesson.all.count) complete · +25 crumbs each")
                        .font(.ui(12))
                        .foregroundColor(.icing.opacity(0.85))
                    CaneProgress(value: Double(store.data.lessonsDone.count) / Double(Lesson.all.count),
                                 color: .gumdrop, height: 7)
                }
                Image(systemName: "chevron.right").foregroundColor(.icing)
            }
            .gingerCard()
        }
        .buttonStyle(.plain)
    }

    private var recentCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                GTHeader(title: "Recent")
                NavigationLink("See all") { TransactionsView() }
                    .font(.ui(14, .bold))
                    .foregroundColor(.gumdrop)
            }
            if store.data.transactions.isEmpty {
                EmptyHint(title: "The ledger is empty", text: "Log your first expense or income to start tracking.", pose: .idle)
            } else {
                ForEach(store.data.transactions.prefix(5)) { tx in
                    TransactionRow(tx: tx)
                }
            }
        }
        .darkCard()
    }
}

struct TransactionRow: View {
    @EnvironmentObject var store: TownStore
    let tx: Transaction

    var body: some View {
        HStack(spacing: 12) {
            IconTile(icon: tx.category.icon, color: tx.category.color, size: 38)
            VStack(alignment: .leading, spacing: 2) {
                Text(tx.note.isEmpty ? tx.category.title : tx.note)
                    .font(.ui(15, .semibold))
                    .foregroundColor(.icing)
                    .lineLimit(1)
                Text(tx.date.formatted(date: .abbreviated, time: .omitted))
                    .font(.ui(12))
                    .foregroundColor(.icingDim)
            }
            Spacer()
            Text((tx.kind == .income ? "+" : "−") + store.money(tx.amount))
                .font(.ui(15, .heavy))
                .monospacedDigit()
                .foregroundColor(tx.kind == .income ? .candyMint : .icing)
        }
    }
}

// MARK: - Add transaction

struct AddTransactionView: View {
    @EnvironmentObject var store: TownStore
    @Environment(\.dismiss) private var dismiss

    @State private var kind: TxKind = .expense
    @State private var amountText = ""
    @State private var category: MoneyCategory = .food
    @State private var note = ""
    @State private var date = Date()
    @FocusState private var amountFocused: Bool

    private let columns = [GridItem(.adaptive(minimum: 96), spacing: 10)]

    private var amount: Double {
        Double(amountText.replacingOccurrences(of: ",", with: ".")) ?? 0
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack(spacing: 8) {
                        kindButton(.expense, "Expense", "arrow.up.circle.fill", .candyRed)
                        kindButton(.income, "Income", "arrow.down.circle.fill", .candyMint)
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Amount (\(store.data.settings.currency))")
                            .font(.ui(13, .semibold))
                            .foregroundColor(.icingDim)
                        TextField("0", text: $amountText)
                            .keyboardType(.decimalPad)
                            .focused($amountFocused)
                            .font(.system(size: 44, weight: .black, design: .serif))
                            .foregroundColor(.icing)
                            .padding(14)
                            .background(RoundedRectangle(cornerRadius: 16).fill(Color.nightSoft))
                            .overlay(RoundedRectangle(cornerRadius: 16)
                                .strokeBorder(Color.gumdrop.opacity(0.5), style: StrokeStyle(lineWidth: 1.5, dash: [6, 4])))
                    }

                    if kind == .expense {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Category")
                                .font(.ui(13, .semibold))
                                .foregroundColor(.icingDim)
                            LazyVGrid(columns: columns, spacing: 10) {
                                ForEach(MoneyCategory.expenseCases) { c in
                                    Button {
                                        Haptics.tap()
                                        category = c
                                    } label: {
                                        VStack(spacing: 6) {
                                            Image(systemName: c.icon).font(.system(size: 18, weight: .bold))
                                            Text(c.title).font(.ui(12, .bold)).lineLimit(1).minimumScaleFactor(0.8)
                                        }
                                        .foregroundColor(category == c ? .night : c.color)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 12)
                                        .background(
                                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                                .fill(category == c ? c.color : c.color.opacity(0.14))
                                        )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Note (optional)")
                            .font(.ui(13, .semibold))
                            .foregroundColor(.icingDim)
                        TextField(kind == .expense ? "e.g. Groceries" : "e.g. Salary", text: $note)
                            .font(.ui(16))
                            .foregroundColor(.icing)
                            .padding(12)
                            .background(RoundedRectangle(cornerRadius: 12).fill(Color.nightSoft))
                    }

                    DatePicker("Date", selection: $date, in: ...Date(), displayedComponents: .date)
                        .font(.ui(15, .semibold))
                        .foregroundColor(.icing)

                    Button("Save") {
                        store.addTransaction(amount: amount, kind: kind, category: category, note: note, date: date)
                        dismiss()
                    }
                    .buttonStyle(CaneButtonStyle(color: amount > 0 ? .gumdrop : .gingerDark, textColor: .night))
                    .disabled(amount <= 0)
                }
                .padding(20)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Color.night.ignoresSafeArea())
            .navigationTitle("Log money")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .onAppear { amountFocused = true }
        }
    }

    private func kindButton(_ k: TxKind, _ title: String, _ icon: String, _ color: Color) -> some View {
        Button {
            Haptics.tap()
            kind = k
        } label: {
            Label(title, systemImage: icon)
                .font(.ui(15, .heavy))
                .foregroundColor(kind == k ? .night : color)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Capsule().fill(kind == k ? color : color.opacity(0.14)))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Budget

struct BudgetEditView: View {
    @EnvironmentObject var store: TownStore
    @Environment(\.dismiss) private var dismiss
    @State private var value: Double = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Monthly budget")
                .font(.display(26))
                .foregroundColor(.icing)
            Text("How much do you plan to spend each month? A good start is your income minus what you want to save.")
                .font(.ui(14))
                .foregroundColor(.icingDim)
            TextField("1000", value: $value, format: .number)
                .keyboardType(.decimalPad)
                .font(.system(size: 40, weight: .black, design: .serif))
                .foregroundColor(.icing)
                .padding(14)
                .background(RoundedRectangle(cornerRadius: 16).fill(Color.nightSoft))
            HStack(spacing: 8) {
                ForEach([500.0, 1000, 2000, 3000], id: \.self) { v in
                    Button(store.money(v)) { value = v }
                        .buttonStyle(ChipButtonStyle(color: .gumdrop, filled: value == v))
                }
            }
            Spacer()
            Button("Save budget") {
                store.data.settings.monthlyBudget = max(0, value)
                Haptics.success()
                dismiss()
            }
            .buttonStyle(CaneButtonStyle(color: .gumdrop, textColor: .night))
        }
        .padding(24)
        .background(Color.night.ignoresSafeArea())
        .onAppear { value = store.data.settings.monthlyBudget }
    }
}

// MARK: - All transactions

struct TransactionsView: View {
    @EnvironmentObject var store: TownStore

    var body: some View {
        List {
            ForEach(groupedMonths, id: \.self) { month in
                Section {
                    ForEach(store.transactions(in: month)) { tx in
                        TransactionRow(tx: tx)
                            .listRowBackground(Color.nightSoft)
                            .swipeActions {
                                Button(role: .destructive) {
                                    store.deleteTransaction(tx)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                    }
                } header: {
                    HStack {
                        Text(Day.monthTitle(month))
                        Spacer()
                        Text("−" + store.money(store.spent(in: month)))
                    }
                    .font(.ui(13, .bold))
                    .foregroundColor(.gumdrop)
                }
            }
            Color.clear.frame(height: 60).listRowBackground(Color.clear)
        }
        .scrollContentBackground(.hidden)
        .background(GTBackground())
        .navigationTitle("Ledger")
        .navigationBarTitleDisplayMode(.inline)
        .overlay {
            if store.data.transactions.isEmpty {
                EmptyHint(title: "No transactions", text: "Everything you log will appear here, grouped by month.")
            }
        }
    }

    private var groupedMonths: [Date] {
        var result: [Date] = []
        for tx in store.data.transactions {
            if !result.contains(where: { Day.isSameMonth($0, tx.date) }) {
                result.append(tx.date)
            }
        }
        return result.sorted(by: >)
    }
}
