import SwiftUI

struct ReviewLaunch: Identifiable {
    let id = UUID()
    let jar: WordJar?
}

struct WordsHomeView: View {
    @EnvironmentObject var store: TownStore
    @State private var review: ReviewLaunch?
    @State private var showQuiz = false
    @State private var showAdd = false

    private let columns = [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    dailyCard
                    HStack(spacing: 12) {
                        Button {
                            Haptics.tap()
                            showQuiz = true
                        } label: {
                            smallTile(title: "Lolly Match", subtitle: "Quick quiz", icon: "bolt.fill", color: .candyBlue)
                        }
                        Button {
                            Haptics.tap()
                            showAdd = true
                        } label: {
                            smallTile(title: "Add a word", subtitle: "Your own lollipop", icon: "plus", color: .candyPurple)
                        }
                    }
                    .buttonStyle(.plain)

                    shelf
                    statsRow
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 20)
            }
            .gtScreen()
            .navigationTitle("Lollipop Words")
            .navigationDestination(for: WordJar.self) { jar in
                JarDetailView(jar: jar)
            }
            .fullScreenCover(item: $review) { r in
                ReviewSessionView(jar: r.jar)
            }
            .fullScreenCover(isPresented: $showQuiz) {
                LollyQuizView()
            }
            .sheet(isPresented: $showAdd) {
                AddWordView()
                    .presentationDetents([.medium, .large])
            }
        }
    }

    private var dailyCard: some View {
        let due = store.dueWords.count
        let fresh = min(store.newLeftToday, store.allWords.filter { store.progress($0) == nil }.count)
        let queue = due + fresh
        return VStack(spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Daily tasting")
                        .font(.display(22))
                        .foregroundColor(.icing)
                    Text(queue == 0
                         ? "All lollipops are fresh. Come back tomorrow!"
                         : "\(due) melting · \(fresh) new today")
                        .font(.ui(14, .semibold))
                        .foregroundColor(.icing.opacity(0.85))
                }
                Spacer()
                LollipopView(color: .candyPink, melt: due > 0 ? 0.6 : 0, seed: 2)
                    .frame(width: 60, height: 84)
            }
            Button {
                Haptics.thud()
                review = ReviewLaunch(jar: nil)
            } label: {
                Label(queue == 0 ? "Nothing due" : "Start review (\(queue))", systemImage: "play.fill")
            }
            .buttonStyle(CaneButtonStyle(color: queue == 0 ? .gingerDark : .candyRed))
            .disabled(queue == 0)
        }
        .gingerCard()
    }

    private func smallTile(title: String, subtitle: String, icon: String, color: Color) -> some View {
        HStack(spacing: 10) {
            IconTile(icon: icon, color: color, size: 40)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.display(15)).foregroundColor(.icing)
                Text(subtitle).font(.ui(11)).foregroundColor(.icingDim)
            }
            Spacer(minLength: 0)
        }
        .darkCard(padding: 12)
    }

    private var shelf: some View {
        VStack(alignment: .leading, spacing: 12) {
            GTHeader(title: "The candy shelf", subtitle: "Melting jars have words due for review")
            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(WordJar.all) { jar in
                    let words = store.words(in: jar)
                    let met = words.filter { store.progress($0) != nil }
                    let due = words.filter { store.isDue($0) }.count
                    let meltAvg = met.isEmpty ? 0 : met.map { SRS.melt(store.progress($0)) }.reduce(0, +) / Double(met.count)
                    NavigationLink(value: jar) {
                        VStack(spacing: 6) {
                            CandyJarView(color: jar.color,
                                         count: max(1, min(5, met.count / 3 + 1)),
                                         melted: meltAvg)
                                .frame(height: 104)
                                .overlay(alignment: .topTrailing) {
                                    if due > 0 {
                                        Text("\(due)")
                                            .font(.ui(11, .heavy))
                                            .foregroundColor(.icing)
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background(Capsule().fill(Color.candyRed))
                                    }
                                }
                            Text(jar.name)
                                .font(.ui(12, .heavy))
                                .foregroundColor(.icing)
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                            Text("\(met.count)/\(words.count)")
                                .font(.ui(11))
                                .foregroundColor(.icingDim)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            // Wooden shelf plank
            RoundedRectangle(cornerRadius: 4)
                .fill(LinearGradient(colors: [.gingerLight, .gingerDark], startPoint: .top, endPoint: .bottom))
                .frame(height: 10)
        }
        .darkCard()
    }

    private var statsRow: some View {
        HStack(spacing: 10) {
            stat("\(store.masteredCount)", "Mastered", .candyMint)
            stat("\(store.learningCount)", "Learning", .gumdrop)
            stat("\(store.reviewsToday())", "Today", .candyPink)
        }
    }

    private func stat(_ value: String, _ label: String, _ color: Color) -> some View {
        VStack(spacing: 4) {
            Text(value).font(.display(22)).foregroundColor(color)
            Text(label).font(.ui(12, .semibold)).foregroundColor(.icingDim)
        }
        .frame(maxWidth: .infinity)
        .darkCard(padding: 12)
    }
}

// MARK: - Jar detail

struct JarDetailView: View {
    @EnvironmentObject var store: TownStore
    let jar: WordJar
    @State private var review: ReviewLaunch?
    @State private var showAdd = false
    @State private var selected: Word?

    var body: some View {
        let words = store.words(in: jar)
        ScrollView {
            VStack(spacing: 16) {
                HStack(spacing: 16) {
                    CandyJarView(color: jar.color, count: 4).frame(width: 90, height: 120)
                    VStack(alignment: .leading, spacing: 6) {
                        Text(jar.blurb)
                            .font(.ui(15))
                            .foregroundColor(.icing)
                        Text("\(words.filter { (store.progress($0)?.box ?? 0) >= SRS.masteredBox }.count) of \(words.count) mastered")
                            .font(.ui(13, .bold))
                            .foregroundColor(jar.color)
                    }
                    Spacer(minLength: 0)
                }
                .gingerCard()

                if !store.reviewQueue(jar: jar).isEmpty {
                    Button {
                        review = ReviewLaunch(jar: jar)
                    } label: {
                        Label("Study this jar (\(store.reviewQueue(jar: jar).count))", systemImage: "play.fill")
                    }
                    .buttonStyle(CaneButtonStyle(color: .candyRed))
                }

                if jar.id == WordJar.custom.id {
                    Button {
                        showAdd = true
                    } label: {
                        Label("Add a word", systemImage: "plus")
                    }
                    .buttonStyle(CaneButtonStyle(color: .candyPurple))
                    if words.isEmpty {
                        EmptyHint(title: "Your jar is empty", text: "Add words you meet in books, films or at work.")
                    }
                }

                ForEach(words) { word in
                    WordRow(word: word)
                        .onTapGesture { selected = word }
                }
            }
            .padding(18)
        }
        .gtScreen()
        .navigationTitle(jar.name)
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(item: $review) { r in
            ReviewSessionView(jar: r.jar)
        }
        .sheet(isPresented: $showAdd) {
            AddWordView().presentationDetents([.medium, .large])
        }
        .sheet(item: $selected) { w in
            WordDetailSheet(word: w).presentationDetents([.medium])
        }
    }
}

struct WordRow: View {
    @EnvironmentObject var store: TownStore
    let word: Word

    var body: some View {
        let p = store.progress(word)
        let melt = SRS.melt(p)
        HStack(spacing: 12) {
            LollipopView(color: p == nil ? .icingDim : WordJar.find(word.jar).color, melt: melt, seed: Double(word.term.count))
                .frame(width: 32, height: 46)
                .opacity(p == nil ? 0.4 : 1)
            VStack(alignment: .leading, spacing: 3) {
                Text(word.term)
                    .font(.display(17))
                    .foregroundColor(.icing)
                Text(word.meaning)
                    .font(.ui(13))
                    .foregroundColor(.icingDim)
                    .lineLimit(2)
            }
            Spacer(minLength: 0)
            statusBadge(p)
        }
        .darkCard(padding: 12)
    }

    @ViewBuilder
    private func statusBadge(_ p: WordProgress?) -> some View {
        if let p {
            if p.due <= Date() {
                Text("Melting").font(.ui(11, .heavy)).foregroundColor(.candyRed)
            } else if p.box >= SRS.masteredBox {
                Image(systemName: "star.fill").foregroundColor(.gumdrop)
            } else {
                HStack(spacing: 2) {
                    ForEach(0..<SRS.masteredBox, id: \.self) { i in
                        Circle()
                            .fill(i < p.box ? Color.candyMint : Color.nightLine)
                            .frame(width: 6, height: 6)
                    }
                }
            }
        } else {
            Text("New").font(.ui(11, .heavy)).foregroundColor(.icingDim)
        }
    }
}

struct WordDetailSheet: View {
    @EnvironmentObject var store: TownStore
    @Environment(\.dismiss) private var dismiss
    let word: Word

    var body: some View {
        let p = store.progress(word)
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text(word.term)
                    .font(.display(32))
                    .foregroundColor(.icing)
                Spacer()
                LollipopView(color: WordJar.find(word.jar).color, melt: SRS.melt(p), seed: 1)
                    .frame(width: 44, height: 62)
            }
            Text(word.meaning)
                .font(.ui(18, .semibold))
                .foregroundColor(.icing)
            if !word.example.isEmpty {
                Text("“\(word.example)”")
                    .font(.system(size: 16, weight: .regular, design: .serif))
                    .italic()
                    .foregroundColor(.icingDim)
            }
            if let p {
                HStack(spacing: 8) {
                    Chip(icon: "square.stack.fill", text: "Box \(p.box)", color: .candyMint)
                    Chip(icon: "arrow.clockwise", text: "\(p.reviews) reviews", color: .candyBlue)
                    Chip(icon: "calendar", text: p.due.formatted(.dateTime.month().day()), color: .gumdrop)
                }
            }
            Spacer()
            if word.jar == WordJar.custom.id {
                Button("Delete this word", role: .destructive) {
                    store.deleteCustomWord(word)
                    dismiss()
                }
                .font(.ui(15, .semibold))
            }
        }
        .padding(24)
        .background(Color.night.ignoresSafeArea())
    }
}

