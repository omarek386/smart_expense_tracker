<div align="center">

<img src="https://capsule-render.vercel.app/api?type=waving&color=0:21384A,55:396685,100:79ADAD&height=220&section=header&text=Smart%20Expense%20Tracker&fontSize=42&fontColor=F0F6FC&fontAlignY=38&desc=Offline-First%20Personal%20Finance%20%26%20Budget%20Manager&descSize=16&descAlignY=58&animation=fadeIn" alt="Smart Expense Tracker Banner" width="100%" />

<p>
  <img src="https://img.shields.io/badge/Flutter-Material%203-396685?style=for-the-badge&logo=flutter&logoColor=79ADAD&labelColor=21384A" alt="Flutter Material 3" />
  <img src="https://img.shields.io/badge/Dart-%5E3.10.4-396685?style=for-the-badge&logo=dart&logoColor=79ADAD&labelColor=21384A" alt="Dart SDK ^3.10.4" />
  <img src="https://img.shields.io/badge/Firebase-Auth%20%26%20Firestore-396685?style=for-the-badge&logo=firebase&logoColor=79ADAD&labelColor=21384A" alt="Firebase Auth and Cloud Firestore" />
  <img src="https://img.shields.io/badge/State-Riverpod-396685?style=for-the-badge&labelColor=21384A" alt="State Management: Riverpod" />
  <img src="https://img.shields.io/badge/Firebase%20Targets-Android%20%7C%20iOS-396685?style=for-the-badge&logo=android&logoColor=79ADAD&labelColor=21384A" alt="Firebase Targets: Android and iOS" />
  <img src="https://img.shields.io/badge/Version-1.0.0%2B1-396685?style=for-the-badge&labelColor=21384A" alt="Version 1.0.0+1" />
</p>

<p>
  <a href="#overview">Overview</a> •
  <a href="#features">Features</a> •
  <a href="#tech-stack">Tech Stack</a> •
  <a href="#architecture">Architecture</a> •
  <a href="#getting-started">Getting Started</a> •
  <a href="#project-structure">Project Structure</a>
</p>

</div>

---

## Overview

**Smart Expense Tracker** (`smart_expense_tracker`, v`1.0.0+1`) is an offline-first personal finance and expense tracking application built with **Flutter**, **Riverpod**, **Firebase Authentication**, and **Cloud Firestore**.

Structured around **Clean Architecture** feature modules (`auth`, `transactions`, `budgets`, and `analytics`) and a 4-tab navigation shell (**Ledger**, **Budgets**, **Analytics**, and **Profile**), the application enables users to record income and expenses, track global and category monthly budgets with local threshold alerts, visualize monthly cash flow with `fl_chart`, switch across five currencies with real-time display conversion, and export monthly A4 PDF transaction ledgers.

| Area | Implementation in This Repository |
| :--- | :--- |
| **Architecture** | Feature-first Clean Architecture (`domain`, `data`, `presentation`) + shared `core` services and providers |
| **Data & Offline Sync** | Cloud Firestore with local persistence enabled (`persistenceEnabled: true`, `Settings.CACHE_SIZE_UNLIMITED`) + `SharedPreferences` for settings and `Hive` initialized at startup |
| **State Management** | `flutter_riverpod` (`StateNotifierProvider` and `Provider`) with reactive Firestore streams |
| **UI & Theming** | Material 3 (`AppTheme.lightTheme` & `AppTheme.darkTheme`) with persistent Light/Dark mode toggle |

---

## Features

All capabilities below reflect the current implementation under `lib/`.

### Authentication & Biometric Security
- **Firebase Email & Password Auth**: Account registration (`RegisterScreen`), sign-in (`LoginScreen`), and sign-out backed by `FirebaseAuth`, storing user profile metadata (`email`, `name`, `createdAt`) in Cloud Firestore under `/users/{uid}`.
- **Persistent Session Restoration**: `AuthNotifier` checks `getCurrentUser()` on launch while displaying a branded splash screen, falling back to Firebase Auth's display name or email prefix if Firestore profile lookup fails offline.
- **Client-Side Form Validation**: Email format regex validation, 6-character minimum password check, confirm-password matching on registration, and password visibility toggles.
- **Optional Biometric Authentication**: `BiometricService` (`local_auth`) checks device hardware support and lets users enable biometric sign-in during registration or in Profile settings (persisted in `SharedPreferences`). When enabled, `LoginScreen` prompts biometric verification on launch with device PIN/passcode fallback (`biometricOnly: false`).

