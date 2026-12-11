import SwiftUI

struct ReviewSessionView: View {
    @EnvironmentObject var store: TownStore
    @Environment(\.dismiss) private var dismiss
    let jar: WordJar?

    @State private var queue: [Word] = []
    @State private var index = 0
    @State private var revealed = false
    @State private var loaded = false
    @State private var reviewed = 0
    @State private var easyCount = 0
    @State private var requeued: Set<String> = []

    var body: some View {
        ZStack {
            GTBackground()
            if loaded && index >= queue.count {
                finished
                    .transition(.opacity)
            } else if let word = queue[safe: index] {
                session(word)
            }
        }
        .onAppear {
            guard !loaded else { return }
            queue = store.reviewQueue(jar: jar)
            loaded = true
        }
    }

    private func session(_ word: Word) -> some View {
        let jarColor = WordJar.find(word.jar).color
        let isNew = store.progress(word) == nil
        return VStack(spacing: 0) {
            HStack {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.icing)
                        .frame(width: 36, height: 36)
                        .background(Circle().fill(Color.nightSoft))
                }
                CaneProgress(value: Double(index) / Double(max(1, queue.count)), color: .candyPink, height: 10)
                Text("\(index + 1)/\(queue.count)")
                    .font(.ui(13, .bold))
                    .monospacedDigit()
                    .foregroundColor(.icingDim)
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)

            Spacer()

            Button {
                Haptics.tap()
                withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) { revealed.toggle() }
            } label: {
                ZStack {
                    cardFront(word, color: jarColor, isNew: isNew)
                        .opacity(revealed ? 0 : 1)
                    cardBack(word, color: jarColor)
                        .opacity(revealed ? 1 : 0)
                        .rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
                }
                .rotation3DEffect(.degrees(revealed ? 180 : 0), axis: (x: 0, y: 1, z: 0))
                .frame(height: 380)
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 22)
            .id(word.id)

            Spacer()

            if revealed {
                HStack(spacing: 10) {
                    gradeButton("Forgot", icon: "arrow.uturn.left", color: .candyRed) { answer(word, .forgot) }
                    gradeButton("Hard", icon: "tortoise.fill", color: .gumdrop) { answer(word, .hard) }
                    gradeButton("Got it", icon: "checkmark", color: .candyMint) { answer(word, .easy) }
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 30)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            } else {
                Text("Tap the card to reveal the meaning")
                    .font(.ui(14))
                    .foregroundColor(.icingDim)
                    .padding(.bottom, 44)
            }
        }
    }

    private func cardFront(_ word: Word, color: Color, isNew: Bool) -> some View {
        VStack(spacing: 18) {
            if isNew {
                Text("NEW LOLLIPOP")
                    .font(.ui(12, .heavy))
                    .foregroundColor(.night)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(Color.gumdrop))
            }
            LollipopView(color: color, melt: SRS.melt(store.progress(word)), seed: Double(word.term.count))
                .frame(width: 100, height: 140)
            Text(word.term)
                .font(.display(38))
                .foregroundColor(.icing)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.5)
            Text(WordJar.find(word.jar).name)
                .font(.ui(13, .bold))
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .darkCard(padding: 20)
        .icingBorder()
    }

    private func cardBack(_ word: Word, color: Color) -> some View {
        VStack(spacing: 16) {
            Text(word.term)
                .font(.display(26))
                .foregroundColor(.icing)
            Text(word.meaning)
                .font(.ui(21, .bold))
                .foregroundColor(.icing)
                .multilineTextAlignment(.center)
            if !word.example.isEmpty {
                Text("“\(word.example)”")
                    .font(.system(size: 17, design: .serif))
                    .italic()
                    .foregroundColor(.icing.opacity(0.85))
                    .multilineTextAlignment(.center)
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .candyCard(color.opacity(0.85), padding: 20)
    }

    private func gradeButton(_ title: String, icon: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon).font(.system(size: 18, weight: .heavy))
                Text(title).font(.ui(14, .heavy))
            }
            .foregroundColor(.night)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(color))
        }
        .buttonStyle(.plain)
    }

    private func answer(_ word: Word, _ grade: Grade) {
        store.grade(word, grade)
        reviewed += 1
        if grade == .easy {
            easyCount += 1
            Haptics.success()
        } else {
            Haptics.tap()
        }
        if grade == .forgot && !requeued.contains(word.id) {
            requeued.insert(word.id)
            queue.append(word)
        }
        withAnimation(.easeInOut(duration: 0.2)) {
            revealed = false
            index += 1
        }
    }

    private var finished: some View {
        VStack(spacing: 18) {
            Spacer()
            GingerPerson(pose: reviewed > 0 ? .cheer : .idle)
                .frame(width: 150, height: 190)
            Text(reviewed > 0 ? "Sweet session!" : "Nothing to review")
                .font(.display(32))
                .foregroundColor(.icing)
            Text(reviewed > 0
                 ? "You tasted \(reviewed) lollipops and knew \(easyCount) of them right away."
                 : "All lollipops are fresh. Try a Lolly Match quiz or add your own words.")
                .font(.ui(16))
                .foregroundColor(.icingDim)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 30)
            if reviewed > 0 {
                HStack(spacing: 6) {
                    CookieCoin(size: 22)
                    Text("+\(reviewed + easyCount) crumbs").font(.ui(16, .heavy)).foregroundColor(.gumdrop)
                }
            }
            Spacer()
            Button("Back to the shelf") { dismiss() }
                .buttonStyle(CaneButtonStyle(color: .candyRed))
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
        }
    }
}

extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
