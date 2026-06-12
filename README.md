# Smart Expense Tracker & Personal Finance Manager

A secure, offline-first mobile personal finance and expense tracking application built using Flutter. This app features Clean Architecture design patterns, predictable state management using Riverpod, and a premium Material 3 design system.

---

## 🛠️ Tech Stack & Architecture

- **Core**: Flutter & Dart
- **State Management**: [Riverpod](https://pub.dev/packages/flutter_riverpod)
- **Local Storage (Offline-First)**: [Hive](https://pub.dev/packages/hive) & [Shared Preferences](https://pub.dev/packages/shared_preferences)
- **Charts & Visualization**: [fl_chart](https://pub.dev/packages/fl_chart)
- **Local Push Notifications**: [flutter_local_notifications](https://pub.dev/packages/flutter_local_notifications)
- **PDF Ledger Exports**: [pdf](https://pub.dev/packages/pdf) & [printing](https://pub.dev/packages/printing)
- **Biometric Security**: [local_auth](https://pub.dev/packages/local_auth)
- **Architecture**: **Clean Architecture** (Separated into Data, Domain, and Presentation layers)

```text
lib/
├── core/                  # Core modules & services
│   ├── providers/         # Global app state (Theme, Currency)
│   ├── services/          # Support helpers (Notifications, Biometrics, PDF, Currency)
│   └── theme/             # Material 3 premium UI Theme
│
└── features/              # Feature modules (Modularized)
    ├── auth/              # User Onboarding & Persistent Local/Biometric Session
    ├── budgets/           # Monthly Global/Category budget allocations & consumption tracking
    ├── transactions/      # CRUD transaction ledger, Search & Filters
    └── analytics/         # Data Visualizations (Pie & Trend charts)
```

---

## ✨ Key Features

1. **Authentication System**:
   - Secure locally hashed (SHA-256) email/password accounts.
   - Persistent logins: bypassed onboarding screen on app restart.
   - Fallback **Biometric Authenticator** (Fingerprint / Face ID support).
2. **Transaction Management**:
   - Full CRUD operations to log daily transactions.
   - Rich fields: Decimal Amount, Category type, Date picker, Payment Method, and Description.
   - Dynamic search query by description, category tags, or payment type.
   - Advanced filters sheet allowing category selection, transaction type separation, or custom date ranges.
3. **Budget Planning**:
   - Set Global Monthly budget limit.
   - Category-specific budgets (Food, Rent, Shopping, Utilities, etc.) to control overspending.
   - Real-time progress trackers. Bar changes color: Green (safe), Amber (80%+ consumed), Red (100%+ limit exceeded).
   - Instant budget limit push notifications.
   - Scheduled daily reminder alerts at 8:00 PM.
4. **Analytics & Charts**:
   - Monthly Income, Expense, and Savings cards.
   - Spendings proportional Pie Chart with legend breakdown.
   - Income vs Expense Daily Trend Line Chart.
5. **Additional Utilities**:
   - **Dark Mode toggling** (Light / Dark theme support).
   - **Multi-Currency dynamic support**: Switch currency symbols (USD $, EUR €, GBP £, EGP E£, SAR SR) and convert amounts dynamically in real-time.
   - **Export PDF Reports**: Download/print a monthly transaction ledger sheet.

---

## 🚀 Getting Started

Follow these steps to launch or compile the application:

### Prerequisites

Ensure you have the Flutter SDK installed on your machine (`sdk: ^3.10.4` or newer). Check your installation:
```bash
flutter --version
```

### Installation

1. Fetch and install dependencies:
   ```bash
   flutter pub get
   ```

2. Format code files:
   ```bash
   flutter format .
   ```

3. Run verification tests:
   ```bash
   flutter test
   ```

### Launching the Application

- Run on your active desktop environment (Linux, Windows, macOS, or Chrome):
  ```bash
  flutter run
  ```

- To run on a specific device/platform (e.g. Chrome Web Browser):
  ```bash
  flutter run -d chrome
  ```

### Compiling to APK (Android)

Build a release compiled binary package for Android:
```bash
flutter build apk --release
```
The compiled APK will be located under `build/app/outputs/flutter-apk/app-release.apk`.
