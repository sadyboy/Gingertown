import SwiftUI

@main
struct GingertownApp: App {
    @StateObject private var store = TownStore()

    init() {
        let nav = UINavigationBarAppearance()
        nav.configureWithTransparentBackground()
        nav.largeTitleTextAttributes = [
            .foregroundColor: UIColor(Color.icing),
            .font: UIFont.designed(.serif, size: 34, weight: .black)
        ]
        nav.titleTextAttributes = [
            .foregroundColor: UIColor(Color.icing),
            .font: UIFont.designed(.serif, size: 18, weight: .bold)
        ]
        UINavigationBar.appearance().standardAppearance = nav
        UINavigationBar.appearance().scrollEdgeAppearance = nav
        UINavigationBar.appearance().compactAppearance = nav
        UINavigationBar.appearance().tintColor = UIColor(Color.gumdrop)
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .preferredColorScheme(.dark)
                .tint(.gumdrop)
        }
    }
}

struct RootView: View {
    @EnvironmentObject var store: TownStore

    var body: some View {
        ZStack(alignment: .top) {
            if store.data.onboarded {
                MainView()
                    .transition(.opacity)
            } else {
                OnboardingView()
                    .transition(.opacity)
            }

            if let toast = store.toast {
                ToastView(toast: toast)
                    .padding(.horizontal, 14)
                    .padding(.top, 4)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .zIndex(5)
                    .onTapGesture { store.toast = nil }
            }
        }
        .animation(.easeInOut(duration: 0.35), value: store.data.onboarded)
    }
}

struct MainView: View {
    @EnvironmentObject var store: TownStore

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $store.tab) {
                TownHomeView()
                    .tag(TownTab.town)
                    .toolbar(.hidden, for: .tabBar)
                FactoryView()
                    .tag(TownTab.factory)
                    .toolbar(.hidden, for: .tabBar)
                WordsHomeView()
                    .tag(TownTab.words)
                    .toolbar(.hidden, for: .tabBar)
                BankHomeView()
                    .tag(TownTab.bank)
                    .toolbar(.hidden, for: .tabBar)
                HallView()
                    .tag(TownTab.hall)
                    .toolbar(.hidden, for: .tabBar)
            }

            CandyTabBar(selection: $store.tab)
                .padding(.horizontal, 14)
                .padding(.bottom, 6)
        }
        .ignoresSafeArea(.keyboard)
    }
}

struct CandyTabBar: View {
    @Binding var selection: TownTab
    @Namespace private var bubble

    var body: some View {
        HStack(spacing: 2) {
            ForEach(TownTab.allCases, id: \.self) { tab in
                let selected = tab == selection
                Button {
                    Haptics.tap()
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) { selection = tab }
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: tab.icon)
                            .font(.system(size: 18, weight: .bold))
                        Text(tab.title)
                            .font(.ui(10, .heavy))
                    }
                    .foregroundColor(selected ? .night : .icing.opacity(0.85))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background {
                        if selected {
                            Capsule()
                                .fill(Color.gumdrop)
                                .matchedGeometryEffect(id: "bubble", in: bubble)
                        }
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(6)
        .background(
            ZStack {
                Capsule().fill(LinearGradient(colors: [.ginger, .gingerDark], startPoint: .top, endPoint: .bottom))
                CrumbTexture(seed: 12, count: 40).clipShape(Capsule())
            }
        )
        .overlay(
            Capsule()
                .strokeBorder(Color.icing.opacity(0.7), style: StrokeStyle(lineWidth: 1.6, dash: [6, 5]))
                .padding(3)
                .allowsHitTesting(false)
        )
        .shadow(color: .black.opacity(0.5), radius: 14, x: 0, y: 8)
    }
}

struct ToastView: View {
    let toast: Toast

    var body: some View {
        HStack(spacing: 12) {
            IconTile(icon: toast.icon, color: toast.color, size: 40)
            VStack(alignment: .leading, spacing: 2) {
                Text(toast.title)
                    .font(.display(16))
                    .foregroundColor(.icing)
                Text(toast.subtitle)
                    .font(.ui(13))
                    .foregroundColor(.icingDim)
                    .lineLimit(2)
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color.nightSoft)
                .shadow(color: .black.opacity(0.5), radius: 14, x: 0, y: 6)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(toast.color.opacity(0.7), style: StrokeStyle(lineWidth: 1.5, dash: [6, 4]))
        )
    }
}
