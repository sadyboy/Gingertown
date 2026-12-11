import SwiftUI

enum Currencies {
    static let common = ["USD", "EUR", "GBP", "UAH", "PLN", "CAD", "AUD", "JPY", "CHF", "SEK", "TRY", "INR", "BRL"]

    static func options(including current: String) -> [String] {
        common.contains(current) ? common : [current] + common
    }
}

struct OnboardingView: View {
    @EnvironmentObject var store: TownStore
    @State private var page = 0
    @State private var townName = ""
    @State private var budget: Double = 1000
    @State private var currency = Locale.current.currency?.identifier ?? "USD"

    private let lastPage = 4

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $page) {
                intro(title: "Welcome to \(AppInfo.name)",
                      text: "Meet Ginny. Your town is built from three good habits: deep focus, new words and smart money.") {
                    GingerPerson(pose: .wave).frame(width: 170, height: 210)
                }
                .tag(0)

                intro(title: "The Focus Factory",
                      text: "Start a batch, put the phone down and work. Leave the app and the cookies burn. Finish and earn crumbs.") {
                    VStack(spacing: 0) {
                        FactoryBuilding().frame(width: 220, height: 160)
                        ConveyorView(running: true, produced: 3).frame(width: 260, height: 70)
                    }
                }
                .tag(1)

                intro(title: "Lollipop Words",
                      text: "Learn English words in jars. Review them in time, or the lollipops start to melt — spaced repetition, sweetened.") {
                    HStack(spacing: 14) {
                        CandyJarView(color: .candyPink, count: 3).frame(width: 90, height: 130)
                        CandyJarView(color: .candyBlue, count: 4, melted: 0.6).frame(width: 90, height: 130)
                        CandyJarView(color: .gumdrop, count: 2).frame(width: 90, height: 130)
                    }
                }
                .tag(2)

                intro(title: "The Gingerbread Bank",
                      text: "Track spending, fill savings jars and learn money basics at the Town Hall. Your town grows with every smart choice.") {
                    BankBuilding().frame(width: 220, height: 180)
                }
                .tag(3)

                setup.tag(4)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))

            HStack(spacing: 8) {
                ForEach(0...lastPage, id: \.self) { i in
                    Capsule()
                        .fill(i == page ? Color.gumdrop : Color.icing.opacity(0.2))
                        .frame(width: i == page ? 22 : 8, height: 8)
                }
            }
            .animation(.spring(), value: page)
            .padding(.bottom, 16)

            Button(page < lastPage ? "Next" : "Found my town") {
                Haptics.tap()
                if page < lastPage {
                    withAnimation { page += 1 }
                } else {
                    store.completeOnboarding(townName: townName, budget: budget, currency: currency)
                }
            }
            .buttonStyle(CaneButtonStyle(color: .candyRed))
            .padding(.horizontal, 24)
            .padding(.bottom, 20)
        }
        .background(GTBackground())
    }

    private func intro<Art: View>(title: String, text: String, @ViewBuilder art: () -> Art) -> some View {
        VStack(spacing: 22) {
            Spacer()
            art()
            Text(title)
                .font(.display(30))
                .foregroundColor(.icing)
                .multilineTextAlignment(.center)
            Text(text)
                .font(.ui(16))
                .foregroundColor(.icingDim)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 30)
            Spacer()
        }
    }

    private var setup: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("Found your town")
                    .font(.display(30))
                    .foregroundColor(.icing)
                    .padding(.top, 30)

                VStack(alignment: .leading, spacing: 8) {
                    Text("Town name")
                        .font(.ui(14, .semibold))
                        .foregroundColor(.icingDim)
                    TextField("Gingertown", text: $townName)
                        .font(.ui(18, .semibold))
                        .foregroundColor(.icing)
                        .padding(14)
                        .background(RoundedRectangle(cornerRadius: 14).fill(Color.nightSoft))
                        .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(Color.nightLine))
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Currency")
                        .font(.ui(14, .semibold))
                        .foregroundColor(.icingDim)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(Currencies.options(including: currency), id: \.self) { code in
                                Button(code) { currency = code }
                                    .buttonStyle(ChipButtonStyle(color: .gumdrop, filled: currency == code))
                            }
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Monthly spending budget")
                        .font(.ui(14, .semibold))
                        .foregroundColor(.icingDim)
                    TextField("1000", value: $budget, format: .number)
                        .keyboardType(.decimalPad)
                        .font(.ui(22, .heavy))
                        .foregroundColor(.icing)
                        .padding(14)
                        .background(RoundedRectangle(cornerRadius: 14).fill(Color.nightSoft))
                        .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(Color.nightLine))
                    Text("You can change this anytime in the Bank or Settings.")
                        .font(.ui(12))
                        .foregroundColor(.icingDim)
                }

                HStack(spacing: 12) {
                    GingerPerson(pose: .cheer).frame(width: 70, height: 86)
                    Text("Every focus minute, reviewed word and logged coin turns into crumbs you can build with.")
                        .font(.ui(14))
                        .foregroundColor(.icing)
                }
                .gingerCard()
            }
            .padding(.horizontal, 24)
        }
        .scrollDismissesKeyboard(.interactively)
    }
}
