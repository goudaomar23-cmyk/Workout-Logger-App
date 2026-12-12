# HEAVIER (`workout_logger_app`)

**HEAVIER** is an offline-first mobile fitness application built with **Flutter** and **Dart** that helps lifters organize workout splits, log working sets (weight and repetitions), and track strength progression using a local **SQLite** database.

---

## Key Features
- **Custom Workout Splits:** Create, edit, and delete training days (e.g., *Push*, *Pull*, *Legs*) with dedicated icons and notes.
- **Exercise Catalog & Filtering:** Manage exercises per workout day with optional target weights, real-time search, and split filter chips.
- **Set Logging (Full CRUD):** Log sets with weight (`kg`) and reps, and edit or delete historical entries.
- **Automated Progress Analytics:** Tracks active workout days, total sets logged, all-time Best PR, and a custom 2D **Weekly Volume Trend** chart (`weight × reps`).
- **Full Offline Persistence:** Backed by SQLite (`heavier_workout.db`) with foreign-key constraints (`ON DELETE CASCADE`) and indexed queries.

---

## Tech Stack & Architecture
- **Framework:** Flutter (Material 3 Dark UI)
- **State Management:** `flutter_bloc` (`WorkoutCubit`, `SetLogCubit`)
- **Local Storage:** `sqflite` & `path`
- **Custom Visualization:** Native `CustomPainter` line & gradient trend chart

```text
lib/
├── cubit/       # BLoC/Cubit state management (WorkoutCubit, SetLogCubit)
├── data/        # SQLite database helper & repositories
├── models/      # Immutable domain models (WorkoutDay, Exercise, SetLog)
├── ui/
│   ├── screens/ # Home, Workouts, Exercises, Exercise Detail, Progress
│   ├── theme/   # App color palette & Material theme
│   └── widgets/ # Reusable cards, headers, and action buttons
└── main.dart
```

---

## Database Schema (`heavier_workout.db`)
- **`workout_days`**: `id`, `name`, `icon_name`, `note`, `created_at`
- **`exercises`**: `id`, `workout_day_id` *(FK)*, `name`, `target_weight`, `note`, `created_at`
- **`set_logs`**: `id`, `exercise_id` *(FK)*, `weight`, `reps`, `created_at`



