import Foundation

/// Built-in vocabulary: 6 jars × 15 words. Definitions and examples are original.
enum WordDeck {
    private static func w(_ term: String, _ meaning: String, _ example: String, _ jar: String) -> Word {
        Word(id: "\(jar).\(term.lowercased())", term: term, meaning: meaning, example: example, jar: jar)
    }

    static let builtIn: [Word] = feelings + work + travel + money + time + nature

    static let feelings: [Word] = [
        w("elated", "extremely happy and excited", "She was elated when her small bakery got its first review.", "feelings"),
        w("wistful", "quietly sad while thinking about something you miss", "He gave a wistful smile at the old photo.", "feelings"),
        w("apprehensive", "slightly worried that something bad may happen", "I felt apprehensive before my first exam.", "feelings"),
        w("content", "calmly satisfied with what you have", "After a long walk, the dog lay content by the fire.", "feelings"),
        w("indignant", "angry because something seems unfair", "They were indignant about the sudden price rise.", "feelings"),
        w("serene", "peaceful and untroubled", "The lake looked serene in the early morning.", "feelings"),
        w("overwhelmed", "having too much to handle at once", "With three deadlines, she felt overwhelmed.", "feelings"),
        w("nostalgic", "warmly longing for a happy time in the past", "The smell of cinnamon makes me nostalgic.", "feelings"),
        w("resentful", "bitter about being treated badly", "He grew resentful when nobody thanked him.", "feelings"),
        w("grateful", "feeling thankful for something", "I'm grateful for friends who listen.", "feelings"),
        w("restless", "unable to stay still or relax", "The kids got restless on the long drive.", "feelings"),
        w("sheepish", "a little embarrassed after a mistake", "He gave a sheepish grin after spilling the tea.", "feelings"),
        w("exasperated", "very annoyed after a long frustration", "The teacher sounded exasperated by the noise.", "feelings"),
        w("buoyant", "cheerful and full of hope", "Sales were up and the team was in a buoyant mood.", "feelings"),
        w("ambivalent", "having mixed feelings about something", "I'm ambivalent about moving to a bigger city.", "feelings")
    ]

    static let work: [Word] = [
        w("deadline", "the latest time by which something must be done", "The report deadline is Friday at noon.", "work"),
        w("prioritize", "decide which tasks matter most and do them first", "Prioritize the client email before lunch.", "work"),
        w("delegate", "give part of your work to someone else", "A good manager knows when to delegate.", "work"),
        w("feasible", "possible and practical to do", "Is a two-week launch really feasible?", "work"),
        w("concise", "short and clear, with no extra words", "Keep your summary concise — one page max.", "work"),
        w("collaborate", "work together with others toward a goal", "Designers and engineers collaborate daily.", "work"),
        w("thorough", "careful and complete, checking every detail", "She did a thorough review of the contract.", "work"),
        w("draft", "an early version that will be improved", "Send me a rough draft by tomorrow.", "work"),
        w("benchmark", "a standard used to compare performance", "Last year's sales are our benchmark.", "work"),
        w("insight", "a deep and useful understanding of something", "The survey gave us real insight into users.", "work"),
        w("agenda", "a list of topics to cover in a meeting", "What's on the agenda for today's call?", "work"),
        w("revise", "change something to improve or correct it", "I need to revise my essay before submitting.", "work"),
        w("diligent", "showing steady, careful effort", "Diligent students review a little every day.", "work"),
        w("feedback", "comments that help someone improve", "Thanks for the honest feedback on my slides.", "work"),
        w("milestone", "an important stage in a project", "Finishing the prototype was a big milestone.", "work")
    ]

    static let travel: [Word] = [
        w("itinerary", "a planned route and schedule for a trip", "Our itinerary includes three cities in five days.", "travel"),
        w("layover", "a short stop between two flights", "We had a two-hour layover in Vienna.", "travel"),
        w("customs", "the place where officials check goods entering a country", "We waited forty minutes at customs.", "travel"),
        w("souvenir", "a small thing you buy to remember a place", "She brought back a wooden spoon as a souvenir.", "travel"),
        w("hostel", "a cheap shared place to stay, popular with young travellers", "The hostel had a great rooftop kitchen.", "travel"),
        w("detour", "a longer, different route around something", "Roadworks forced a short detour.", "travel"),
        w("landmark", "a famous building or place that is easy to recognize", "The old clock tower is the city's main landmark.", "travel"),
        w("embark", "get on a ship or plane; begin something new", "We embark at gate 12 in twenty minutes.", "travel"),
        w("currency", "the type of money used in a country", "Check the local currency before you go.", "travel"),
        w("jet lag", "tiredness after flying across time zones", "Jet lag kept me awake until 3 a.m.", "travel"),
        w("off the beaten path", "away from places most tourists visit", "We found a café off the beaten path.", "travel"),
        w("commute", "the regular trip between home and work", "My commute takes twenty minutes by tram.", "travel"),
        w("vacancy", "a free room in a hotel", "The sign said 'No vacancy' — fully booked.", "travel"),
        w("wanderlust", "a strong wish to travel", "Her wanderlust began with a map on her wall.", "travel"),
        w("refund", "money given back to you", "The airline gave us a full refund.", "travel")
    ]

