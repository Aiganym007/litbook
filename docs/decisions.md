# Architecture Decisions

The following decisions describe the architecture of LitBook.
Feature owners should confirm their individual decision ownership
before final submission.

| ID | Decision | Reason | Rejected alternative | Owner |
|---|---|---|---|---|
| D01 | Feature-first folder structure | Separates responsibilities and makes navigation easier | One folder for all application screens | Tanzilya |
| D02 | Repository interfaces | Separates data access from presentation and state | Direct HTTP calls from widgets | Tanzilya |
| D03 | Shared ApiClient | Centralizes networking and error handling | Separate networking logic in every screen | Tanzilya |
| D04 | ChangeNotifier and Provider | Provides simple and testable state management | Global mutable application state | Team |
| D05 | Immutable data models | Makes updates predictable | Changing model fields directly | Team |
| D06 | Request identifiers | Prevents outdated search responses from replacing new results | Applying every response immediately | Tanzilya |
| D07 | Local catalogue cache | Allows access to previously retrieved catalogue data | Network-only catalogue | Tanzilya |
| D08 | Secure storage | Protects local session and credential data | Storing credentials in ordinary preferences | Confirm owner |
| D09 | Separate personal libraries | Prevents mixing library records between users | One shared personal library | Confirm owner |
| D10 | SharedPreferences for settings | Preserves lightweight user preferences | Remote storage for all settings | Aiganym |
| D11 | Application Documents for books | Makes imported and downloaded documents available offline | Repeatedly accessing remote book files | Tanzilya |
| D12 | Local Gutenberg metadata | Removes dependence on unreliable catalogue search requests | Gutendex-only catalogue search | Tanzilya |
| D13 | Dynamic EPUB pagination | Adapts pages to the screen and reading font size | Fixed number of characters per page | Tanzilya |
| D14 | Character-based EPUB position | Preserves the reading location after font changes | Saving only a screen page number | Tanzilya |
| D15 | Account-specific reader storage | Separates local files, bookmarks and reading metadata | One shared reader storage directory | Tanzilya |

## Known Trade-offs

- The bundled Gutenberg catalogue increases application size.
- Catalogue updates require a new metadata snapshot.
- EPUB pagination requires additional text layout calculations.
- MockAPI is suitable for educational CRUD demonstrations,
  but not production authentication.
- Imported books remain local to the device.
- Download availability depends on external servers.
