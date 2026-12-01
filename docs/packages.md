# Flutter Packages

The project uses the following direct dependencies.

The exact resolved versions are recorded in pubspec.lock.
Package metadata should be verified using the linked Pub.dev pages.

| Package | Declared version | Purpose | Source |
|---|---|---|---|
| cupertino_icons | ^1.0.8 | iOS-style icons | https://pub.dev/packages/cupertino_icons |
| http | ^1.6.0 | HTTP requests and ebook downloads | https://pub.dev/packages/http |
| provider | ^6.1.5+1 | Dependency injection and state management | https://pub.dev/packages/provider |
| flutter_secure_storage | ^11.2.0 | Secure credential and session storage | https://pub.dev/packages/flutter_secure_storage |
| shared_preferences | ^2.5.6 | Settings and reader metadata | https://pub.dev/packages/shared_preferences |
| path_provider | ^2.1.6 | Application file directories | https://pub.dev/packages/path_provider |
| permission_handler | 12.0.3 | Runtime permission handling | https://pub.dev/packages/permission_handler |
| image_picker | ^1.2.4 | Profile photo selection | https://pub.dev/packages/image_picker |
| url_launcher | ^6.3.3 | Opening external links | https://pub.dev/packages/url_launcher |
| package_info_plus | ^10.2.2 | Application version information | https://pub.dev/packages/package_info_plus |
| file_picker | ^13.4.1 | Importing PDF and EPUB files | https://pub.dev/packages/file_picker |
| pdfx | ^2.11.1 | PDF rendering and navigation | https://pub.dev/packages/pdfx |
| epubx | ^4.0.0 | EPUB metadata and content extraction | https://pub.dev/packages/epubx |
| html | ^0.15.7 | Parsing EPUB HTML content | https://pub.dev/packages/html |
| archive | ^3.6.1 | EPUB archive processing | https://pub.dev/packages/archive |
| xml | ^6.6.1 | EPUB spine and Gutenberg RDF parsing | https://pub.dev/packages/xml |
| cryptography | ^2.9.0 | Salted password hashing | https://pub.dev/packages/cryptography |

## Development Dependencies

- flutter_test: automated unit and widget testing.
- flutter_lints: static code quality rules.

## Dependency Management

The project commits pubspec.lock to preserve resolved versions.

Packages should not be upgraded immediately before release
without running regression tests.

## Platform Configuration

Packages that access platform capabilities require the
corresponding Android and iOS configuration.

Camera, photo selection, secure storage, local file access
and PDF rendering should be tested on the target platform.
