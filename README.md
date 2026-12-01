# LitBook

LitBook is a Flutter mobile application for discovering, organizing, downloading and reading books.

## Features

- Book discovery using the Open Library API.
- Search by book title and author.
- Book details and cover images.
- Personal library with CRUD operations.
- Reading status, progress, ratings and notes.
- Account registration and login.
- Persistent sessions using secure storage.
- Separate libraries for different user accounts.
- Project Gutenberg catalogue with local search.
- Language filters, sorting and catalogue pagination.
- Automatic EPUB downloads.
- PDF and EPUB file import.
- Offline reading of downloaded and imported books.
- EPUB screen pagination and swipe navigation.
- Bookmarks and saved reading position.
- Adjustable reading font size.
- Estimated remaining reading time and word count.
- Profile photo management.
- Light, dark and system themes.
- Real and Fake application modes.

## Screenshots

Screenshots will be added before the final release.

<!--
![Catalogue](docs/screenshots/catalogue.png)
![My Library](docs/screenshots/library.png)
![Free to Read](docs/screenshots/free_books.png)
![EPUB Reader](docs/screenshots/epub_reader.png)
-->

## Getting Started

### Requirements

- Flutter SDK
- Dart SDK
- Android Studio or Xcode
- Android device, emulator or iOS simulator

### Installation

```bash
git clone https://github.com/t-kayerzhan/litbook.git
cd litbook
flutter pub get
```

### Real Mode

```bash
flutter run --dart-define=USE_FAKES=false
```

Real Mode uses Open Library, MockAPI and Project Gutenberg.

An internet connection is required for remote operations and
the initial download of an online book.

### Fake Mode

```bash
flutter run --dart-define=USE_FAKES=true
```

Fake Mode uses local repositories and demonstration data.
It is intended for offline demonstrations and testing.

### Demo Account

Email: reader@litbook.com

Password: LitBook123

## Architecture

The project uses a feature-first architecture with separate
presentation, state management, repository and model layers.

- Screens and widgets display application data.
- ChangeNotifier manages feature state and business rules.
- Repository interfaces define data operations.
- HTTP, local and fake repositories provide data.
- Core contains shared configuration, networking and widgets.

```text
lib/
  core/
  features/
    account/
    catalogue/
    free_books/
    library/
    settings/
test/
assets/
docs/
tool/
```

## Data Sources

| Source | Purpose |
|---|---|
| Open Library | Book search and metadata |
| MockAPI | Educational backend for profiles and personal libraries |
| Project Gutenberg | Ebook catalogue and downloadable editions |
| SharedPreferences | Settings and local reading metadata |
| Flutter Secure Storage | Local account credentials and session information |
| Application Documents | Imported and downloaded documents |

The Gutenberg catalogue is bundled as a local metadata asset.
Complete books are downloaded only when selected by the user.

## Testing

Run the complete automated test suite:

```bash
flutter test
```

Static analysis and formatting:

```bash
flutter analyze
dart format --output=none --set-exit-if-changed lib test
```

Architecture and code quality checks:

```bash
bash tool/check_layers.sh
python3 tool/audit_code.py
```

Last confirmed automated test result: 188 passing tests.

The final result will be updated after the remaining
regression tests are executed.

## Android Release

Release build command:

```bash
flutter build apk \
  --release \
  --target-platform android-arm64 \
  --split-per-abi \
  --dart-define-from-file=env/prod.json \
  --obfuscate \
  --split-debug-info=build/debug-symbols
```

A signed release requires the project's private Android
signing configuration.

Signing keys and passwords must not be committed to Git.

## Security and Limitations

LitBook is an educational project.

Account passwords are processed using salted password hashing.
Local session information is stored using secure storage.

MockAPI is not a production authentication service.
The application does not provide production-level server-side
authorization or cross-device authentication.

Local reading data is separated by account and application mode.

Reading time is estimated using 200 words per minute.
EPUB screen page counts depend on the screen size and font settings.

Reader progress and manually tracked My Library progress
are separate features.

The availability of remote books depends on the source server.
Copyright and distribution restrictions may differ by country.

## Team

| Developer | Main responsibilities |
|---|---|
| Tanzilya | Architecture, API client, catalogue, caching, PDF and EPUB reader |
| Aiganym | Account, personal library, profile and settings |

The table describes the original feature ownership.
Actual contributions are documented in the Git history.

## Documentation

- [Architecture decisions](docs/decisions.md)
- [Packages](docs/packages.md)
- [Book sources](docs/book_sources.md)
- [Changelog](CHANGELOG.md)
- [Release checklist](docs/release_checklist.md)

## Demonstration

Final demonstration video: pending.

## Repository

https://github.com/t-kayerzhan/litbook