### Transaction Ledger, Search & Filtering
- **Real-Time CRUD Ledger**: Subscribes to `/users/{uid}/transactions` via Firestore `snapshots()`, sorted newest-first, supporting adding, editing (`AddEditTransactionScreen`), and deleting records with a confirmation dialog.
- **Rich Transaction Fields**:
  - **Type**: `expense` or `income`
  - **Amount**: Decimal input stored internally in USD and converted dynamically to/from the active display currency
  - **Categories**: `Food`, `Transport`, `Rent`, `Salary`, `Entertainment`, `Shopping`, `Utilities`, `Other`
  - **Payment Methods**: `Cash`, `Card`, `Bank Transfer`
  - **Date & Notes**: Date picker (from `2020` up to the current date) and optional multi-line description
- **Live Balance Summary**: Total Balance card computes Net Balance, Income, and Expenses dynamically from the currently filtered transaction list.
- **Instant Search & Modal Filters**: Real-time search across `description`, `category`, and `paymentMethod`, paired with `FilterSheet` for transaction type (`All`, `Income`, `Expense`), multi-select category `FilterChip`s, custom `DateTimeRange` filtering, and one-tap **Reset All**.

### Budget Planning & Notifications
- **Monthly & Category Budgets**: Configure a global monthly budget (`total_monthly`) and individual monthly limits for `Food`, `Transport`, `Rent`, `Entertainment`, `Shopping`, `Utilities`, and `Other`, synced via `/users/{uid}/budgets/config`.
- **Visual Progress Indicators**: Real-time current-month spending progress bars showing spent, remaining/overspent amounts, and percentage consumed—shifting to amber at **80%+** and red at **100%+**.
- **Automated Threshold Alerts**: Saving an expense evaluates current-month category and global totals via `NotificationService.checkAndNotifyBudget`, triggering local notifications at **80%** (`Budget Warning`) and **100%** (`Budget Exceeded`), deduplicated per category/threshold per day/session.
- **Daily 8:00 PM Reminder**: Automatically schedules a recurring daily local notification at **8:00 PM** (`zonedSchedule` with `timezone`) reminding users to log transactions (Android & iOS; web logs a debug mock).

### Financial Analytics
- **Monthly KPI Summary**: Horizontal summary cards displaying current-month **Total Income**, **Total Expenses**, and **Net Savings**.
- **Category Shares (Pie Chart)**: Donut/pie chart built with `fl_chart` visualizing current-month expense proportions by category alongside a color-coded amount breakdown legend.
- **Monthly Trends (Line Chart)**: Dual curved area line chart comparing daily **Income** vs. daily **Expenses** across every day of the current month.

### Multi-Currency, Theming & PDF Ledger Export
- **Multi-Currency Conversion**: Switch display currency in **Profile -> Account & Settings** across five built-in currencies using static USD exchange factors persisted in `SharedPreferences`:

| Currency | Symbol | Rate (`1 USD =`) |
| :--- | :---: | :---: |
| **USD** | `$` | `1.00` |
| **EUR** | `€` | `0.92` |
| **GBP** | `£` | `0.79` |
| **EGP** | `E£` | `47.50` |
| **SAR** | `SR` | `3.75` |

- **Light & Dark Mode**: Toggle between `ThemeMode.light` and `ThemeMode.dark` (defaults to `ThemeMode.system` until changed), persisted locally via `SharedPreferences`.
- **Monthly PDF Ledger Export**: `PdfService` builds a multi-page A4 PDF (`Monthly_Financial_Ledger_<Month_Year>.pdf`) containing the report header, generation date, summary boxes (**Total Income**, **Total Expenses**, **Net Savings**), and a tabular transaction log, opened through the OS print/save/share sheet via `printing`.

---

## Tech Stack

