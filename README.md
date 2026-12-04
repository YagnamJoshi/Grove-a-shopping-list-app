
<div align="center">

<img src="assets/icon.png" width="120" alt="Grove Logo"/>

# Grove

### Shop smarter. Waste less. Stay organised.

A modern, offline-first grocery shopping, pantry management
and expense tracking application built with Flutter.

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Android](https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-green?style=for-the-badge)
![Version](https://img.shields.io/badge/Version-1.0.0-green?style=for-the-badge)

[Download APK](https://github.com/YagnamJoshi/Grove/releases/latest)
· [Report Bug](https://github.com/YagnamJoshi/Grove/issues)
· [Request Feature](https://github.com/YagnamJoshi/Grove/issues)

</div>

---

## About Grove

Grove is an all-in-one grocery and household management
application designed to simplify everyday shopping.

Unlike traditional shopping checklist applications,
Grove combines grocery planning, purchase history,
pantry inventory, budget management and spending
analytics into a single intuitive interface.

The application works entirely offline, keeping
personal shopping information on the user's device
without requiring an account or a remote server.

## Features

### Shopping Lists

- Create and manage multiple shopping lists.
- Add, edit and delete grocery items.
- Adjust quantities and measurement units.
- Track estimated and actual purchase prices.
- Mark items as purchased.
- Assign categories, priorities and notes.
- Search and filter products.
- Reuse frequently purchased products.
- Track estimated shopping totals.

### Purchase History

- Record completed shopping trips.
- View previous purchases.
- Track shopping dates and stores.
- Review individual purchased products.
- Reuse previous shopping lists.
- Track historical product prices.

### Expense Tracking

- Monitor grocery spending.
- View spending analytics.
- Set monthly grocery budgets.
- Track remaining budget.
- Analyse category-wise expenses.
- Compare recorded product prices across stores.

### Pantry Management

- Maintain household inventory.
- Track available quantities.
- Configure low-stock thresholds.
- Record product expiry dates.
- Identify expired and low-stock products.
- Add pantry products to shopping lists.

### Personalisation

- Custom grocery categories.
- Favourite products.
- Store management.
- Light, dark and system themes.
- Indian Rupee (INR) currency support.
- Smooth interface animations.
- Material 3 design.

### Data Management

- Offline local data persistence.
- Manual backup and restore.
- CSV data export.
- No mandatory registration.
- No external backend required.

## Screenshots

<!-- Add your actual screenshots before enabling this section.

| Home | Shopping List | Pantry |
|:---:|:---:|:---:|
| ![](docs/screenshots/home.png) | ![](docs/screenshots/shopping.png) | ![](docs/screenshots/pantry.png) |

| History | Insights | Dark Mode |
|:---:|:---:|:---:|
| ![](docs/screenshots/history.png) | ![](docs/screenshots/insights.png) | ![](docs/screenshots/dark-mode.png) |

-->

Screenshots coming soon.

## Technology Stack

| Technology | Purpose |
|---|---|
| Flutter | Application framework |
| Dart | Programming language |
| Material 3 | User interface |
| SharedPreferences | Local data persistence |
| JSON | Data storage and backup |
| CSV | Data export |
| Flutter Animations | Interface transitions |
| GitHub Actions | Automated Android builds |

## Application Architecture

```mermaid
flowchart TD
    A[Flutter User Interface] --> B[Application State]
    B --> C[Shopping Lists]
    B --> D[Purchase History]
    B --> E[Pantry Management]
    B --> F[Expense Analytics]
    C --> G[Local Data Layer]
    D --> G
    E --> G
    F --> G
    G --> H[SharedPreferences]
    G --> I[JSON Backup]
    G --> J[CSV Export]
```

## Installation

### Android APK

1. Visit the GitHub Releases page.
2. Download the latest APK.
3. Open the APK on your Android device.
4. Allow installation from the selected source if prompted.
5. Install and launch Grove.

[Download Grove](https://github.com/YagnamJoshi/Grove/releases/latest)

### Build from Source

#### Prerequisites

- Flutter SDK
- Dart SDK
- Android SDK
- Android Studio or Visual Studio Code
- Git

#### Clone the Repository

```bash
git clone https://github.com/YagnamJoshi/Grove.git
cd Grove
```

#### Install Dependencies

```bash
flutter pub get
```

#### Run the Application

```bash
flutter run
```

#### Run in Chrome

```bash
flutter run -d chrome
```

#### Build Android APK

```bash
flutter build apk --release
```

The generated APK will be available at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

#### Build Architecture-Specific APKs

```bash
flutter build apk --release --split-per-abi
```

#### Build Android App Bundle

```bash
flutter build appbundle --release
```

## Privacy

Grove is designed with an offline-first approach.

Shopping lists, purchase records, pantry information
and preferences are stored locally on the user's device.

No account or remote database is required.

For more information, see [PRIVACY.md](PRIVACY.md).

## Roadmap

- [ ] Barcode scanning
- [ ] Advanced category customisation
- [ ] Recurring shopping lists
- [ ] Expiry notifications
- [ ] Home screen widgets
- [ ] SQLite database migration
- [ ] Optional household synchronisation
- [ ] Receipt scanning
- [ ] Multilingual support
- [ ] Google Play Store release

## Contributing

Contributions, suggestions and bug reports are welcome.

1. Fork the repository.
2. Create a feature branch.
3. Commit your changes.
4. Push your branch.
5. Open a pull request.

## License

This project is licensed under the MIT License.

See [LICENSE](LICENSE) for more information.

## Developer

**Yagnam Joshi**

[GitHub](https://github.com/YagnamJoshi)

---

<div align="center">

Made with Flutter.

**Grove — Your everyday essentials, organised.**

If you find this project useful, consider giving it a star.

</div>
