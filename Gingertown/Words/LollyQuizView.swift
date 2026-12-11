import SwiftUI

/// "Lolly Match": read a meaning, pick the right word before the lollipop melts.
struct LollyQuizView: View {
    @EnvironmentObject var store: TownStore
    @Environment(\.dismiss) private var dismiss

    private struct Question {
        let word: Word
        let options: [Word]
    }

    private let total = 10
    private let perQuestion: Double = 12

    @State private var questions: [Question] = []
    @State private var index = 0
    @State private var correct = 0
    @State private var picked: String?
    @State private var timeLeft: Double = 12
    @State private var earned: Int?

    private let ticker = Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            GTBackground()
            if let earned {
                result(earned)
            } else if let q = questions[safe: index] {
                question(q)
            }
        }
        .onAppear(perform: build)
        .onReceive(ticker) { _ in
            guard earned == nil, picked == nil, !questions.isEmpty else { return }
            timeLeft = max(0, timeLeft - 0.1)
            if timeLeft <= 0 { choose(nil) }
        }
    }

    private func build() {
        guard questions.isEmpty else { return }
        let known = store.knownWords
        let pool = known.count >= 8 ? known : Array(WordDeck.builtIn.shuffled().prefix(40)) + known
        var unique: [Word] = []
        var seen = Set<String>()
        for w in pool.shuffled() where !seen.contains(w.term.lowercased()) {
            seen.insert(w.term.lowercased())
            unique.append(w)
        }
        let distractorPool = unique.count >= 4 ? unique : WordDeck.builtIn
        questions = unique.prefix(total).map { w -> Question in
            let others = distractorPool.filter { $0.term.lowercased() != w.term.lowercased() }.shuffled().prefix(3)
            return Question(word: w, options: (Array(others) + [w]).shuffled())
        }
        timeLeft = perQuestion
    }

    private func question(_ q: Question) -> some View {
        let melt = 1 - timeLeft / perQuestion
        return VStack(spacing: 0) {
            HStack {
                Button { dismiss() } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.icing)
                        .frame(width: 36, height: 36)
                        .background(Circle().fill(Color.nightSoft))
                }
                Spacer()
                Text("Lolly Match")
                    .font(.display(18))
                    .foregroundColor(.icing)
                Spacer()
                Text("\(correct) ✓")
                    .font(.ui(15, .heavy))
                    .foregroundColor(.candyMint)
                    .frame(width: 44)
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)

            CaneProgress(value: Double(index) / Double(questions.count), color: .candyBlue, height: 8)
                .padding(.horizontal, 18)
                .padding(.top, 10)

            Spacer()

            LollipopView(color: WordJar.find(q.word.jar).color, melt: melt, seed: Double(index))
                .frame(width: 80, height: 110)
                .animation(.linear(duration: 0.1), value: melt)

            Text("Which word means…")
                .font(.ui(14, .semibold))
                .foregroundColor(.icingDim)
                .padding(.top, 12)
            Text(q.word.meaning)
                .font(.display(24, .bold))
                .foregroundColor(.icing)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 26)
                .padding(.top, 6)
                .minimumScaleFactor(0.6)

            Spacer()

            VStack(spacing: 10) {
                ForEach(q.options) { option in
                    Button {
                        choose(option)
                    } label: {
                        Text(option.term)
                            .font(.display(19, .bold))
                            .foregroundColor(textColor(option, q))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .background(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(fill(option, q))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .strokeBorder(Color.nightLine, lineWidth: picked == nil ? 1.5 : 0)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 30)
        }
    }

    private func fill(_ option: Word, _ q: Question) -> Color {
        guard picked != nil else { return .nightSoft }
        if option.id == q.word.id { return .candyMint }
        if option.id == picked { return .candyRed }
        return .nightSoft
    }

    private func textColor(_ option: Word, _ q: Question) -> Color {
        guard picked != nil else { return .icing }
        return option.id == q.word.id || option.id == picked ? .night : .icingDim
    }

    private func choose(_ option: Word?) {
        guard picked == nil, let q = questions[safe: index] else { return }
        picked = option?.id ?? "timeout"
        if option?.id == q.word.id {
            correct += 1
            Haptics.success()
        } else {
            Haptics.error()
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) {
            picked = nil
            if index + 1 >= questions.count {
                earned = store.recordQuiz(correct: correct, total: questions.count)
            } else {
                index += 1
                timeLeft = perQuestion
            }
        }
    }

    private func result(_ crumbs: Int) -> some View {
        VStack(spacing: 18) {
            Spacer()
            GingerPerson(pose: correct >= questions.count / 2 ? .cheer : .idle)
                .frame(width: 150, height: 190)
            Text("\(correct) / \(questions.count)")
                .font(.display(48))
                .foregroundColor(.icing)
            Text(correct == questions.count ? "Perfect match! +10 bonus crumbs." : "Every match makes the words stick.")
                .font(.ui(16))
                .foregroundColor(.icingDim)
            HStack(spacing: 6) {
                CookieCoin(size: 22)
                Text("+\(crumbs) crumbs").font(.ui(16, .heavy)).foregroundColor(.gumdrop)
            }
            Spacer()
            VStack(spacing: 12) {
                Button("Play again") {
                    questions = []
                    index = 0
                    correct = 0
                    earned = nil
                    build()
                }
                .buttonStyle(CaneButtonStyle(color: .candyBlue))
                Button("Done") { dismiss() }
                    .buttonStyle(CaneButtonStyle(color: .gingerDark))
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
    }
}
