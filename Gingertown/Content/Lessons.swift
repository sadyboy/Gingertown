import SwiftUI

/// Short money lessons from the Town Hall. Original educational content (not financial advice).
struct Lesson: Identifiable {
    let id: String
    let title: String
    let icon: String
    let hex: UInt32
    let pages: [String]
    let question: String
    let options: [String]
    let answer: Int
    let takeaway: String

    var color: Color { Color(hex: hex) }
    let reward = 25

    static let all: [Lesson] = [
        Lesson(id: "needs_wants", title: "Needs vs. Wants", icon: "scalemass.fill", hex: 0xFFC845,
               pages: [
                "A need is something you must have to live and work: food, a home, basic clothes, getting to your job or school.",
                "A want makes life nicer but you could live without it: a new game, takeaway coffee, the latest phone.",
                "Wants are not bad! The trick is to cover needs first, then choose wants on purpose instead of by habit."
               ],
               question: "Which of these is usually a need?",
               options: ["A monthly bus pass to get to work", "A third pair of sneakers", "A movie streaming upgrade", "A new phone case"],
               answer: 0,
               takeaway: "Pay for needs first, then pick the wants that truly make you happy."),
        Lesson(id: "rule_503020", title: "The 50/30/20 Recipe", icon: "chart.pie.fill", hex: 0x5AA9F5,
               pages: [
                "A simple budget recipe: about 50% of income for needs, 30% for wants, and 20% for savings or paying off debt.",
                "It's a starting point, not a law. In an expensive city needs might take 60%, so you adjust the other parts.",
                "Write your own split in the Bank. Seeing it every day makes it much easier to stick to."
               ],
               question: "With an income of 1,000, how much goes to savings in the 50/30/20 rule?",
               options: ["50", "200", "300", "500"],
               answer: 1,
               takeaway: "Give every part of your money a job before the month starts."),
        Lesson(id: "emergency", title: "The Emergency Jar", icon: "cross.case.fill", hex: 0xE5484D,
               pages: [
                "Life brings surprises: a broken phone, a doctor's visit, a sudden trip home.",
                "An emergency fund is money set aside only for those moments. Many people aim for 3–6 months of basic costs.",
                "Start tiny. Even a small jar stops a surprise from turning into debt."
               ],
               question: "What is an emergency fund for?",
               options: ["Holiday shopping", "Unexpected, necessary costs", "Buying shares", "Daily coffee"],
               answer: 1,
               takeaway: "Build a small safety jar first — it protects every other goal."),
        Lesson(id: "compound", title: "Compound Interest Magic", icon: "chart.line.uptrend.xyaxis", hex: 0x3CC7A0,
               pages: [
                "Interest is money paid to you for saving (or by you for borrowing).",
                "Compound interest means you also earn interest on interest you earned before. Your pile grows faster each year.",
                "Time is the secret ingredient: starting early with small amounts can beat starting late with big ones."
               ],
               question: "You save 100 at 10% compound interest per year. After 2 years you have…",
               options: ["120", "121", "110", "200"],
               answer: 1,
               takeaway: "Start early. Time makes small savings grow surprisingly big."),
        Lesson(id: "inflation", title: "Why Prices Rise", icon: "arrow.up.right.circle.fill", hex: 0xFF8FB1,
               pages: [
                "Inflation is the slow rise of prices over time. The same cookie may cost more next year.",
                "That means cash under the mattress quietly loses buying power.",
                "Savings that earn interest help your money keep up with rising prices."
               ],
               question: "If inflation is 5% and your savings earn 0%, your money's buying power…",
               options: ["Grows by 5%", "Stays exactly the same", "Shrinks over time", "Doubles"],
               answer: 2,
               takeaway: "Idle cash shrinks a little every year — let savings work for you."),
        Lesson(id: "leaks", title: "Budget Leaks", icon: "drop.triangle.fill", hex: 0xA78BFA,
               pages: [
                "Small repeated costs add up: a snack every day, unused subscriptions, delivery fees.",
                "3 a day is about 90 a month — and over 1,000 a year.",
                "Look through a month of spending once. Cancel what you forgot you even had."
               ],
               question: "A 3-per-day habit costs roughly how much per year?",
               options: ["About 100", "About 365", "About 1,100", "About 3,000"],
               answer: 2,
               takeaway: "Hunt for small leaks — they sink big ships."),
        Lesson(id: "debt", title: "The Cost of Borrowing", icon: "creditcard.fill", hex: 0xDB9C60,
               pages: [
                "When you borrow, you pay back more than you got — that extra is interest.",
                "Credit cards often have high interest. Paying only the minimum can keep you in debt for years.",
                "If you have several debts, paying off the highest-interest one first usually saves the most."
               ],
               question: "Which debt is usually smartest to pay off first?",
               options: ["The one with the highest interest rate", "The newest one", "The smallest monthly bill", "It doesn't matter"],
               answer: 0,
               takeaway: "Borrow rarely, and tackle high-interest debt first."),
        Lesson(id: "smart_goals", title: "Sweet SMART Goals", icon: "target", hex: 0x8BC34A,
               pages: [
                "Vague goals like 'save more' are easy to forget.",
                "SMART goals are Specific, Measurable, Achievable, Relevant and Time-bound: 'Save 300 for a bike by June'.",
                "Break a goal into small steps — 25 a week feels doable and keeps you moving."
               ],
               question: "Which goal is SMART?",
               options: ["Be better with money", "Save 600 for a laptop in 6 months", "Spend less someday", "Get rich"],
               answer: 1,
               takeaway: "Name it, size it, date it — then save a little every week."),
        Lesson(id: "unit_price", title: "Compare Unit Prices", icon: "magnifyingglass", hex: 0x5AA9F5,
               pages: [
                "A bigger pack isn't always cheaper. Compare the price per kilo, litre or piece.",
                "Many shops show a small 'unit price' on the label — that's the honest number.",
                "Only buy in bulk if you will really use it before it spoils."
               ],
               question: "Pack A costs 2 for 500 g. Pack B costs 3 for 1 kg. Which is cheaper per kilo?",
               options: ["Pack A", "Pack B", "They are equal", "Can't tell"],
               answer: 1,
               takeaway: "Price per unit beats the big red sale sign."),
        Lesson(id: "scams", title: "Spotting Scams", icon: "exclamationmark.shield.fill", hex: 0xE5484D,
               pages: [
                "Scammers create urgency: 'Act now or lose your account!'",
                "Real banks never ask for your password, PIN or full card code by message or call.",
                "When in doubt, stop, hang up, and contact the company through its official app or website."
               ],
               question: "A message asks for your card PIN to 'unlock' your account. You should…",
               options: ["Reply quickly", "Send only half the PIN", "Ignore it and contact the bank yourself", "Forward it to friends"],
               answer: 2,
               takeaway: "Urgency + secrets = scam. Pause and verify.")
    ]
}
