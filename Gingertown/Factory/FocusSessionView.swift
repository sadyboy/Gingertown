import SwiftUI

struct FocusSessionView: View {
    @EnvironmentObject var store: TownStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase

    let size: BatchSize
    let label: String
    let taskID: UUID?

    private enum Stage: Equatable {
        case running, done(Int), burned
    }

    @State private var stage: Stage = .running
    @State private var start = Date()
    @State private var leftAt: Date?
    @State private var confirmQuit = false
    @State private var now = Date()

    private let ticker = Timer.publish(every: 0.5, on: .main, in: .common).autoconnect()

    private var total: TimeInterval { TimeInterval(size.minutes * 60) }
    private var elapsed: TimeInterval { min(total, now.timeIntervalSince(start)) }
    private var progress: Double { elapsed / total }

    var body: some View {
        ZStack {
            GTBackground()
            switch stage {
            case .running:
                running
            case .done(let crumbs):
                result(burned: false, crumbs: crumbs)
                    .transition(.scale.combined(with: .opacity))
            case .burned:
                result(burned: true, crumbs: 0)
                    .transition(.opacity)
            }
        }
        .animation(.spring(response: 0.45, dampingFraction: 0.8), value: stage)
        .onAppear {
            start = Date()
            now = start
            Notifier.scheduleBatchDone(after: total)
        }
        .onReceive(ticker) { date in
            guard stage == .running else { return }
            now = date
            if date.timeIntervalSince(start) >= total { finish() }
        }
        .onChange(of: scenePhase) { phase in
            guard stage == .running else { return }
            switch phase {
            case .background:
                leftAt = Date()
            case .active:
                if let leftAt, store.data.settings.strictFocus, Date().timeIntervalSince(leftAt) > 10 {
                    burn()
                }
                leftAt = nil
                now = Date()
                if now.timeIntervalSince(start) >= total && stage == .running { finish() }
            default:
                break
            }
        }
        .confirmationDialog("Stop this batch?", isPresented: $confirmQuit, titleVisibility: .visible) {
            Button("Stop and burn the cookies", role: .destructive) { burn() }
            Button("Keep baking", role: .cancel) {}
        } message: {
            Text("Unfinished batches don't earn crumbs.")
        }
    }

    // MARK: Running