    static let money: [Word] = [
        w("budget", "a plan for how to spend and save money", "Our monthly budget leaves room for fun.", "money"),
        w("income", "money you receive, for example from work", "Her income rose after the promotion.", "money"),
        w("expense", "money spent on something", "Rent is our biggest monthly expense.", "money"),
        w("savings", "money kept for later instead of spending it", "He keeps his savings in a separate account.", "money"),
        w("interest", "extra money paid for borrowing or earned for saving", "The account pays 3% interest per year.", "money"),
        w("inflation", "a general rise in prices over time", "Inflation made groceries more expensive.", "money"),
        w("debt", "money that you owe someone", "They paid off their debt in two years.", "money"),
        w("frugal", "careful not to waste money", "Being frugal helped her save for travel.", "money"),
        w("affordable", "cheap enough for people to buy", "We found an affordable flat near the park.", "money"),
        w("invest", "put money into something hoping it will grow", "Many people invest for retirement.", "money"),
        w("receipt", "a paper or message proving you paid", "Keep the receipt in case you return it.", "money"),
        w("splurge", "spend more than usual on something special", "We splurged on a fancy dinner.", "money"),
        w("deposit", "money put into an account; an upfront payment", "I made a deposit into my savings jar.", "money"),
        w("impulse buy", "something bought suddenly without planning", "Those sunglasses were an impulse buy.", "money"),
        w("emergency fund", "money saved for unexpected problems", "The emergency fund covered the car repair.", "money")
    ]

    static let time: [Word] = [
        w("routine", "the usual order in which you do things", "Reading before bed is part of my routine.", "time"),
        w("procrastinate", "keep delaying something you should do", "I procrastinate when a task feels too big.", "time"),
        w("consistent", "doing something the same way over time", "Consistent practice beats rare marathons.", "time"),
        w("momentum", "energy that keeps progress going", "Small wins help build momentum.", "time"),
        w("punctual", "arriving or doing things on time", "Be punctual — the tour leaves at nine.", "time"),
        w("hectic", "very busy and full of activity", "Mondays are always hectic at the office.", "time"),
        w("leisure", "free time when you can relax", "In her leisure time she paints.", "time"),
        w("persevere", "keep trying despite difficulties", "If you persevere, the language will click.", "time"),
        w("schedule", "a plan of when things will happen", "Let's check our schedules for next week.", "time"),
        w("in the long run", "over a long period in the future", "Saving a little now pays off in the long run.", "time"),
        w("burnout", "exhaustion caused by too much work or stress", "Regular breaks help prevent burnout.", "time"),
        w("habitual", "done regularly, as a habit", "His habitual coffee comes at 10 a.m.", "time"),
        w("timely", "happening at the right or useful moment", "Thanks for the timely reminder!", "time"),
        w("overdue", "late; not done by the expected time", "This library book is a week overdue.", "time"),
        w("streak", "a run of days in a row doing something", "Her reading streak just hit 30 days.", "time")
    ]

    static let nature: [Word] = [
        w("habitat", "the natural home of an animal or plant", "Wetlands are a habitat for many birds.", "nature"),
        w("erosion", "slow wearing away of land by water or wind", "Erosion has shaped these cliffs for centuries.", "nature"),
        w("drought", "a long period with little or no rain", "The drought dried up the river.", "nature"),
        w("species", "a group of living things that can breed together", "Scientists found a new species of frog.", "nature"),
        w("renewable", "able to be replaced naturally, like sun or wind energy", "Solar is a renewable source of power.", "nature"),
        w("hypothesis", "an idea you test with an experiment", "Our hypothesis is that plants grow faster in light.", "nature"),
        w("evaporate", "turn from liquid into gas", "Puddles evaporate quickly in summer.", "nature"),
        w("fertile", "able to grow many plants or produce young", "The valley has fertile soil.", "nature"),
        w("migrate", "move to another region, often with the seasons", "Swallows migrate south in autumn.", "nature"),
        w("ecosystem", "all living things in an area and how they interact", "Bees are vital to the ecosystem.", "nature"),
        w("dormant", "inactive for a period, as if sleeping", "The volcano has been dormant for 300 years.", "nature"),
        w("gravity", "the force that pulls objects toward each other", "Gravity keeps the Moon in orbit.", "nature"),
        w("molecule", "the smallest unit of a substance, made of atoms", "A water molecule has three atoms.", "nature"),
        w("canopy", "the top layer of branches in a forest", "Monkeys live high in the rainforest canopy.", "nature"),
        w("pollinate", "carry pollen so plants can make seeds", "Butterflies help pollinate wildflowers.", "nature")
    ]
}
