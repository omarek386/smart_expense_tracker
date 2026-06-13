# Technical Documentation: Smart Expense Tracker & Personal Finance Manager

This document provides a comprehensive technical overview of the architecture, data models, state management, and configurations of the **Smart Expense Tracker & Personal Finance Manager** application.

---

## 1. Architectural Overview (Clean Architecture)

The application strictly adheres to the principles of **Clean Architecture**, establishing a clear separation of concerns by separating the codebase into three distinct layers:

```mermaid
graph TD
    subgraph Presentation Layer
        UI[Screens & Widgets] --> Providers[Riverpod State Notifiers]
    end
    subgraph Domain Layer
        Providers --> UseCases[Use Cases / Providers]
        UseCases --> RepoInterface[Repository Interfaces]
        RepoInterface --> Entities[Business Entities]
    end
    subgraph Data Layer
        RepoInterfaceImpl[Repository Implementations] --> RepoInterface
        RepoInterfaceImpl --> Firebase[Firebase Auth / Cloud Firestore]
        RepoInterfaceImpl --> LocalStorage[Hive / SharedPreferences]
    end
    style Presentation Layer fill:#e0f2fe,stroke:#0369a1,stroke-width:2px
    style Domain Layer fill:#f0fdf4,stroke:#15803d,stroke-width:2px
    style Data Layer fill:#fff7ed,stroke:#c2410c,stroke-width:2px
```

### Layer Responsibilities
- **Domain Layer (`lib/features/domain/`)**: The core business logic layer. Contains business entities (plain Dart objects) and repository interface contracts. It remains independent of any external packages, plugins, or databases.
- **Data Layer (`lib/features/data/`)**: Handles data operations. Implements repository contracts defined in the domain layer, making connections to Firebase Auth, Cloud Firestore, Hive, and SharedPreferences.
- **Presentation Layer (`lib/features/presentation/`)**: Handles the user interface. It watches Riverpod state providers, renders custom Material 3 UI screens, captures user inputs, and triggers operations.

---

## 2. Feature Modules & Directory Structure

The codebase is organized into modular features, making it highly scaleable:

