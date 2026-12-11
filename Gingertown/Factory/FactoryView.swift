import SwiftUI

struct BatchLaunch: Identifiable {
    let id = UUID()
    let size: BatchSize
    let label: String
    let taskID: UUID?
}

struct FactoryView: View {
    @EnvironmentObject var store: TownStore
    @State private var size: BatchSize = .classic
    @State private var selectedTask: UUID?
    @State private var newTask = ""
    @State private var launch: BatchLaunch?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    factoryCard
                    sizePicker
                    tasksCard

                    Button {
                        Haptics.thud()
                        let task = store.data.tasks.first { $0.id == selectedTask }
                        launch = BatchLaunch(size: size, label: task?.title ?? "Free focus", taskID: task?.id)
                    } label: {
                        Label("Start \(size.name.lowercased())", systemImage: "flame.fill")
                    }
                    .buttonStyle(CaneButtonStyle(color: .candyRed))

                    Text(store.data.settings.strictFocus
                         ? "Strict mode: leaving the app for more than 10 seconds burns the batch."
                         : "Relaxed mode: the timer keeps going even if you leave the app.")
                        .font(.ui(12))
                        .foregroundColor(.icingDim)
                        .multilineTextAlignment(.center)

                    machines

                    NavigationLink {
                        FocusHistoryView()
                    } label: {
                        HStack {
                            IconTile(icon: "clock.arrow.circlepath", color: .candyBlue, size: 40)
                            Text("Batch history")
                                .font(.display(16))
                                .foregroundColor(.icing)
                            Spacer()
                            Image(systemName: "chevron.right").foregroundColor(.icingDim)
                        }
                        .darkCard(padding: 12)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 20)
            }
            .gtScreen()
            .navigationTitle("Focus Factory")
            .fullScreenCover(item: $launch) { l in
                FocusSessionView(size: l.size, label: l.label, taskID: l.taskID)
            }
        }
    }

    private var factoryCard: some View {
        VStack(spacing: 8) {
            FactoryBuilding(running: false)
                .frame(height: 150)
            ConveyorView(running: false, produced: 0)
                .frame(height: 60)
            HStack(spacing: 8) {
                Chip(icon: "sun.max.fill", text: "\(store.focusMinutes(on: Date())) min today", color: .gumdrop)
                Chip(icon: "flame.fill", text: "\(store.focusStreak)-day streak", color: .candyRed)
                Chip(icon: "sum", text: "\(store.totalFocusMinutes / 60)h total", color: .candyMint)
            }
        }
        .gingerCard(padding: 12)
    }

    private var sizePicker: some View {
        VStack(alignment: .leading, spacing: 10) {
            GTHeader(title: "Batch size")
            HStack(spacing: 10) {
                ForEach(BatchSize.allCases) { s in
                    let on = s == size
                    Button {
                        Haptics.tap()
                        size = s
                    } label: {
                        VStack(spacing: 6) {
                            Text("\(s.minutes)")
                                .font(.display(24))
                            Text("min")
                                .font(.ui(11, .bold))
                            HStack(spacing: 2) {
                                CookieCoin(size: 11)
                                Text("×\(s.cookies)").font(.ui(10, .bold))
                            }
                        }
                        .foregroundColor(on ? .night : .icing)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(on ? Color.gumdrop : Color.nightSoft)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .strokeBorder(on ? Color.clear : Color.nightLine, lineWidth: 1.5)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var tasksCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            GTHeader(title: "What are you baking?", subtitle: "Pick a task to focus on, or bake freely")
            HStack(spacing: 8) {
                TextField("Add a task…", text: $newTask)
                    .font(.ui(15))
                    .foregroundColor(.icing)
                    .padding(12)
                    .background(RoundedRectangle(cornerRadius: 12).fill(Color.night))
                    .submitLabel(.done)
                    .onSubmit(addTask)
                Button(action: addTask) {
                    Image(systemName: "plus")
                        .font(.system(size: 16, weight: .heavy))
                        .foregroundColor(.night)
                        .frame(width: 44, height: 44)
                        .background(Circle().fill(Color.gumdrop))
                }
            }
            if store.data.tasks.isEmpty {
                Text("No tasks yet. Add one, or just press Start.")
                    .font(.ui(13))
                    .foregroundColor(.icingDim)
            }
            ForEach(store.data.tasks.prefix(8)) { task in
                let selected = selectedTask == task.id
                HStack(spacing: 12) {
                    Button {
                        store.toggleTask(task)
                    } label: {
                        Image(systemName: task.done ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 22))
                            .foregroundColor(task.done ? .candyMint : .icingDim)
                    }
                    .buttonStyle(.plain)
                    Text(task.title)
                        .font(.ui(15, .semibold))
                        .foregroundColor(task.done ? .icingDim : .icing)
                        .strikethrough(task.done)
                    Spacer()
                    if selected {
                        Text("Focusing")
                            .font(.ui(11, .heavy))
                            .foregroundColor(.night)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Capsule().fill(Color.gumdrop))
                    }
                }
                .padding(10)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(selected ? Color.gumdrop.opacity(0.12) : Color.night.opacity(0.6))
                )
                .contentShape(Rectangle())
                .onTapGesture {
                    Haptics.tap()
                    selectedTask = selected ? nil : task.id
                }
                .contextMenu {
                    Button(role: .destructive) {
                        if selected { selectedTask = nil }
                        store.deleteTask(task)
                    } label: {
                        Label("Delete task", systemImage: "trash")
                    }
                }
            }
        }
        .darkCard()
    }

    private func addTask() {
        store.addTask(newTask)
        newTask = ""
    }

    private var machines: some View {
        VStack(alignment: .leading, spacing: 10) {
            GTHeader(title: "Machines", subtitle: "Unlocked by total focus time")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(Machine.all) { m in
                        let unlocked = store.isUnlocked(m)
                        VStack(spacing: 8) {
                            IconTile(icon: unlocked ? m.icon : "lock.fill", color: unlocked ? m.color : .icingDim, size: 52)
                            Text(m.name)
                                .font(.ui(13, .bold))
                                .foregroundColor(.icing)
                                .lineLimit(1)
                            Text(unlocked ? m.blurb : "\(m.unlockMinutes) min")
                                .font(.ui(11))
                                .foregroundColor(.icingDim)
                                .multilineTextAlignment(.center)
                                .lineLimit(2)
                                .frame(height: 28)
                        }
                        .frame(width: 120)
                        .darkCard(padding: 10)
                        .opacity(unlocked ? 1 : 0.6)
                    }
                }
                .padding(.vertical, 6)
            }
        }
    }
}
