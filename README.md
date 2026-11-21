# Dog Healthy Habit Tracker 🐾

A modern, intuitive iOS application built with SwiftUI to help pet owners track and maintain daily healthy routines, medications, vet visits, and weight history for their dogs.

---

## ✨ Features

### 🐶 Multi-Dog Management & Profiles
- **Dog Profiles**: Add and manage multiple dogs with customizable profile photos (camera/photo library upload) or colorful avatar icons.
- **Custom Details**: Track breed, birth date / age calculation, gender styling (with distinct male and female indicators), microchip number, and known allergies.
- **Subtle, Calming UI**: Clean light-blue background theme with vibrant yet balanced accents (greens, blues, teals, purples, and soft coral).

### 📋 Today's Healthy Routine
- **Daily Habits Tracking**: Log habits like morning/evening walks, fresh meals, hydration, teeth brushing, dental chews, and more.
- **Custom Frequencies**: Supports once daily, 2x daily, 3x daily, or custom frequencies per habit.
- **Notes & Comments**: Add time-stamped comments and notes to individual habits throughout the day.
- **Interactive Header Summary Popup**: Tap the top **"Today's Healthy Routine"** card to open an instant breakdown popup showing items **"Still To Do"** and items **"Completed"**, where you can check off habits and medications directly.
- **Quick Home Screen Checklist**: Check off habits and daily medications directly from the main dog card on the home screen.

### 💊 Medical & Medication Management
- **Dedicated Medical Tab**: Keep prescription medications, supplements, and preventative treatments organized.
- **Daily Dosing & Check-off**: Track whether medications have been administered today, with support for multi-dose schedules.
- **Active / Completed Tracking**: Toggle medications between active prescriptions and past history.

### ⚖️ Weight Tracking & History Graph
- **Dual Unit Support (kg / lbs)**: Seamlessly toggle between kilograms and pounds with automatic unit conversion.
- **Weight History Log**: Record weight measurements with timestamps.
- **Interactive Weight Chart**: Visual SwiftUI graph showing weight trends over time with target weight references.

### 🩺 Vet Visit Log
- **Appointment History**: Record vet appointments, checkups, vaccines, procedures, and clinician notes.
- **Future Visits**: Keep track of upcoming appointments and important reminders.

---

## 🛠 Tech Stack & Architecture

- **Language**: Swift 5.9+ / Swift 6
- **UI Framework**: SwiftUI (iOS 17+)
- **Charts**: Swift Charts (`Charts` framework)
- **Photos**: `PhotosUI` (`PhotosPicker`)
- **Persistence**: `UserDefaults` with `Codable` models (in `DogStore`)
- **Architecture**: MVVM / Observable State (`DogStore`)

---

## 📁 Project Structure

```
DogHealthyHabitTracker/
├── DogHealthyHabitTracker/
│   ├── MyApp.swift              # App entry point
│   ├── ContentView.swift        # Main container view
│   ├── DogListView.swift        # Home screen list & summary dashboard
│   ├── DogDetailView.swift      # Dog profile, tabs (Habits, Medical, Weight, Vet)
│   ├── AddDogView.swift         # Modal for adding / editing dog profiles & photos
│   ├── DogAvatarView.swift      # Avatar component (photo or icon fallback)
│   ├── AddHabitSheet.swift      # Sheet to configure new custom habits
│   ├── HabitDetailSheet.swift   # Habit details, logging, and timestamped comments
│   ├── LogWeightSheet.swift     # Weight entry modal
│   ├── LogVetVisitSheet.swift   # Vet appointment logging modal
│   ├── Models.swift             # Data models (Dog, Habit, Medication, VetVisit, WeightEntry)
│   ├── DogStore.swift           # Central state manager and data persistence
│   ├── Theme.swift              # App colors, gradients, and styling tokens
│   └── Assets.xcassets          # App icons and asset catalog
├── DogHealthyHabitTracker.xcodeproj
├── .gitignore
└── README.md
```

---

## 🚀 Getting Started

1. **Clone the Repository**:
   ```bash
   git clone <repository-url>
   cd DogHealthyHabitTracker
   ```

2. **Open in Xcode**:
   Double-click `DogHealthyHabitTracker.xcodeproj` or run:
   ```bash
   xed .
   ```

3. **Select Destination**:
   Choose an iOS Simulator (e.g., iPhone 15 / iPhone 16 / iPhone 18 Pro running iOS 17 or later) or a connected physical iOS device.

4. **Build & Run**:
   Press `Cmd + R` in Xcode.

---

## 📄 License

This project is licensed under the MIT License.
