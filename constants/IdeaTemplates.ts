export type AppTemplate = {
  title: string;
  emoji: string;
  description: string;
  prompt: string;
};

export const IdeaTemplates: Record<string, AppTemplate[]> = {
  Productivity: [
    {
      title: 'Daily Habit Tracker',
      emoji: '✅',
      description: 'Track your daily habits with streaks and progress rings.',
      prompt:
        'Build a daily habit tracker app. Users can add habits, mark them done each day, see streak counts, and view a weekly progress chart. Use a clean dark theme with purple accents.',
    },
    {
      title: 'Note-Taking App',
      emoji: '📝',
      description: 'Minimalist notes with folders and markdown support.',
      prompt:
        'Build a minimalist note-taking app with the ability to create, edit, and delete notes. Support basic markdown rendering. Notes should be organized in folders. Use a clean dark UI.',
    },
    {
      title: 'Pomodoro Timer',
      emoji: '🍅',
      description: 'Focus timer with work/break intervals and session history.',
      prompt:
        'Build a Pomodoro focus timer app with 25-minute work sessions and 5-minute breaks. Show a circular countdown timer, play a sound on completion, and keep a history of completed sessions.',
    },
  ],

  Social: [
    {
      title: 'Mood Journal',
      emoji: '😊',
      description: 'Log your mood daily and see trends over time.',
      prompt:
        'Build a mood journaling app. Users pick a mood (1–5 scale with emojis), write a short note, and can view a calendar heatmap of their mood history. Use calming pastel colors on a dark background.',
    },
    {
      title: 'Friend Gift Tracker',
      emoji: '🎁',
      description: 'Track gift ideas for friends and family.',
      prompt:
        'Build a gift idea tracker app. Users can add friends/family, add gift ideas for each person with a budget and priority level, and mark gifts as purchased. Use a festive but clean UI.',
    },
  ],

  Finance: [
    {
      title: 'Expense Tracker',
      emoji: '💸',
      description: 'Log daily expenses by category with a monthly budget.',
      prompt:
        'Build a personal expense tracker app. Users can log expenses with amount, category (food, transport, entertainment, etc.), and date. Show a monthly budget summary with a progress bar per category. Use a dark fintech-style UI.',
    },
    {
      title: 'Bill Splitter',
      emoji: '🧾',
      description: 'Split bills with friends and track who owes what.',
      prompt:
        'Build a bill splitting app. Users enter a total amount, add friends, and the app calculates each person\'s share. Support unequal splits. Show a summary of who owes whom.',
    },
  ],

  Health: [
    {
      title: 'Water Intake Tracker',
      emoji: '💧',
      description: 'Track daily water intake with a visual goal gauge.',
      prompt:
        'Build a water intake tracker app. Users set a daily goal (e.g. 8 glasses), tap to add glasses, and see a beautiful animated fill gauge showing progress. Send a reminder nudge at midday if goal is not met.',
    },
    {
      title: 'Workout Logger',
      emoji: '🏋️',
      description: 'Log exercises, sets, and reps with a history view.',
      prompt:
        'Build a workout logging app. Users can start a workout session, add exercises with sets and reps, and save the session. Show a history of past workouts with duration and exercises. Use a dark sporty theme.',
    },
  ],

  Games: [
    {
      title: 'Trivia Quiz',
      emoji: '🧠',
      description: 'Multi-category quiz with score tracking.',
      prompt:
        'Build a trivia quiz app with 10 questions per round across categories like science, history, sports, and pop culture. Show the score at the end and let the user retry or pick a new category. Use a vibrant dark theme.',
    },
    {
      title: 'Word Guess Game',
      emoji: '🔤',
      description: 'Guess the hidden word letter by letter.',
      prompt:
        'Build a word guessing game (like Wordle). The app picks a random 5-letter word, the user has 6 attempts, and each guess shows colored tiles: green for correct position, yellow for wrong position, gray for not in word.',
    },
  ],
};
