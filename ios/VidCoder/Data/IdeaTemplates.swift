import Foundation

enum IdeaTemplates {
    static let all: [AppTemplate] = productivity + social + finance + health + games

    static let productivity: [AppTemplate] = [
        AppTemplate(
            title: "Daily Habit Tracker",
            emoji: "✅",
            description: "Track habits with streaks and progress rings.",
            prompt: "Build a daily habit tracker iOS app in Swift/SwiftUI. Users can add habits, mark them done each day, see streak counts, and view a weekly progress chart. Use a clean dark theme with purple accents.",
            category: "Productivity"
        ),
        AppTemplate(
            title: "Pomodoro Timer",
            emoji: "🍅",
            description: "Focus timer with work/break intervals.",
            prompt: "Build a Pomodoro focus timer iOS app in Swift/SwiftUI with 25-minute work sessions and 5-minute breaks. Show a circular countdown, play a sound on completion, keep a history of completed sessions.",
            category: "Productivity"
        ),
        AppTemplate(
            title: "Note-Taking App",
            emoji: "📝",
            description: "Minimalist notes with folders.",
            prompt: "Build a minimalist note-taking iOS app in Swift/SwiftUI. Create, edit, and delete notes organized in folders. Support basic markdown rendering. Use a clean dark UI.",
            category: "Productivity"
        ),
    ]

    static let social: [AppTemplate] = [
        AppTemplate(
            title: "Mood Journal",
            emoji: "😊",
            description: "Log daily mood and see trends over time.",
            prompt: "Build a mood journaling iOS app in Swift/SwiftUI. Users pick a mood (1–5 scale with emojis), write a short note, and view a calendar heatmap of their mood history.",
            category: "Social"
        ),
        AppTemplate(
            title: "Gift Tracker",
            emoji: "🎁",
            description: "Track gift ideas for friends and family.",
            prompt: "Build a gift idea tracker iOS app in Swift/SwiftUI. Users add people, add gift ideas per person with budget and priority, and mark gifts as purchased.",
            category: "Social"
        ),
    ]

    static let finance: [AppTemplate] = [
        AppTemplate(
            title: "Expense Tracker",
            emoji: "💸",
            description: "Log expenses by category with monthly budget.",
            prompt: "Build a personal expense tracker iOS app in Swift/SwiftUI. Log expenses with amount, category, and date. Show a monthly budget summary with a progress bar per category. Dark fintech-style UI.",
            category: "Finance"
        ),
        AppTemplate(
            title: "Bill Splitter",
            emoji: "🧾",
            description: "Split bills among friends and track balances.",
            prompt: "Build a bill splitting iOS app in Swift/SwiftUI. Enter a total, add friends, calculate each person's share with support for unequal splits. Show a summary of who owes whom.",
            category: "Finance"
        ),
    ]

    static let health: [AppTemplate] = [
        AppTemplate(
            title: "Water Tracker",
            emoji: "💧",
            description: "Track daily water intake with a visual gauge.",
            prompt: "Build a water intake tracker iOS app in Swift/SwiftUI. Users set a daily goal, tap to add glasses, and see an animated fill gauge showing progress.",
            category: "Health"
        ),
        AppTemplate(
            title: "Workout Logger",
            emoji: "🏋️",
            description: "Log exercises, sets, and reps.",
            prompt: "Build a workout logging iOS app in Swift/SwiftUI. Start a session, add exercises with sets and reps, save sessions, and view workout history. Dark sporty theme.",
            category: "Health"
        ),
    ]

    static let games: [AppTemplate] = [
        AppTemplate(
            title: "Trivia Quiz",
            emoji: "🧠",
            description: "Multi-category quiz with score tracking.",
            prompt: "Build a trivia quiz iOS app in Swift/SwiftUI with 10 questions per round across categories. Show score at end, let user retry or pick a new category. Vibrant dark theme.",
            category: "Games"
        ),
        AppTemplate(
            title: "Word Guess",
            emoji: "🔤",
            description: "Guess the hidden word — Wordle-style.",
            prompt: "Build a Wordle-style word guessing iOS app in Swift/SwiftUI. Pick a random 5-letter word, give 6 attempts, show colored tiles: green=correct position, yellow=wrong position, gray=not in word.",
            category: "Games"
        ),
    ]

    static let categories: [String] {
        Array(Set(all.map(\.category))).sorted()
    }
}