| Category | Package / Technology | Version Constraint | Role in Repository |
| :--- | :--- | :--- | :--- |
| **Framework & SDK** | [Flutter](https://flutter.dev) / [Dart](https://dart.dev) | Dart `^3.10.4` | Cross-platform Material 3 UI framework |
| **State Management** | [`flutter_riverpod`](https://pub.dev/packages/flutter_riverpod) | `^2.4.9` | `StateNotifierProvider` & `Provider` state and repository DI |
| **Backend & Auth** | [`firebase_core`](https://pub.dev/packages/firebase_core), [`firebase_auth`](https://pub.dev/packages/firebase_auth) | `^4.10.0` / `any` | Firebase initialization & email/password authentication |
| **Cloud Database** | [`cloud_firestore`](https://pub.dev/packages/cloud_firestore) | `any` | Real-time streams & offline-cached user, transaction, and budget storage |
| **Local Storage** | [`shared_preferences`](https://pub.dev/packages/shared_preferences), [`hive`](https://pub.dev/packages/hive), [`hive_flutter`](https://pub.dev/packages/hive_flutter), [`path_provider`](https://pub.dev/packages/path_provider) | `^2.2.2`, `^2.2.3`, `^1.1.0`, `^2.1.1` | Local preference persistence (theme, currency, biometric toggle) & Hive initialization |
| **Data Visualization** | [`fl_chart`](https://pub.dev/packages/fl_chart) | `^0.65.0` | Category donut/pie chart & daily income/expense trend line chart |
| **Notifications** | [`flutter_local_notifications`](https://pub.dev/packages/flutter_local_notifications), [`timezone`](https://pub.dev/packages/timezone) | `^17.2.0`, `^0.9.2` | Budget threshold alerts (80% / 100%) & scheduled 8:00 PM daily reminders |
| **Security & Biometrics** | [`local_auth`](https://pub.dev/packages/local_auth), [`crypto`](https://pub.dev/packages/crypto) | `^2.1.8`, `^3.0.3` | Device biometric authentication (fingerprint / Face ID / PIN fallback) |
| **PDF & Formatting** | [`pdf`](https://pub.dev/packages/pdf), [`printing`](https://pub.dev/packages/printing), [`intl`](https://pub.dev/packages/intl) | `^3.10.7`, `^5.11.1`, `^0.18.1` | A4 monthly PDF ledger generation, OS print/share dialog, and date formatting |
| **UI & Tooling** | [`cupertino_icons`](https://pub.dev/packages/cupertino_icons), [`flutter_lints`](https://pub.dev/packages/flutter_lints) | `^1.0.8`, `^6.0.0` | iOS-style icons and recommended Flutter static lint rules |

---

## Architecture

The codebase follows a **feature-first Clean Architecture** pattern with Riverpod managing dependency injection and reactive state across three layers plus shared `core` services.

```mermaid
flowchart TB
    subgraph Presentation["Presentation Layer (UI & Riverpod State)"]
        direction LR
        Screens["Screens & Widgets<br/>Login · Register · Dashboard<br/>Add/Edit · FilterSheet · Budgets · Analytics"]
        Providers["Riverpod Providers<br/>authProvider · transactionProvider<br/>budgetProvider · analyticsProvider"]
        Screens --> Providers
    end

    subgraph Domain["Domain Layer (Entities & Contracts)"]
        direction LR
        Repos["Repository Interfaces<br/>AuthRepository<br/>TransactionRepository<br/>BudgetRepository"]
        Entities["Domain Entities<br/>UserEntity<br/>TransactionEntity"]
        Repos --> Entities
    end

    subgraph Data["Data Layer (Implementations & Persistence)"]
        direction LR
        RepoImpls["Repository Implementations<br/>AuthRepositoryImpl<br/>TransactionRepositoryImpl<br/>BudgetRepositoryImpl"]
        Firebase["Firebase Services<br/>FirebaseAuth<br/>Cloud Firestore (Offline Cache)"]
        RepoImpls --> Firebase
    end

    subgraph Core["Core Layer (Cross-Cutting Services & Settings)"]
        direction LR
        Settings["App Settings Providers<br/>themeProvider · currencyProvider<br/>(SharedPreferences)"]
        Services["Platform Services<br/>BiometricService · NotificationService<br/>PdfService · AppTheme"]
    end

    Providers --> Repos
    RepoImpls -. implements .-> Repos
    Screens --> Core
    Providers --> Core

    classDef navy fill:#21384A,stroke:#79ADAD,stroke-width:1.5px,color:#F0F6FC;
    classDef blue fill:#396685,stroke:#79ADAD,stroke-width:1.5px,color:#F0F6FC;
    classDef group fill:#162531,stroke:#396685,stroke-width:1.5px,color:#79ADAD;

    class Screens,Providers,Repos,Entities,RepoImpls,Settings,Services navy;
    class Firebase blue;
    class Presentation,Domain,Data,Core group;
```

### Layer Responsibilities
- **Presentation (`lib/features/*/presentation/`)**: Material 3 screens, modal sheets, and Riverpod `StateNotifier` / `Provider` classes (`AuthNotifier`, `TransactionNotifier`, `BudgetNotifier`, `analyticsProvider`). Auth state changes automatically re-initialize transaction and budget streams.
- **Domain (`lib/features/*/domain/`)**: Pure Dart entities (`UserEntity`, `TransactionEntity`) and abstract repository contracts (`AuthRepository`, `TransactionRepository`, `BudgetRepository`) decoupled from Firebase SDK types.
- **Data (`lib/features/*/data/`)**: Concrete Firestore and Firebase Auth implementations (`AuthRepositoryImpl`, `TransactionRepositoryImpl`, `BudgetRepositoryImpl`) resolving user UIDs, mapping Firestore documents/snapshots, and writing updates with `SetOptions(merge: true)`.
- **Core (`lib/core/`)**: Shared theme definitions (`AppTheme`), `SharedPreferences`-backed providers (`themeProvider`, `currencyProvider`), and singleton services (`BiometricService`, `NotificationService`, `PdfService`).

### Cloud Firestore Schema & Offline Persistence

Offline caching is configured at startup in `lib/main.dart`:

```dart
FirebaseFirestore.instance.settings = const Settings(
  persistenceEnabled: true,
  cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
);
```

<details>
<summary><strong>View Cloud Firestore Collection Hierarchy</strong></summary>

```text
/users/{uid}
├── email: String
├── name: String
├── createdAt: ServerTimestamp
│
├── /transactions/{transactionId}
│   ├── amount: double            # Stored in USD base currency
│   ├── category: String          # Food | Transport | Rent | Salary | Entertainment | Shopping | Utilities | Other
│   ├── date: Timestamp
│   ├── paymentMethod: String     # Cash | Card | Bank Transfer
│   ├── description: String
│   ├── type: String              # "income" | "expense"
│   └── updatedAt: ServerTimestamp
│
└── /budgets/config
    ├── total_monthly: double     # Global monthly budget limit (USD)
    └── <CategoryName>: double    # Per-category monthly budget limits (USD)
```

</details>

> [!NOTE]
> Additional technical notes are also available in [`app_documentation.md`](app_documentation.md) within this repository.

---

## Getting Started

### Prerequisites
- **Flutter SDK** bundling **Dart `^3.10.4`** (verify with `flutter --version`)
- **Android Toolchain**: Android SDK & **JDK 17** (`android/app/build.gradle.kts` targets Java 17 with core library desugaring via `desugar_jdk_libs:2.0.3`)
- **iOS Toolchain** *(for iOS builds)*: macOS with Xcode and CocoaPods
- **Firebase Project**: Enabled with **Firebase Authentication (Email/Password)** and **Cloud Firestore**

> [!IMPORTANT]
> `lib/firebase_options.dart` and `firebase.json` are currently configured via FlutterFire CLI for **Android** and **iOS** only. Running on **Web**, **macOS**, **Windows**, or **Linux** will throw an `UnsupportedError` in `DefaultFirebaseOptions.currentPlatform` until those platforms are added with `flutterfire configure`.

### Installation & Setup

1. **Clone the repository**
   ```bash
   git clone https://github.com/omarek386/smart_expense_tracker.git
   cd smart_expense_tracker
   ```

2. **Install Flutter packages**
   ```bash
   flutter pub get
   ```

3. **Configure Firebase *(optional — to connect your own Firebase project or enable Web/Desktop targets)***
   ```bash
   flutterfire configure
   ```

4. **Run the application on a connected Android or iOS device/emulator**
   ```bash
   flutter run
   ```

### Verification, Testing & Release Build

| Task | Command | Details |
| :--- | :--- | :--- |
| **Static Analysis** | `flutter analyze` | Runs Dart analyzer with `flutter_lints` (`analysis_options.yaml`) |
| **Format Code** | `dart format .` | Formats Dart source files |
| **Run Tests** | `flutter test` | Runs unit tests (`test/unit_test.dart`: currency & budget math, `TransactionEntity`) and widget test (`test/widget_test.dart`: initial splash screen with mocked Riverpod repositories) |
| **Build Android Release APK** | `flutter build apk --release` | Outputs release APK to `build/app/outputs/flutter-apk/app-release.apk` |

---

## Project Structure

```text
smart_expense_tracker/
├── lib/
│   ├── main.dart                                         # App entrypoint, Firebase/Firestore offline config, Hive & Notifications init
│   ├── firebase_options.dart                             # FlutterFire configuration (Android & iOS)
│   ├── core/
│   │   ├── providers/
│   │   │   └── app_settings_provider.dart                # ThemeNotifier & CurrencyNotifier (USD, EUR, GBP, EGP, SAR)
│   │   ├── services/
│   │   │   ├── biometric_service.dart                    # local_auth hardware check & authentication wrapper
│   │   │   ├── notification_service.dart                 # 80%/100% budget alerts & 8:00 PM daily reminder scheduler
│   │   │   └── pdf_service.dart                          # A4 monthly financial ledger PDF builder & print/share launcher
│   │   └── theme/
│   │       └── app_theme.dart                            # Material 3 Light & Dark ThemeData and gradients
│   └── features/
│       ├── analytics/
│       │   └── presentation/
│       │       ├── providers/analytics_provider.dart     # Current-month totals, category breakdown & daily series
│       │       └── screens/analytics_screen.dart         # Summary cards, fl_chart PieChart & LineChart views
│       ├── auth/
│       │   ├── data/repositories/auth_repository_impl.dart
│       │   ├── domain/
│       │   │   ├── entities/user_entity.dart
│       │   │   └── repositories/auth_repository.dart
│       │   └── presentation/
│       │       ├── providers/auth_provider.dart          # AuthState hierarchy & AuthNotifier
│       │       └── screens/
│       │           ├── login_screen.dart                 # Email/password + biometric login screen
│       │           └── register_screen.dart              # Account registration + optional biometric opt-in
│       ├── budgets/
│       │   ├── data/repositories/budget_repository_impl.dart
│       │   ├── domain/repositories/budget_repository.dart
│       │   └── presentation/
│       │       ├── providers/budget_provider.dart        # Real-time Firestore budget stream notifier
│       │       └── screens/budget_screen.dart            # Global & per-category budget cards and progress bars
│       └── transactions/
│           ├── data/repositories/transaction_repository_impl.dart
│           ├── domain/
│           │   ├── entities/transaction_entity.dart
│           │   └── repositories/transaction_repository.dart
│           └── presentation/
│               ├── providers/transaction_provider.dart   # Stream listener, search/filter state & budget alert trigger
│               ├── screens/
│               │   ├── dashboard_screen.dart             # 4-tab shell (Ledger, Budgets, Analytics, Profile/Settings)
│               │   └── add_edit_transaction_screen.dart  # Create & edit transaction form
│               └── widgets/filter_sheet.dart             # Modal filter sheet (type, categories, date range)
├── test/
│   ├── unit_test.dart                                    # Currency conversion, TransactionEntity & budget math tests
│   └── widget_test.dart                                  # Splash screen render test with mocked repositories
├── android/                                              # Android Gradle (Kotlin DSL) & Google Services config
├── ios/                                                  # iOS Runner project & Info.plist
├── linux/ macos/ web/ windows/                           # Flutter multi-platform scaffolding
├── analysis_options.yaml                                 # flutter_lints static analysis configuration
├── app_documentation.md                                  # Extended technical documentation
├── firebase.json                                         # FlutterFire platform configuration
└── pubspec.yaml                                          # Dependencies & Flutter project metadata
```

<div align="center">
  <img src="https://capsule-render.vercel.app/api?type=waving&color=0:21384A,55:396685,100:79ADAD&height=110&section=footer" alt="Smart Expense Tracker Footer" width="100%" />
</div>
