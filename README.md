# Expense Tracker App

A feature-rich, offline-first personal finance management application built with **Flutter** and **Dart**. It helps users track income and expenses, manage monthly budgets, monitor spending habits, and protect their financial data with app lock functionality.

## 📱 Screenshots

<!-- Add your app screenshots inside the screenshots/ folder -->

| Home Screen | Transaction Details |
|---|---|
| ![Home Screen](screenshots/home.png) | ![Transaction Details](screenshots/transaction_details.png) |

[//]: # (![img.png]&#40;img.png&#41;)

[//]: # (![img_1.png]&#40;img_1.png&#41;)

[//]: # (![img_2.png]&#40;img_2.png&#41;)

[//]: # (![img_3.png]&#40;img_3.png&#41;)

[//]: # (![img_4.png]&#40;img_4.png&#41;)

[//]: # (![img_5.png]&#40;img_5.png&#41;)

## 📱 Screenshots

\<p align="center">   \<img src="screenshots/img.png" width="250"/>   \<img src="screenshots/img_1.png" width="250"/>   \<img src="screenshots/img_2.png" width="250"/> \</p>

\<p align="center">   \<img src="screenshots/img_3.png" width="250"/>   \<img src="screenshots/img_4.png" width="250"/>   \<img src="screenshots/img_5.png" width="250"/> \</p>


| Budget Management | App Lock |
|---|---|
| ![Budget Screen](screenshots/budget.png) | ![App Lock](screenshots/app_lock.png) |

## ✨ Features

- **Transaction Management:** Add, view, edit, and delete income and expense transactions.
- **Financial Summary:** View total balance, total income, and total expenses.
- **Monthly Overview:** Filter transactions and view monthly financial summaries.
- **Category Analytics:** Visualize expense distribution through a pie chart.
- **Search & Filter:** Search transactions by title or category and filter by income or expense.
- **Sorting:** Sort transactions by newest, oldest, highest amount, or lowest amount.
- **Monthly Budget:** Set a monthly budget and track spending progress.
- **Budget Notifications:** Receive alerts when spending reaches 80% of the budget or exceeds the budget.
- **CSV Export:** Export transaction records to CSV files.
- **PDF Export:** Generate PDF reports of transaction records.
- **App Lock:** Protect the application with a PIN and biometric authentication.
- **Change PIN:** Update your existing app lock PIN.
- **Offline Support:** Store and manage financial data locally without requiring an internet connection.
- **Local Database:** Preserve transaction and budget data using SQLite.

## 🛠️ Tech Stack

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform UI development |
| Dart | Programming language |
| BLoC | State management |
| Clean Architecture | Code organization and separation of concerns |
| Sqflite | Local database |
| Equatable | Value equality |
| SharedPreferences | Local notification state/preferences |
| Flutter Local Notifications | Budget alerts |
| Local Auth | Biometric authentication |
| Flutter Secure Storage | Secure PIN storage |
| CSV | CSV report generation |
| PDF | PDF report generation |
| Share Plus | Sharing exported reports |
| Git & GitHub | Version control |

## 🏗️ Architecture

The application follows **Clean Architecture** principles to keep the code modular, maintainable, and easier to test.

The main architectural layers are:

- **Presentation Layer:** Screens, widgets, BLoC, events, and states.
- **Domain Layer:** Entities, repository contracts, and use cases.
- **Data Layer:** Local data sources, database operations, and repository implementations.

This structure separates business logic from UI and data operations.

## 📂 Project Structure

```text
lib/
├── core/
│   └── services/
├── features/
│   ├── transactions/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   ├── budget/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   └── app_lock/
│       └── presentation/
└── main.dart
```

## 🚀 Getting Started

### Prerequisites

- Flutter SDK
- Dart SDK
- Android Studio or Visual Studio Code
- Android Emulator or a physical Android device

### Installation

1. Clone the repository:

```bash
git clone https://github.com/SUMANCR7/expense_tracker.git
```

2. Navigate to the project directory:

```bash
cd expense_tracker
```

3. Install dependencies:

```bash
flutter pub get
```

4. Run the application:

```bash
flutter run
```

## 🔐 Security & Privacy

- Transactions and budgets are stored locally on the device.
- PIN information is stored using Flutter Secure Storage.
- Biometric authentication is supported on compatible devices.
- The application is designed to work offline.

## 🧪 Testing

The project includes unit tests for important transaction operations and business logic.

Run the tests using:

```bash
flutter test
```

## 🎯 Project Goals

This project was developed to strengthen practical Flutter development skills, including:

- Clean Architecture implementation.
- BLoC state management.
- Local database integration.
- Secure local authentication.
- Notification handling.
- File generation and sharing.
- Maintainable and modular application development.

## 👨‍💻 Developer

**Suman Mandol**

Flutter / Mobile Application Developer

- GitHub: [SUMANCR7](https://github.com/SUMANCR7)

---

*Built with Flutter and Dart ❤️*