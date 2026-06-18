# Expense Tracker

A Flutter mobile app for tracking personal expenses with local SQLite storage and AI-powered receipt scanning and spending insights via Google Gemini.

**Version:** 1.0.0+1  
**Flutter SDK:** ^3.10.4  
**Package name:** `expense`

---

## Features

Everything listed below exists in the current codebase.

### Expense management (offline)

- **Create** expenses manually or from scanned receipt data
- **Read** expense list sorted by date (newest first)
- **Update** existing expenses
- **Delete** expenses with confirmation dialog
- **Pull-to-refresh** on Dashboard and Expense History screens
- Data is stored locally in SQLite — no login, cloud sync, or export

### Dashboard

- Total spending amount (₹)
- Transaction count
- **Spending by Category** — top 4 categories with progress bars
- **Recent Expenses** — latest 5 entries with “See all” link
- Quick actions: **Add Expense** and **Scan Receipt**
- Link to **Expense History** from app bar
- **AI Insights** button (opens Insights screen)

### Expense form fields

| Field | Required | Notes |
|-------|----------|-------|
| Title | Yes | Saved as both `title` and `merchant_name` |
| Amount | Yes | Must be greater than 0; max 2 decimal places |
| Date | Yes | Date picker (2000 → 1 year ahead) |
| Category | Yes | Dropdown from fixed list |
| Notes | No | Optional multi-line text |

### Categories

Fixed list defined in `AppConstants.categories`:

- Food
- Shopping
- Travel
- Utilities
- Entertainment
- Others

### Receipt scanner (requires internet)

- Pick receipt image from **Camera** or **Gallery**
- Sends image to **Gemini 2.5 Flash** to extract:
  - Merchant name
  - Amount
  - Date
  - Category
- **Review Extracted Data** screen pre-fills the expense form
- Warning banner when only partial fields are extracted
- On failure: **Try Again** or **Enter Manually**
- Camera and gallery permissions handled via `permission_handler`

### AI spending insights (requires internet)

Opens from Dashboard with all current expenses. Shows:

**Local analytics (no API call):**

- Total spending and average per expense
- Today’s spending with category mini-chart
- Full category breakdown with percentages
- Top 3 largest expenses
- Last 7 days weekly bar chart (with today vs yesterday trend)
- Up to 6 months monthly bar chart (when 2+ months of data exist)

**AI report (Gemini API):**

- Generated spending report with sections such as total spending, category breakdown, largest expense, trends, and recommendations
- Regenerate via refresh button
- Retry on failure

### Splash screen

- Animated logo, title (“AI Expense Tracker”), and feature highlights
- Auto-navigates to Dashboard after ~2.8 seconds

---

## Tech stack

| Layer | Technology |
|-------|------------|
| UI | Flutter (Material 3, light theme) |
| State management | `flutter_bloc` + `equatable` |
| Dependency injection | `get_it` |
| Local database | `sqflite` |
| HTTP / AI | `http` → Google Gemini API |
| Image picking | `image_picker` |
| Permissions | `permission_handler` |
| Connectivity check | `connectivity_plus` |
| Formatting | `intl` (₹ currency, dates) |

---

## Architecture

Feature-based **Clean Architecture** with three layers per feature:

```
lib/
├── core/
│   ├── constants/       # App routes, categories, API config
│   ├── database/        # SQLite setup (expense_tracker.db)
│   ├── di/              # GetIt dependency injection
│   ├── network/         # GeminiClient, NetworkInfo, ApiException
│   ├── theme/           # AppTheme (blue Material 3 theme)
│   ├── utils/           # Currency, date, validators, MIME detection
│   └── widgets/         # EmptyState, ErrorState, LoadingOverlay
├── features/
│   ├── splash/          # Splash screen
│   ├── expense/         # CRUD — data / domain / presentation
│   ├── receipt_scanner/ # AI receipt scan — data / domain / presentation
│   └── insights/        # Local stats + AI report — data / domain / presentation
└── main.dart            # App entry, MultiBlocProvider, route table
```

**BLoCs registered at app level:**

- `ExpenseBloc` — load, add, update, delete expenses
- `ReceiptScannerBloc` — pick image, scan receipt
- `InsightsBloc` — generate AI insights report

---

## Screens & navigation

