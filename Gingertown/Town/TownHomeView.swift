import SwiftUI

struct TownHomeView: View {
    @EnvironmentObject var store: TownStore

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    header
                    scene
                    todayBoard
                    quickActions
                    mayorNote
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 20)
            }
            .gtScreen()
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Welcome back to")
                    .font(.ui(14, .medium))
                    .foregroundColor(.icingDim)
                Text(store.data.townName)
                    .font(.display(30))
                    .foregroundColor(.icing)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
            Spacer()
            CrumbsPill(amount: store.data.crumbs)
        }
        .padding(.top, 10)
    }

    private var scene: some View {
        VStack(spacing: 12) {
            TownSceneView(built: store.data.built, townName: store.data.townName)
                .frame(height: 270)
            HStack(spacing: 10) {
                Text("Lv \(store.level)")
                    .font(.display(16))
                    .foregroundColor(.night)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(Color.gumdrop))
                CaneProgress(value: store.levelProgress, color: .candyRed)
                Text("\(store.data.built.count)/\(Building.all.count) built")
                    .font(.ui(12, .bold))
                    .foregroundColor(.icing)
            }
            .padding(.horizontal, 4)
        }
        .gingerCard(padding: 10)
    }

    private var todayBoard: some View {
        let focus = store.focusMinutes(on: Date())
        let reviews = store.reviewsToday()
        let due = store.dueWords.count
        let checkedIn = store.data.checkInDays.contains(Day.key())

        return VStack(alignment: .leading, spacing: 14) {
            GTHeader(title: "Today's orders", subtitle: "Three ways to earn crumbs")
            orderRow(icon: "timer", color: .candyRed,
                     title: focus > 0 ? "\(focus) min of focus baked" : "Bake one focus batch",
                     done: focus >= 25, progress: min(1, Double(focus) / 25)) { store.tab = .factory }
            orderRow(icon: "character.book.closed.fill", color: .candyPink,
                     title: due > 0 ? "\(due) lollipops are melting" : "Review \(max(0, 10 - reviews)) more words",
                     done: reviews >= 10 && due == 0, progress: min(1, Double(reviews) / 10)) { store.tab = .words }
            orderRow(icon: "building.columns.fill", color: .gumdrop,
                     title: checkedIn ? "Money logged today" : "Log today's spending",
                     done: checkedIn, progress: checkedIn ? 1 : 0) { store.tab = .bank }
        }
        .darkCard()
    }

    private func orderRow(icon: String, color: Color, title: String, done: Bool, progress: Double,
                          action: @escaping () -> Void) -> some View {
        Button {
            Haptics.tap()
            action()
        } label: {
            HStack(spacing: 12) {
                IconTile(icon: done ? "checkmark" : icon, color: done ? .candyMint : color, size: 42)
                VStack(alignment: .leading, spacing: 6) {
                    Text(title)
                        .font(.ui(15, .bold))
                        .foregroundColor(.icing)
                        .strikethrough(done, color: .icingDim)
                    CaneProgress(value: progress, color: done ? .candyMint : color, height: 7)
                }
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.icingDim)
            }
        }
        .buttonStyle(.plain)
    }

    private var quickActions: some View {
        HStack(spacing: 12) {
            NavigationLink {
                TownBuilderView()
            } label: {
                tile(title: "Build", subtitle: "\(Building.all.filter { store.canBuild($0) }.count) ready",
                     icon: "hammer.fill", color: .gumdrop)
            }
            NavigationLink {
                TownStatsView()
            } label: {
                tile(title: "Town report", subtitle: "Last 7 days", icon: "chart.bar.fill", color: .candyBlue)
            }
        }
        .buttonStyle(.plain)
    }

    private func tile(title: String, subtitle: String, icon: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            IconTile(icon: icon, color: color)
            Text(title)
                .font(.display(17))
                .foregroundColor(.icing)
            Text(subtitle)
                .font(.ui(12))
                .foregroundColor(.icingDim)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .darkCard()
    }

    private var mayorNote: some View {
        let notes = [
            "A 25-minute batch is long enough to matter and short enough to start.",
            "Melting lollipops are words your brain is about to forget — review them now.",
            "Small daily spending adds up. Logging it is the first step to control.",
            "Try saying today's new word out loud in a sentence.",
            "Pay yourself first: move a little into a savings jar when money arrives.",
            "Put your phone face-down before a batch. Out of sight, out of mind.",
            "Compare unit prices, not package sizes."
        ]
        let day = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 0
        return HStack(alignment: .top, spacing: 12) {
            GingerPerson(pose: .idle, animated: false)
                .frame(width: 56, height: 70)
            VStack(alignment: .leading, spacing: 4) {
                Text("Ginny says")
                    .font(.display(15))
                    .foregroundColor(.icing)
                Text(notes[day % notes.count])
                    .font(.ui(14))
                    .foregroundColor(.icing.opacity(0.9))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .gingerCard()
    }
}

// MARK: - Builder

struct TownBuilderView: View {
    @EnvironmentObject var store: TownStore
    @State private var confirm: String?

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                TownSceneView(built: store.data.built, townName: store.data.townName)
                    .frame(height: 220)
                    .gingerCard(padding: 8)

                HStack {
                    Text("Spend crumbs to grow your town")
                        .font(.ui(14, .semibold))
                        .foregroundColor(.icingDim)
                    Spacer()
                    CrumbsPill(amount: store.data.crumbs)
                }

                GTHeader(title: "Houses")
                ForEach(Building.houses) { b in
                    BuildRow(building: b)
                }
                GTHeader(title: "Decorations")
                ForEach(Building.decor) { b in
                    BuildRow(building: b)
                }
            }
            .padding(18)
        }
        .gtScreen()
        .navigationTitle("Build")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct BuildRow: View {
    @EnvironmentObject var store: TownStore
    let building: Building

    var body: some View {
        let built = store.data.built.contains(building.id)
        let reqMet = store.requirementMet(building)
        let affordable = store.data.crumbs >= building.price

        HStack(spacing: 14) {
            Group {
                if building.kind == .decor {
                    decorPreview
                } else {
                    GingerHouseView(kind: building.kind, roof: Color(hex: building.roof))
                }
            }
            .frame(width: 58, height: 64)

            VStack(alignment: .leading, spacing: 4) {
                Text(building.name)
                    .font(.display(16))
                    .foregroundColor(.icing)
                Text(building.blurb)
                    .font(.ui(12))
                    .foregroundColor(.icingDim)
                    .lineLimit(2)
                if let req = building.requirement, !built {
                    Label(req.text, systemImage: reqMet ? "checkmark.circle.fill" : "lock.fill")
                        .font(.ui(12, .bold))
                        .foregroundColor(reqMet ? .candyMint : .candyRed)
                }
            }
            Spacer(minLength: 0)

            if built {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 26))
                    .foregroundColor(.candyMint)
            } else {
                Button {
                    store.build(building)
                } label: {
                    HStack(spacing: 4) {
                        CookieCoin(size: 16)
                        Text("\(building.price)")
                    }
                }
                .buttonStyle(ChipButtonStyle(color: .gumdrop, filled: reqMet && affordable))
                .disabled(!reqMet)
            }
        }
        .darkCard(padding: 12)
        .opacity(!built && !reqMet ? 0.7 : 1)
    }

    @ViewBuilder
    private var decorPreview: some View {
        switch building.id {
        case "pines": PineTree()
        case "lamps": CaneLamp()
        case "lanterns": LanternString()
        case "aurora": AuroraView().clipShape(RoundedRectangle(cornerRadius: 10))
        default:
            IconTile(icon: building.id == "rink" ? "figure.skating" : "rectangle.split.3x1.fill",
                     color: Color(hex: building.roof == 0x2B1C14 ? 0xDB9C60 : building.roof), size: 50)
        }
    }
}
