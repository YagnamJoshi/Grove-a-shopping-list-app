
<div align="center">

# 🌿 Grove

### Shop smarter. Waste less. Stay organised.

**Your everyday grocery, pantry and expense management companion.**

A modern, offline-first Android application that brings grocery planning,
household inventory, purchase history and spending analytics together
in one beautiful, intuitive experience.

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Android](https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=white)
![Material 3](https://img.shields.io/badge/Material_3-205C37?style=for-the-badge&logo=materialdesign&logoColor=white)

[![Build Status](https://github.com/YagnamJoshi/Grove-a-shopping-list-app/actions/workflows/build.yml/badge.svg)](https://github.com/YagnamJoshi/Grove-a-shopping-list-app/actions)
[![GitHub Release](https://img.shields.io/github/v/release/YagnamJoshi/Grove-a-shopping-list-app?include_prereleases&color=205C37)](https://github.com/YagnamJoshi/Grove-a-shopping-list-app/releases)
[![Downloads](https://img.shields.io/github/downloads/YagnamJoshi/Grove-a-shopping-list-app/total?color=205C37)](https://github.com/YagnamJoshi/Grove-a-shopping-list-app/releases)
[![Stars](https://img.shields.io/github/stars/YagnamJoshi/Grove-a-shopping-list-app)](https://github.com/YagnamJoshi/Grove-a-shopping-list-app/stargazers)
[![Issues](https://img.shields.io/github/issues/YagnamJoshi/Grove-a-shopping-list-app)](https://github.com/YagnamJoshi/Grove-a-shopping-list-app/issues)
[![License](https://img.shields.io/github/license/YagnamJoshi/Grove-a-shopping-list-app)](LICENSE)

<br/>

[![Download Grove](https://img.shields.io/badge/Download_Grove-205C37?style=for-the-badge&logo=android&logoColor=white)](https://github.com/YagnamJoshi/Grove-a-shopping-list-app/releases/latest)

[All Releases](https://github.com/YagnamJoshi/Grove-a-shopping-list-app/releases) ·
[Explore Features](#features) ·
[View Screenshots](#screenshots) ·
[Installation](#installation) ·
[Report Bug](https://github.com/YagnamJoshi/Grove-a-shopping-list-app/issues/new) ·
[Request Feature](https://github.com/YagnamJoshi/Grove-a-shopping-list-app/issues/new)

</div>

---

## About Grove

Grove is an all-in-one grocery and household management application
designed to make everyday shopping simpler, smarter and more organised.

Traditional grocery applications often focus only on shopping checklists.
Grove goes beyond that by connecting shopping lists, purchase records,
household inventory, product prices and monthly budgets within a
single application.

Built using Flutter and Material 3, Grove offers a modern interface,
smooth animations, customisable preferences and offline functionality.

Your data stays on your device. No mandatory accounts, subscriptions
or external servers are required for core functionality.

## Why Grove?

| Feature | Description |
|---|---|
| Offline-first | Manage your groceries without an internet connection. |
| All-in-one | Shopping, pantry, history and expenses in one application. |
| Privacy-focused | Personal shopping records are stored locally. |
| Budget-conscious | Monitor spending and manage monthly grocery budgets. |
| Customisable | Personal categories, stores, favourites and themes. |
| Modern design | Material 3 interface with smooth animations. |
| India-friendly | Native Indian Rupee (INR) currency support. |
| Open source | Transparent and community-driven development. |

---

## Features

### 🛒 Smart Shopping Lists

- Create and manage multiple shopping lists.
- Rename, share and delete shopping lists.
- Add, edit and remove grocery products.
- Manage quantities using quick increment and decrement controls.
- Support multiple measurement units.
- Track estimated and actual purchase prices.
- Mark products as purchased.
- Assign categories, priorities and personal notes.
- Search and filter grocery items.
- Access favourite and frequently purchased products.
- Monitor shopping progress.
- Calculate estimated shopping totals.
- Complete shopping trips and save purchase records.

### 📜 Purchase History

- Automatically record completed shopping trips.
- View previous grocery purchases.
- Track shopping dates and store information.
- Review individual purchased products.
- Search historical purchase records.
- Edit previous purchase details.
- Reuse previous shopping lists.
- Track historical product prices.
- Manage and delete shopping records.

### 📊 Expense Tracking and Analytics

- Monitor total grocery expenditure.
- Set monthly grocery budgets.
- Track remaining budget.
- Analyse category-wise spending.
- Review daily, weekly, monthly and yearly expenses.
- Identify frequently purchased products.
- Track historical product prices.
- Compare recorded prices across stores.
- Make more informed shopping decisions.

### 📦 Pantry Management

- Maintain household inventory.
- Track available product quantities.
- Configure low-stock thresholds.
- Record product expiry dates.
- Identify expired and low-stock products.
- Update pantry quantities quickly.
- Add pantry products directly to shopping lists.
- Optionally transfer purchased products into pantry inventory.
- Reduce unnecessary purchases and household waste.

### 🎨 Personalisation

- Create and manage custom grocery categories.
- Manage frequently visited stores.
- Save favourite products.
- Choose between light, dark and system themes.
- Enjoy a responsive Material 3 interface.
- Access animated dialogs and page transitions.
- View prices in Indian Rupees (INR).

### 🔒 Privacy and Data Management

- Offline local data persistence.
- JSON backup and restore.
- CSV data export.
- No mandatory account creation.
- No external backend required.
- User-controlled data management.

---

## Screenshots

<div align="center">

### Main Interface

| Home | Shopping List | Pantry |
|:---:|:---:|:---:|
| <img src="docs/screenshots/home.png" width="240" alt="Grove Home"/> | <img src="docs/screenshots/shopping.png" width="240" alt="Shopping List"/> | <img src="docs/screenshots/pantry.png" width="240" alt="Pantry Management"/> |

### History and Analytics

| Purchase History | Spending Insights | Dark Mode |
|:---:|:---:|:---:|
| <img src="docs/screenshots/history.png" width="240" alt="Purchase History"/> | <img src="docs/screenshots/insights.png" width="240" alt="Spending Insights"/> | <img src="docs/screenshots/dark-mode.png" width="240" alt="Dark Mode"/> |

### Management and Customisation

| Add Product | Settings | Categories |
|:---:|:---:|:---:|
| <img src="docs/screenshots/add-product.png" width="240" alt="Add Product"/> | <img src="docs/screenshots/settings.png" width="240" alt="Settings"/> | <img src="docs/screenshots/categories.png" width="240" alt="Category Management"/> |

</div>

---

## Application Modules

| Module | Functionality |
|---|---|
| Home | Dashboard, shopping overview, budget summary and quick actions. |
| Shopping | Shopping lists, products, quantities, prices and checkout. |
| History | Previous shopping trips and purchase records. |
| Insights | Spending analytics, budgets and product price history. |
| Pantry | Household inventory, expiry tracking and stock management. |
| Settings | Appearance, categories, stores, backup and restore. |

## Application Workflow

```mermaid
flowchart LR
    A[Plan Shopping] --> B[Create Shopping List]
    B --> C[Add Products]
    C --> D[Purchase Products]
    D --> E[Complete Shopping]
    E --> F[Purchase History]
    E --> G[Pantry Inventory]
    F --> H[Spending Analytics]
    G --> I[Low Stock and Expiry Tracking]
    I --> B
    H --> A
```

Grove connects each stage of household grocery management,
from planning purchases to tracking inventory and analysing expenses.

---

## Technology Stack

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform application framework |
| Dart | Primary programming language |
| Material 3 | User interface and design system |
| SharedPreferences | Local application data persistence |
| JSON | Structured data storage and backup |
| CSV | Shopping and expense data export |
| File Picker | Importing backup files |
| Share Plus | Sharing shopping lists and exported files |
| Path Provider | Accessing application storage directories |
| Flutter Animations | Interactive interface transitions |
| Gradle | Android application build system |
| GitHub Actions | Automated Android builds |
| GitHub Releases | Application distribution |

## Application Architecture

```mermaid
flowchart TD
    A[Flutter Material 3 Interface] --> B[Application State]

    B --> C[Shopping Lists]
    B --> D[Purchase History]
    B --> E[Pantry Management]
    B --> F[Expense Analytics]
    B --> G[Application Settings]

    C --> H[Local Data Layer]
    D --> H
    E --> H
    F --> H
    G --> H

    H --> I[SharedPreferences]
    I --> J[Local JSON Data]

    H --> K[Backup and Restore]
    H --> L[CSV Export]

    K --> M[File Picker]
    L --> N[Share Plus]
```

The current implementation uses Flutter application state
and SharedPreferences-based local persistence.

A future version may introduce a dedicated database and
a more modular application architecture as the project grows.

## Data Management

Grove manages several types of locally stored information.

| Data Entity | Information Stored |
|---|---|
| Shopping Lists | List names, identifiers and associated products |
| Products | Names, categories, quantities, units, prices and notes |
| Purchase History | Shopping dates, stores and purchased products |
| Pantry | Product quantities, expiry dates and stock thresholds |
| Categories | Default and user-created product categories |
| Stores | User-managed shopping locations |
| Favourites | Frequently used or favourite grocery products |
| Preferences | Theme, monthly budget and application settings |

---

## Installation

### Method 1 — Download Android APK

The easiest way to install Grove is through GitHub Releases.

<div align="center">

[![Download APK](https://img.shields.io/badge/Download_Latest_APK-205C37?style=for-the-badge&logo=android&logoColor=white)](https://github.com/YagnamJoshi/Grove-a-shopping-list-app/releases/latest)

[View All Releases](https://github.com/YagnamJoshi/Grove-a-shopping-list-app/releases)

</div>

1. Open the [GitHub Releases](https://github.com/YagnamJoshi/Grove-a-shopping-list-app/releases) page.
2. Select the available release.
3. Expand the Assets section if necessary.
4. Download the appropriate APK file.
5. Open the APK on your Android device.
6. Allow installation from the selected source if prompted.
7. Install and launch Grove.

### APK Variants

| APK | Recommended Device |
|---|---|
| `Grove-v1.0.0.apk` | Universal Android installation |
| `Grove-v1.0.0-arm64.apk` | Modern ARM64 Android smartphones |
| `Grove-v1.0.0-arm32.apk` | Older compatible ARM Android devices |
| `Grove-v1.0.0-x86_64.apk` | Compatible x86 Android devices and emulators |

Available APK variants may differ between releases.

Most modern Android smartphones should use the ARM64 version
when available. The universal APK is recommended if you are
unsure which version to download.

> Early releases may be marked as pre-releases while dependency
> compatibility, application testing and release signing are improved.
> Pre-releases can be accessed from the All Releases page.

> Back up your Grove data before uninstalling the application or
> installing a build signed with a different signing key.

### Method 2 — Build from Source

#### Prerequisites

Ensure the following software is installed:

- Flutter SDK
- Dart SDK (included with Flutter)
- Android SDK with API Level 36
- Compatible Java JDK
- Android Studio or Visual Studio Code
- Git

Verify your Flutter environment:

```bash
flutter doctor -v
```

Accept Android SDK licences if required:

```bash
flutter doctor --android-licenses
```

#### Clone the Repository

```bash
git clone https://github.com/YagnamJoshi/Grove-a-shopping-list-app.git
cd Grove-a-shopping-list-app
```

#### Install Dependencies

```bash
flutter pub get
```

#### Analyse Source Code

```bash
flutter analyze
```

#### Run on Android

Connect an Android device with USB debugging enabled
or start an Android emulator.

```bash
flutter devices
flutter run
```

#### Run in Chrome

```bash
flutter run -d chrome
```

> Grove is primarily designed for Android.
> Some native file operations, backup and export features
> may not work in the browser.

#### Build Universal APK

```bash
flutter build apk --release
```

Output location:

```text
build/app/outputs/flutter-apk/app-release.apk
```

#### Build Architecture-Specific APKs

```bash
flutter build apk --release --split-per-abi
```

Output files:

```text
build/app/outputs/flutter-apk/
├── app-arm64-v8a-release.apk
├── app-armeabi-v7a-release.apk
└── app-x86_64-release.apk
```

#### Build Android App Bundle

```bash
flutter build appbundle --release
```

Output location:

```text
build/app/outputs/bundle/release/app-release.aab
```

Production signing must be configured separately
before Google Play Store distribution.

---

## Build Compatibility

The current Android build uses the following dependency configuration:

| Component | Version |
|---|---|
| Android compile SDK | 36 |
| File Picker | 10.3.10 |
| Share Plus | 12.0.2 |
| Application Version | 1.0.0 |
| Build Number | 1 |

The File Picker dependency is temporarily pinned to maintain
compatibility with the current Android build environment.

Newer compatible versions will be evaluated in future releases,
including available security fixes.

Avoid upgrading all dependencies simultaneously without testing.

The `pubspec.lock` file is maintained in the repository
to support consistent dependency resolution.

## Automated Builds

Grove uses GitHub Actions for automated Android builds.

[![Grove Android Build](https://github.com/YagnamJoshi/Grove-a-shopping-list-app/actions/workflows/build.yml/badge.svg)](https://github.com/YagnamJoshi/Grove-a-shopping-list-app/actions/workflows/build.yml)

The workflow is triggered when:

- Changes are pushed to the `main` branch.
- Pull requests target the `main` branch.
- A build is manually triggered.

```mermaid
flowchart LR
    A[Git Push] --> B[GitHub Actions]
    B --> C[Setup Flutter and Android SDK]
    C --> D[Install Dependencies]
    D --> E[Static Analysis]
    E --> F[Build Android APKs]
    F --> G[Upload Build Artifacts]
```

### Build Artifacts

The configured workflow generates:

- Universal Android APK
- ARM64 APK
- ARM32 APK
- x86_64 APK

Build artifacts can be accessed through the
[GitHub Actions](https://github.com/YagnamJoshi/Grove-a-shopping-list-app/actions) page
after a successful workflow run.

### Download Development Builds

1. Open the [Actions](https://github.com/YagnamJoshi/Grove-a-shopping-list-app/actions) tab.
2. Select a successful Grove Android Build workflow.
3. Scroll down to the Artifacts section.
4. Download the `Grove-Android` artifact.
5. Extract the downloaded ZIP file.
6. Select the appropriate APK.

Development builds may contain experimental features or unfinished changes.

Public application releases are managed separately through
[GitHub Releases](https://github.com/YagnamJoshi/Grove-a-shopping-list-app/releases).

---

## Project Structure

```text
Grove-a-shopping-list-app/
│
├── .github/
│   └── workflows/
│       └── build.yml
│
├── android/
│   └── Android platform configuration
│
├── assets/
│   └── icon.png
│
├── docs/
│   └── screenshots/
│       ├── home.png
│       ├── shopping.png
│       ├── pantry.png
│       ├── history.png
│       ├── insights.png
│       ├── dark-mode.png
│       ├── add-product.png
│       ├── settings.png
│       └── categories.png
│
├── lib/
│   └── main.dart
│
├── web/
│   └── Web platform configuration
│
├── .gitignore
├── analysis_options.yaml
├── pubspec.yaml
├── pubspec.lock
├── CHANGELOG.md
├── PRIVACY.md
├── LICENSE
└── README.md
```

---

## Privacy and Security

Grove follows an offline-first approach.

- Grocery information is stored locally on the device.
- No mandatory user account is required.
- No developer-operated remote database is required.
- Users can manually export and back up their information.
- Application data can be removed through device settings.

Local storage should not be considered encrypted storage.
Exported backup files may contain personal shopping information
and should be handled carefully.

Operating system backup services may handle application data
according to device settings.

Read the complete [Privacy Policy](PRIVACY.md).

---

## Development Roadmap

### Phase 1 — Core Application

- [x] Multiple grocery shopping lists
- [x] Product management
- [x] Custom categories
- [x] Store management
- [x] Purchase history
- [x] Monthly budgets
- [x] Spending analytics
- [x] Product price history
- [x] Pantry inventory
- [x] Low-stock and expiry indicators
- [x] Light and dark themes
- [x] JSON backup and restore
- [x] CSV export
- [x] Android APK compilation

### Phase 2 — Application Improvements

- [ ] Category renaming
- [ ] Custom category icons and colours
- [ ] Drag-and-drop category reordering
- [ ] Subcategories
- [ ] Recurring shopping lists
- [ ] Advanced search and filtering
- [ ] Additional measurement units
- [ ] Improved spending visualisations
- [ ] Application onboarding
- [ ] Additional accessibility improvements
- [ ] Automated unit and widget tests
- [ ] Modular code architecture
- [ ] Dependency compatibility and security improvements

### Phase 3 — Smart Grocery Management

- [ ] Barcode scanning
- [ ] Product recognition
- [ ] Receipt scanning using OCR
- [ ] Smart shopping suggestions
- [ ] Automatic shopping list generation
- [ ] Grocery consumption analysis
- [ ] Predictive low-stock reminders
- [ ] Expiry notifications
- [ ] Advanced budget recommendations

### Phase 4 — Platform Expansion

- [ ] SQLite database migration
- [ ] Optional household synchronisation
- [ ] Shared household shopping lists
- [ ] Home screen widgets
- [ ] Multilingual support
- [ ] Additional currency support
- [ ] Persistent production release signing
- [ ] Google Play Store release
- [ ] Improved web support
- [ ] Evaluate iOS support

The roadmap represents planned improvements and may evolve
based on user feedback and development priorities.

---

## Frequently Asked Questions

### Does Grove require an internet connection?

No. Core shopping, pantry, history and expense management
features work offline.

### Is Grove free?

Grove is an open-source application distributed through GitHub.
No mandatory subscription is required for core functionality.

### Where is my data stored?

Application information is stored locally on your device.

### Can I transfer my data to another phone?

Grove supports manual JSON backup and restore.
Export your backup from the old device and import it
on the new device.

### Can I use Grove on a computer?

Grove can be run through Flutter's web development environment.
However, some Android-specific features may not work in browsers.

### Will uninstalling Grove delete my data?

Uninstalling the application may remove locally stored information.
Create a backup before uninstalling or changing devices.

### How do I update Grove?

Download the newer APK from the
[GitHub Releases](https://github.com/YagnamJoshi/Grove-a-shopping-list-app/releases)
page and install it.

Updates require the same Android application ID and compatible
signing credentials. Back up your data before updating,
especially when installing early development releases.

### Is Grove available on Google Play?

Not currently. Google Play Store distribution is planned
for a future release.

### How can I report a problem?

Visit the [GitHub Issues](https://github.com/YagnamJoshi/Grove-a-shopping-list-app/issues)
page and create a new issue describing the problem.

---

## Contributing

Contributions, suggestions and bug reports are welcome.

### Getting Started

1. Fork this repository.
2. Clone your fork.
3. Create a new feature branch.
4. Make your changes.
5. Test your changes.
6. Commit and push your branch.
7. Submit a pull request.

```bash
git checkout -b feature/new-feature
```

Before submitting a pull request:

```bash
dart format lib/
flutter analyze
flutter build apk --release
```

### Commit Conventions

| Prefix | Purpose |
|---|---|
| `feat:` | New functionality |
| `fix:` | Bug fixes |
| `ui:` | User interface improvements |
| `docs:` | Documentation |
| `refactor:` | Code restructuring |
| `perf:` | Performance improvements |
| `test:` | Testing improvements |
| `chore:` | Project maintenance |

### Report Issues

Found a bug or have an idea for Grove?

- [Report a Bug](https://github.com/YagnamJoshi/Grove-a-shopping-list-app/issues/new)
- [Request a Feature](https://github.com/YagnamJoshi/Grove-a-shopping-list-app/issues/new)
- [Browse Existing Issues](https://github.com/YagnamJoshi/Grove-a-shopping-list-app/issues)
- [View Pull Requests](https://github.com/YagnamJoshi/Grove-a-shopping-list-app/pulls)

Please avoid including personal shopping records,
private backup files or sensitive information in public issues.

---

## Version History

| Version | Description | Release |
|---|---|---|
| v1.0.0 | Initial Android application release | [View Release](https://github.com/YagnamJoshi/Grove-a-shopping-list-app/releases/tag/v1.0.0) |

See [CHANGELOG.md](CHANGELOG.md) for detailed version history.

All available application builds can be found in
[GitHub Releases](https://github.com/YagnamJoshi/Grove-a-shopping-list-app/releases).

## License

This project is licensed under the MIT License.

You are free to use, modify and distribute this software
subject to the terms of the licence.

See the [LICENSE](LICENSE) file for more information.

## Developer

<div align="center">

### Yagnam Joshi

Developer and maintainer of Grove.

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=flat-square&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=flat-square&logo=dart&logoColor=white)
![Open Source](https://img.shields.io/badge/Open_Source-205C37?style=flat-square)

[![GitHub](https://img.shields.io/badge/GitHub-YagnamJoshi-181717?style=for-the-badge&logo=github)](https://github.com/YagnamJoshi)

</div>

---

<div align="center">

<img src="assets/icon.png" width="65" alt="Grove Logo"/>

### Grove

**Your everyday essentials, organised.**

Shop smarter. Waste less. Stay organised.

Built with Flutter and a passion for useful software.

If you find Grove useful, consider giving the repository a ⭐

[![Download Grove](https://img.shields.io/badge/Download_Grove-205C37?style=for-the-badge&logo=android&logoColor=white)](https://github.com/YagnamJoshi/Grove-a-shopping-list-app/releases/latest)

[All Releases](https://github.com/YagnamJoshi/Grove-a-shopping-list-app/releases) ·
[Report Issues](https://github.com/YagnamJoshi/Grove-a-shopping-list-app/issues) ·
[View Source](https://github.com/YagnamJoshi/Grove-a-shopping-list-app)

Copyright © 2026 Yagnam Joshi

</div>
