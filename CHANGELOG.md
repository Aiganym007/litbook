# Changelog

## Unreleased

### Added

- Local account registration and password hashing.
- Account-specific personal libraries.
- Project Gutenberg metadata catalogue.
- Free ebook search, sorting and language filters.
- EPUB downloading and offline reading.
- Dynamic EPUB screen pagination.
- Word count and estimated remaining reading time.
- Character-based reading position.
- Account-specific PDF and EPUB storage.
- Offline demonstration EPUB generation.
- Additional regression tests.

### Changed

- Improved adaptive layouts and error handling.
- Improved separation of application layers.
- Replaced the unreliable remote free-book catalogue
  with a local metadata snapshot.

### Fixed

- EPUB text style inheritance.
- Incorrect word count calculation.
- Shared local reader data between accounts.

### Known Limitations

- Educational local authentication and MockAPI backend.
- Download availability depends on external services.
- Reader and manual library progress are tracked separately.


