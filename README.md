# Gingertown — iOS 16 game (SwiftUI)

All in-app content is in English. All graphics are drawn in code, with no third-party images: Ginny the gingerbread mascot, the town and its buildings, lollipops, jars, the conveyor belt, gears, cookie coins and the app icon.

## Design
A gingerbread "night" theme: a dark chocolate background with falling snow, dough-textured cards with a dashed icing outline, striped candy-cane buttons and progress bars, serif headings and a custom floating tab bar.

## How to run
1. Open `Gingertown.xcodeproj` in Xcode 14.3 or newer.
2. Target **Gingertown**, then **Signing & Capabilities**: choose your Team and change the Bundle ID (`com.yourcompany.gingertown`).
3. Choose an iPhone simulator running iOS 16 or later and press Run.

To rename the app, change `AppInfo.name` in `Core/Theme.swift` and the Display Name in Build Settings.

## Three districts, one economy (currency: Crumbs)
**Focus Factory**
- Batches of 15, 25, 45 or 60 minutes, with an animated conveyor belt and cookies.
- Strict mode: leaving the app for more than 10 seconds burns the batch.
- A task list for the work you are focusing on.
- 6 machines that unlock as your total focus time grows.
- Session history and a notification when a batch is done.

**Lollipop Words**
- 90 built-in English words in 6 themed jars, with original definitions and examples, plus a jar for your own words.
- Leitner-style spaced repetition (5 boxes). Words that are due "melt".
- Flashcards with Forgot / Hard / Got it grading.
- A daily limit on new words.
- The Lolly Match quiz with a timer.

**Gingerbread Bank**
- Expense and income tracking by category.
- A monthly budget with a "spending pace" indicator and a category chart.
- Savings jars (goals).
- 10 Town Hall lessons on financial literacy, each with a quiz question.

**Town**
- 6 houses and 6 decorations to build with crumbs. Some require progress, such as "Master 20 words".
- Town levels, a 7-day report with charts, 12 achievements and settings.

Progress is saved to `Documents/gingertown-save.json` on the device.