| Route | Screen | Description |
|-------|--------|-------------|
| `/` | Splash | Entry screen |
| `/dashboard` | Dashboard | Home with summary and recent expenses |
| `/expenses` | Expense History | Full expense list |
| `/add-expense` | Add Expense | Manual expense form |
| `/expense-details` | Expense Details | View expense; edit or delete |
| *(push)* | Edit Expense | Update form (not in named routes) |
| `/receipt-scanner` | Scan Receipt | Camera / gallery picker |
| `/receipt-review` | Review Extracted Data | Confirm AI-extracted fields |
| `/insights` | Spending Insights | Charts + AI report |

---

## Database schema

**Database:** `expense_tracker.db` (version 1)

**Table:** `expenses`

| Column | Type | Description |
|--------|------|-------------|
| `id` | INTEGER PK | Auto-increment |
| `title` | TEXT | Expense title |
| `merchant_name` | TEXT | Merchant (nullable) |
| `amount` | REAL | Amount |
| `date` | TEXT | ISO date string |
| `category` | TEXT | Category name |
| `notes` | TEXT | Optional notes |
| `created_at` | TEXT | Creation timestamp |
| `updated_at` | TEXT | Last update timestamp |

---

## AI configuration (Gemini)

Receipt scanning and insights call the Gemini API.

| Setting | Value |
|---------|-------|
| Model | `gemini-2.5-flash` |
| Base URL | `https://generativelanguage.googleapis.com/v1beta/models` |
| Timeout | 30 seconds |
| API key | `GEMINI_API_KEY` dart-define, or default in `app_constants.dart` |

**Set your API key (recommended):**

```bash
flutter run --dart-define=GEMINI_API_KEY=your_api_key_here
```

Or edit `lib/core/constants/app_constants.dart`:

```dart
static const String geminiApiKey = String.fromEnvironment(
  'GEMINI_API_KEY',
  defaultValue: 'your_key_here',
);
```

**Requires internet:** Receipt scan and AI insights check connectivity before calling the API. Expense CRUD works fully offline.

---

## Getting started

### Prerequisites

- Flutter SDK ^3.10.4
- Android Studio / Xcode for device emulators
- A valid [Google Gemini API key](https://aistudio.google.com/apikey) for AI features

### Install & run

```bash
# Clone the repository
cd Expense_Tracker

# Install dependencies
flutter pub get

# Run on connected device or emulator
flutter run --dart-define=GEMINI_API_KEY=your_api_key_here
```

### Build release APK

```bash
flutter build apk --release --dart-define=GEMINI_API_KEY=your_api_key_here
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

### App launcher icon

Configured via `flutter_launcher_icons` in `pubspec.yaml`. Regenerate with:

```bash
dart run flutter_launcher_icons
```

---

## Permissions

### Android (`AndroidManifest.xml`)

- `INTERNET` — Gemini API calls
- `CAMERA` — Receipt camera capture
- `READ_MEDIA_IMAGES` — Gallery access (Android 13+)
- `READ_EXTERNAL_STORAGE` — Gallery access (Android ≤ 12)

### iOS (`Info.plist`)

- `NSCameraUsageDescription` — Camera for receipts
- `NSPhotoLibraryUsageDescription` — Gallery for receipt images

---

## Currency & locale

- Amounts displayed in **Indian Rupee (₹)** using `intl` locale `en_IN`
- Dates: `dd MMM yyyy` (e.g. `18 Jun 2026`)
- Created timestamp: `dd MMM yyyy, hh:mm a`

---

## Dependencies

**Runtime (`pubspec.yaml`):**

- `flutter_bloc`, `equatable`, `get_it`
- `sqflite`, `path`, `path_provider`
- `http`, `connectivity_plus`
- `image_picker`, `permission_handler`
- `intl`

**Dev:**

- `flutter_test`, `flutter_lints`, `flutter_launcher_icons`

---

## Tests

One unit test in `test/widget_test.dart` validates app constants (app name and category list).

Run tests:

```bash
flutter test
```

---

## What this app does not include

These are **not** implemented in the current codebase:

- User authentication or accounts
- Cloud backup or multi-device sync
- Budget limits or alerts
- Data export (CSV/PDF)
- Dark theme
- Web or desktop targets as primary platforms
- Automated widget/integration tests beyond the constants test

---

## Assets

- `assets/images/Expensse_tracker_icon.png` — App icon and splash logo
- `assets/images/app_icon_foreground.png` — Android adaptive icon foreground
