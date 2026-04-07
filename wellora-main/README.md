# 🌿 Wellora — Complete Flutter App

Health & Wellness Tracker — built from Figma design with Firebase backend.

---

## 🚀 Quick Start (Android Studio)

### Step 1 — Firebase Setup (5 minutes)

1. Go to **[console.firebase.google.com](https://console.firebase.google.com)**
2. Click **"Add project"** → name it `Wellora` → Create
3. In left sidebar → **Authentication** → Get started → Email/Password → Enable → Save
4. In left sidebar → **Firestore Database** → Create database → Start in **test mode** → Next → Enable
5. Click the **Android icon** to add an Android app:
   - Package name: `com.wellora.app`
   - App nickname: `Wellora Android`
   - Click **Register app**
6. **Download `google-services.json`**
7. **Replace** `android/app/google-services.json` with your downloaded file

### Step 2 — Open in Android Studio

1. Open Android Studio
2. **File → Open** → select the `wellora_complete` folder
3. Wait for Gradle sync to complete
4. In the terminal at bottom: `flutter pub get`

### Step 3 — Run

1. Start your emulator (AVD Manager → Play button)
2. Click the green **Run** button, or in terminal: `flutter run`

---

## 📱 Screen Flow

```
Splash
  ├── Not logged in → Login
  │     ├── Register → Profile Setup → Goal Setup → Diet Setup → Main App
  │     └── Forgot Password → Email Sent
  └── Logged in
        ├── Profile incomplete → Profile Setup
        ├── Goal not set → Goal Setup
        └── Fully set up → Main App (Dashboard)
```
   
---

## 🗂️ Project Structure

```
lib/
├── main.dart                          # Entry point + all routes
├── utils/
│   └── theme.dart                     # WColors, WText, AppTheme
├── models/
│   └── models.dart                    # UserModel, WorkoutDay, MealEntry, AppNotification
├── services/
│   ├── auth_service.dart              # Firebase Auth + Firestore wrapper
│   └── app_state.dart                 # ChangeNotifier: single source of truth
├── widgets/
│   └── widgets.dart                   # WInput, WButton, WNavBar, WBackButton, etc.
└── screens/
    ├── onboarding/
    │   ├── splash_screen.dart
    │   ├── profile_setup_screen.dart
    │   └── goal_setup_screen.dart     # + DietSetupScreen
    ├── auth/
    │   ├── login_screen.dart
    │   ├── register_screen.dart
    │   └── forgot_password_screen.dart # + PasswordSentScreen
    ├── dashboard/
    │   ├── main_shell.dart            # IndexedStack shell with bottom nav
    │   ├── dashboard_tab.dart         # My Plan tab
    │   └── diet_tab.dart              # Diet Goals tab
    ├── notifications/
    │   └── notifications_screen.dart
    ├── profile/
    │   ├── profile_tab.dart
    │   └── edit_profile_screen.dart
    └── settings/
        └── settings_screen.dart
```

---

## 🔥 Firebase Collections

```
users/{uid}
  ├── name, email, phone, gender, dateOfBirth
  ├── height, weight, fitnessGoal, activityLevel
  ├── dietPreference, intensity, targetCalories
  ├── profileComplete, goalSetup
  ├── workouts/{day_1..day_7}
  │     └── title, workoutType, completed, durationMin
  ├── nutrition/{YYYY-MM-DD}
  │     └── caloriesTarget, meals[]
  └── notifications/{id}
        └── title, body, read, createdAt
```

---

## 🔒 Firestore Security Rules

Paste into Firebase Console → Firestore → Rules:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;

      match /workouts/{docId} {
        allow read, write: if request.auth != null && request.auth.uid == userId;
      }
      match /nutrition/{docId} {
        allow read, write: if request.auth != null && request.auth.uid == userId;
      }
      match /notifications/{docId} {
        allow read, write: if request.auth != null && request.auth.uid == userId;
      }
    }
  }
}
```

---

## ✅ What Every Button Does

| Screen | Action | Result |
|--------|--------|--------|
| Login | "Login" button | Authenticates → routes based on profile state |
| Login | "Forgot password?" | Goes to Forgot Password screen |
| Login | "Sign up" | Goes to Register |
| Register | "Create Account" | Creates Firebase user + Firestore doc → Profile Setup |
| Forgot Password | "Send Reset Link" | Sends Firebase email → Email Sent confirmation |
| Profile Setup | "Continue" | Saves to Firestore → Goal Setup |
| Goal Setup | "Continue" | Saves goals → Diet Setup |
| Diet Setup | "Let's start!" | Saves calorie target + seeds 7-day workout plan → Dashboard |
| Dashboard | "Mark Done" | Marks workout complete in Firestore |
| Dashboard | Calorie card | Switches to Diet tab |
| Dashboard | Settings icon | Goes to Settings |
| Diet Goals | "+ Add" | Opens meal logging bottom sheet |
| Diet Goals | Swipe meal left | Delete meal with confirmation |
| Notifications | Tap item | Marks as read + shows detail sheet |
| Notifications | "Mark all read" | Marks all unread as read |
| Profile | Edit avatar | Goes to Edit Profile |
| Profile | "Edit Profile" | Goes to Edit Profile |
| Profile | Settings icon | Goes to Settings |
| Edit Profile | "Save Changes" | Updates Firestore + goes back |
| Settings | "Edit Profile" | Goes to Edit Profile |
| Settings | "Exercise Packs" | Shows exercise pack selection sheet |
| Settings | "Reminders" | Shows notification toggles sheet |
| Settings | "About the App" | Shows app info sheet |
| Settings | "Log out" | Confirm dialog → signs out → Login |

---

## 🎨 Design System

| Token | Value |
|-------|-------|
| Primary | `#217F1D` (green) |
| Primary Light | `#F1FFF1` |
| Heading | `#000000` |
| Paragraph | `#5D5D5D` |
| Neutral 300 | `#EBEFF6` |
| Neutral 500 | `#868DA6` |
| Font | Inter (Google Fonts) |
| Border radius - inputs | 80px (pill) |
| Border radius - cards | 12–16px |

---

## ⚠️ Known Requirements

- Flutter 3.16+ required
- Min Android SDK: 21 (Android 5.0)
- `google-services.json` must be replaced before running
- Internet connection required for Firebase features