- **Authentication Module (`lib/features/auth/`)**:
  - `domain/entities/user_entity.dart`: Exposes `UserEntity` representing the user account details.
  - `domain/repositories/auth_repository.dart`: Declares login, registration, logout, and current user retrieval contracts.
  - `data/repositories/auth_repository_impl.dart`: Implements auth contracts. Connects to `FirebaseAuth` and Firestore `/users` collections.
  - `presentation/providers/auth_provider.dart`: Exposes `authProvider` that handles `AuthState` changes (Initial, Loading, Authenticated, Unauthenticated, Error).
  - `presentation/screens/`: Renders [login_screen.dart](file:///home/omar/Downloads/finacial%20app/smart_expense_tracker/lib/features/auth/presentation/screens/login_screen.dart) and [register_screen.dart](file:///home/omar/Downloads/finacial%20app/smart_expense_tracker/lib/features/auth/presentation/screens/register_screen.dart) validation forms.
- **Transactions Module (`lib/features/transactions/`)**:
  - `domain/entities/transaction_entity.dart`: Core data class representing transaction items.
  - `domain/repositories/transaction_repository.dart`: CRUD contract definitions.
  - `data/repositories/transaction_repository_impl.dart`: Firestore subcollection CRUD implementation.
  - `presentation/providers/transaction_provider.dart`: Contains `TransactionNotifier` managing searches, category filtering, and date range slices.
  - `presentation/screens/`: Contains [dashboard_screen.dart](file:///home/omar/Downloads/finacial%20app/smart_expense_tracker/lib/features/transactions/presentation/screens/dashboard_screen.dart) (Bottom Nav Shell / Ledger list) and [add_edit_transaction_screen.dart](file:///home/omar/Downloads/finacial%20app/smart_expense_tracker/lib/features/transactions/presentation/screens/add_edit_transaction_screen.dart) (input forms).
- **Budgets Module (`lib/features/budgets/`)**:
  - `domain/repositories/budget_repository.dart`: Sets global monthly limits and category limits.
  - `data/repositories/budget_repository_impl.dart`: Maps configurations inside Firestore user config documents.
  - `presentation/providers/budget_provider.dart`: Tracks allocations reactively.
  - `presentation/screens/budget_screen.dart`: Visualizes consumption percentages.
- **Analytics Module (`lib/features/analytics/`)**:
  - `presentation/providers/analytics_provider.dart`: Computes current month totals and parses daily data coordinates for charts.
  - `presentation/screens/analytics_screen.dart`: Renders Pie and Line charts using `fl_chart`.

---

## 3. Database Schema Design (Cloud Firestore)

Firestore is structured hierarchically to optimize indexing and secure permissions using Firebase Security Rules:

```text
/users (Collection)
  ├── {userId} (Document)
  │     ├── name: "User Full Name" (String)
  │     ├── email: "user@mail.com" (String)
  │     ├── createdAt: ServerTimestamp (Timestamp)
  │     │
  │     ├── /transactions (Subcollection)
  │     │     └── {transactionId} (Document)
  │     │           ├── amount: 120.50 (Number)
  │     │           ├── category: "Food" (String)
  │     │           ├── date: Timestamp (Timestamp)
  │     │           ├── paymentMethod: "Card" (String)
  │     │           ├── description: "Dinner out" (String)
  │     │           └── type: "expense" (String)
  │     │
  │     └── /budgets (Subcollection)
  │           └── config (Document)
  │                 ├── __global__: 1000.0 (Number)
  │                 ├── Food: 200.0 (Number)
  │                 ├── Transport: 100.0 (Number)
  │                 └── Rent: 500.0 (Number)
```

---

## 4. Offline-First Caching & Synchronization

To satisfy the **Offline-First Strategy**, the app configures Firestore's local storage capabilities inside [main.dart](file:///home/omar/Downloads/finacial%20app/smart_expense_tracker/lib/main.dart):

```dart
FirebaseFirestore.instance.settings = const Settings(
  persistenceEnabled: true,
  cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
);
```

### How Caching and Syncing Works
1. **Writes**: When creating, editing, or deleting transactions/budgets, writes are executed immediately against a local SQLite cache. The local UI state updates instantly with zero network latency.
2. **Offline Queues**: If the device is offline, writes are queued. Once a connection is established, Firestore automatically uploads and merges the modifications with the cloud database.
3. **Reads**: All queries fetch data from the server first if online, but fall back instantly to cached records if the network is unavailable.

---

## 5. Premium Support Services

### A. Notification Service (`lib/core/services/notification_service.dart`)
- **Initialization**: Initializes `flutter_local_notifications` channels on startup.
- **Budget Limit Warnings**: When adding an expense, calculates the current month category spending. If the spent total exceeds **80%** of the category budget, a Warning notification triggers. If it exceeds **100%**, an Overspent notification triggers.
- **Daily Reminders**: Automatically schedules a recurring local notification at **8:00 PM** every day to remind the user to log transactions.

### B. Biometric Authentication (`lib/core/services/biometric_service.dart`)
- **Capabilities Check**: Queries the device hardware using `local_auth` to check if fingerprint or FaceID sensors are present and configured.
- **Secure Toggle**: Users can toggle Biometric Login in settings. This toggle status is saved in SharedPreferences.
- **Login Fallback**: If biometric login is enabled, the login screen automatically prompts a scan. If successful, it logs the user in.

### C. PDF Ledger Generator (`lib/core/services/pdf_service.dart`)
- Generates a styled A4 document containing a Title Header, Summary cards (Total Income, Total Expenses, Net Savings), and a formatted transaction history ledger table.
- Connects directly to the OS print spooler and share sheet dialogs using the `printing` package.

### D. Multi-Currency Support (`lib/core/providers/app_settings_provider.dart`)
- Supports dynamic symbols: **USD ($)**, **EUR (€)**, **GBP (£)**, **EGP (E£)**, and **SAR (SR)**.
- Converts stored currency values in real-time according to exchange factors before formatting in the UI.

---

## 6. Build & Setup Commands

### Setup Environment
```bash
flutter pub get
```

### Running the App
```bash
# Debug run on the active connected device (Chrome, Linux, or Simulator)
flutter run

# Run specifically on Chrome
flutter run -d chrome
```

### Code Formatting
```bash
flutter format .
```

### Run Tests
```bash
flutter test
```

### Compile Release APK (Android)
```bash
flutter build apk --release
```