    private var running: some View {
        VStack(spacing: 0) {
            HStack {
                Text(size.name)
                    .font(.display(18))
                    .foregroundColor(.icing)
                Spacer()
                Button {
                    confirmQuit = true
                } label: {
                    Text("Give up")
                        .font(.ui(14, .bold))
                        .foregroundColor(.icingDim)
                }
            }
            .padding(.horizontal, 22)
            .padding(.top, 12)

            Spacer()

            ZStack {
                Circle()
                    .stroke(Color.nightLine, lineWidth: 18)
                Circle()
                    .trim(from: 0, to: CGFloat(progress))
                    .stroke(Color.candyRed, style: StrokeStyle(lineWidth: 18, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Circle()
                    .trim(from: 0, to: CGFloat(progress))
                    .stroke(Color.icing.opacity(0.85), style: StrokeStyle(lineWidth: 18, lineCap: .butt, dash: [4, 10]))
                    .rotationEffect(.degrees(-90))
                VStack(spacing: 6) {
                    Text(timeString(total - elapsed))
                        .font(.system(size: 58, weight: .black, design: .serif))
                        .monospacedDigit()
                        .foregroundColor(.icing)
                    Text(label)
                        .font(.ui(15, .semibold))
                        .foregroundColor(.icingDim)
                        .lineLimit(2)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 30)
                }
            }
            .frame(width: 290, height: 290)
            .animation(.linear(duration: 0.5), value: progress)

            Spacer()

            HStack(spacing: 6) {
                ForEach(0..<size.cookies, id: \.self) { i in
                    CookieCoin(size: 22)
                        .opacity(i < Int(progress * Double(size.cookies)) ? 1 : 0.18)
                        .scaleEffect(i < Int(progress * Double(size.cookies)) ? 1 : 0.8)
                }
            }
            .animation(.spring(), value: Int(progress * Double(size.cookies)))
            .padding(.horizontal, 16)

            ConveyorView(running: true, produced: Int(progress * Double(size.cookies)))
                .frame(height: 80)
                .padding(.horizontal, 8)

            Text("Phone down. Ginny is watching the oven.")
                .font(.ui(13))
                .foregroundColor(.icingDim)
                .padding(.bottom, 30)
        }
    }

    private func timeString(_ seconds: TimeInterval) -> String {
        let s = max(0, Int(ceil(seconds)))
        return String(format: "%02d:%02d", s / 60, s % 60)
    }

    private func finish() {
        guard stage == .running else { return }
        Notifier.cancelBatch()
        let crumbs = store.recordFocus(minutes: size.minutes, label: label, completed: true, start: start)
        Haptics.success()
        stage = .done(crumbs)
    }

    private func burn() {
        guard stage == .running else { return }
        Notifier.cancelBatch()
        let minutesDone = Int(elapsed / 60)
        store.recordFocus(minutes: minutesDone, label: label, completed: false, start: start)
        stage = .burned
    }

    // MARK: Result

    private func result(burned: Bool, crumbs: Int) -> some View {
        VStack(spacing: 18) {
            Spacer()
            GingerPerson(pose: burned ? .sleepy : .cheer)
                .frame(width: 160, height: 200)
            Text(burned ? "The batch burned" : "Batch complete!")
                .font(.display(32))
                .foregroundColor(.icing)
            Text(burned
                 ? "No worries — every baker burns a few. Try a shorter batch next time."
                 : "\(size.minutes) minutes of real focus on “\(label)”.")
                .font(.ui(16))
                .foregroundColor(.icingDim)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 30)

            if !burned {
                HStack(spacing: 10) {
                    HStack(spacing: 6) {
                        CookieCoin(size: 22)
                        Text("+\(crumbs) crumbs").font(.ui(16, .heavy)).foregroundColor(.gumdrop)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(Color.gumdrop.opacity(0.15)))
                    Chip(icon: "star.fill", text: "+\(size.minutes) XP", color: .candyMint)
                }
            }
            Spacer()
            VStack(spacing: 12) {
                if !burned, let taskID, let task = store.data.tasks.first(where: { $0.id == taskID }), !task.done {
                    Button {
                        store.toggleTask(task)
                        dismiss()
                    } label: {
                        Label("Mark task as done", systemImage: "checkmark.circle.fill")
                    }
                    .buttonStyle(CaneButtonStyle(color: .candyMint))
                }
                Button(burned ? "Close" : "Back to the factory") { dismiss() }
                    .buttonStyle(CaneButtonStyle(color: burned ? .gingerDark : .candyRed))
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
    }
}

// MARK: - History

struct FocusHistoryView: View {
    @EnvironmentObject var store: TownStore

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                HStack(spacing: 10) {
                    stat("\(store.completedBatches)", "Baked", .candyMint)
                    stat("\(store.burnedBatches)", "Burned", .candyRed)
                    stat("\(store.totalFocusMinutes)", "Minutes", .gumdrop)
                }
                if store.data.sessions.isEmpty {
                    EmptyHint(title: "No batches yet", text: "Your finished and burned batches will show up here.", pose: .sleepy)
                }
                ForEach(store.data.sessions.reversed()) { s in
                    HStack(spacing: 12) {
                        IconTile(icon: s.completed ? "checkmark" : "flame.fill",
                                 color: s.completed ? .candyMint : .candyRed, size: 40)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(s.label)
                                .font(.ui(15, .bold))
                                .foregroundColor(.icing)
                            Text(s.start.formatted(date: .abbreviated, time: .shortened))
                                .font(.ui(12))
                                .foregroundColor(.icingDim)
                        }
                        Spacer()
                        Text(s.completed ? "\(s.minutes) min" : "burned")
                            .font(.ui(14, .heavy))
                            .foregroundColor(s.completed ? .gumdrop : .candyRed)
                    }
                    .darkCard(padding: 12)
                }
            }
            .padding(18)
        }
        .gtScreen()
        .navigationTitle("Batch history")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func stat(_ value: String, _ label: String, _ color: Color) -> some View {
        VStack(spacing: 4) {
            Text(value).font(.display(24)).foregroundColor(color)
            Text(label).font(.ui(12, .semibold)).foregroundColor(.icingDim)
        }
        .frame(maxWidth: .infinity)
        .darkCard(padding: 12)
    }
}