// MARK: - Add word

struct AddWordView: View {
    @EnvironmentObject var store: TownStore
    @Environment(\.dismiss) private var dismiss
    @State private var term = ""
    @State private var meaning = ""
    @State private var example = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        LollipopView(color: .candyPurple, seed: 3).frame(width: 50, height: 70)
                        Text("Every word you add becomes a lollipop in your own jar.")
                            .font(.ui(14))
                            .foregroundColor(.icingDim)
                    }
                    field("Word or phrase", text: $term, placeholder: "e.g. serendipity")
                    field("Meaning", text: $meaning, placeholder: "a happy accident")
                    field("Example (optional)", text: $example, placeholder: "Finding this café was pure serendipity.")
                    Button("Add to My Lollipops") {
                        store.addCustomWord(term: term, meaning: meaning, example: example)
                        dismiss()
                    }
                    .buttonStyle(CaneButtonStyle(color: .candyPurple))
                    .disabled(term.trimmingCharacters(in: .whitespaces).isEmpty || meaning.trimmingCharacters(in: .whitespaces).isEmpty)
                    .opacity(term.isEmpty || meaning.isEmpty ? 0.6 : 1)
                }
                .padding(20)
            }
            .background(Color.night.ignoresSafeArea())
            .navigationTitle("New lollipop")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    private func field(_ title: String, text: Binding<String>, placeholder: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.ui(13, .semibold)).foregroundColor(.icingDim)
            TextField(placeholder, text: text, axis: .vertical)
                .lineLimit(1...3)
                .font(.ui(17, .semibold))
                .foregroundColor(.icing)
                .padding(12)
                .background(RoundedRectangle(cornerRadius: 12).fill(Color.nightSoft))
                .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Color.nightLine))
        }
    }
}
