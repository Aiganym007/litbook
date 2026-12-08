# Practice 15 — Interview Preparation

**Student:** Aiganym Marat

**University:** Kazakh-British Technical University

**Course:** Mobile Development

**Project:** LitBook

**Repository:** https://github.com/t-kayerzhan/litbook

---

# Level 3 — Twenty Questions in Three Sentences

Each answer follows three steps: definition, project example, and deeper technical explanation.

## Question 1. What is Flutter?

Flutter is a cross-platform framework for developing applications from a single codebase using Dart.

In LitBook, Flutter is used to build application screens, including `catalogue_screen.dart` and `login_screen.dart`.

Flutter uses its own rendering system to provide a consistent user interface across supported platforms.

## Question 2. What is Dart?

Dart is a programming language designed for building applications with features such as null safety and asynchronous programming.

In LitBook, Dart is used in application models, repositories, screens, and files such as `api_client.dart`.

Dart supports just-in-time compilation during development and ahead-of-time compilation for supported native release builds.

## Question 3. What is a Widget?

A widget is an immutable description of a part of the Flutter user interface.

In LitBook, widgets are used in `catalogue_screen.dart` to display books, navigation elements, and application states.

Flutter rebuilds widget descriptions when necessary while preserving the associated element and state objects where possible.

## Question 4. What is the difference between StatelessWidget and StatefulWidget?

A StatelessWidget does not manage mutable local state, while a StatefulWidget has an associated State object that can change during its lifecycle.

In LitBook, `login_screen.dart` provides an example of a screen that needs to manage user interaction and form-related state.

A StatefulWidget itself remains immutable, while mutable values are stored inside its State object.

## Question 5. What is setState?

The setState method notifies Flutter that the internal state of a StatefulWidget has changed.

In LitBook, local screen interactions such as search and filtering in `catalogue_screen.dart` are examples of state that can be managed with setState.

Calling setState schedules a rebuild of the associated widget subtree rather than immediately rebuilding the entire application.

## Question 6. What is the Flutter widget lifecycle?

The widget lifecycle describes how a State object is initialized, updated, rebuilt, and removed.

In LitBook, `login_screen.dart` is a relevant example for examining the lifecycle of form-related resources.

Resources such as TextEditingController and subscriptions should be released in dispose to prevent resource leaks.

## Question 7. What are Future and async/await?

A Future represents the result of an asynchronous operation that may complete successfully or with an error.

In LitBook, `api_client.dart` uses asynchronous operations to communicate with the REST API.

The await keyword suspends the current asynchronous function without blocking the entire application while the operation completes.

## Question 8. What is Provider?

Provider is a Flutter package used to expose objects and shared state to widgets in the widget tree.

In LitBook, `auth_gate.dart` and `profile_notifier.dart` are relevant examples of authentication and profile state management.

Provider supports dependency injection and allows widgets to subscribe to state changes without manually passing dependencies through every screen.

## Question 9. What is ChangeNotifier?

ChangeNotifier is a Flutter class that allows registered listeners to receive notifications when an object's state changes.

In LitBook, `profile_notifier.dart` manages profile-related state and provides a separation between application logic and the user interface.

Calling notifyListeners informs registered listeners that the state may have changed, allowing dependent widgets to rebuild.

## Question 10. What is the difference between watch, read, and select?

The watch method subscribes to provider changes, read accesses a provider without subscribing, and select subscribes to a specific selected value.

In LitBook, `auth_gate.dart` and `login_screen.dart` are relevant places to examine how authentication state is accessed by widgets.

Using select can reduce unnecessary rebuilds, while read is appropriate for event handlers that only need to call a model method.

## Question 11. What is a REST API?

A REST API provides an interface for communication between a client and a server using resources and standard HTTP methods.

In LitBook, `api_client.dart` is responsible for communication between the Flutter application and external API services.

REST communication commonly uses HTTP methods such as GET, POST, PUT, PATCH, and DELETE to perform resource operations.

## Question 12. What is the Repository Pattern?

The Repository Pattern separates application logic from the implementation details of data access.

In LitBook, `auth_repository.dart` defines authentication-related data operations, while `fake_auth_repository.dart` provides an alternative implementation.

Repository abstractions make it possible to replace real data sources with fake implementations during automated testing.

## Question 13. What is JSON serialization and deserialization?

JSON serialization converts application objects into JSON-compatible data, while deserialization converts JSON data into application objects.

In LitBook, `user.dart` represents user data that can be mapped between application models and external data sources.

Explicit model conversion helps detect invalid or missing values instead of allowing unstructured dynamic data to spread throughout the application.

## Question 14. Why can JSON numbers cause int and double conversion errors?

JSON numbers can be decoded into either int or double values in Dart, depending on their representation.

In LitBook, `api_client.dart` receives API responses, so numeric fields in models created from these responses must be converted carefully.

Using a num value followed by toDouble or an appropriate integer conversion is safer than assuming that every numeric JSON value already has the required Dart type.

## Question 15. What is dependency injection?

Dependency injection is a technique in which an object receives its dependencies from outside instead of creating them internally.

In LitBook, `api_client.dart` receives dependencies such as an HTTP client and secure storage abstraction.

Constructor injection reduces coupling and makes it easier to replace real dependencies with controlled test implementations.

## Question 16. How does error handling work in Flutter?

Error handling allows an application to respond to failures without unexpectedly terminating its normal workflow.

In LitBook, `api_client.dart` handles API-related failures, while the reusable ErrorView widget provides user-facing error feedback.

Separating technical exceptions from user-facing messages allows the application to provide consistent feedback and appropriate recovery actions.

## Question 17. What is Flutter Secure Storage?

Flutter Secure Storage is a package that stores sensitive application values using platform-specific secure storage mechanisms.

In LitBook, `secure_store.dart` wraps FlutterSecureStorage and manages the authentication token.

Sensitive authentication tokens should not be stored as ordinary preferences because secure storage provides stronger protection for sensitive values.

## Question 18. What is offline caching?

Offline caching stores previously retrieved data locally so that some application functionality remains available without an internet connection.

In LitBook, `catalogue_screen.dart` displays catalogue content and provides an offline indicator when appropriate.

A caching strategy should distinguish between fresh and previously stored data so users understand whether the displayed information is up to date.

## Question 19. What is the difference between unit, widget, and integration tests?

Unit tests verify isolated logic, widget tests verify Flutter user interface behavior, and integration tests verify larger application workflows.

In LitBook, `fake_auth_repository.dart` provides controlled authentication behavior that can support automated testing without a real server.

Using fake dependencies makes tests more predictable because their results do not depend on external network availability.

## Question 20. What is the difference between debug and release builds?

A debug build is optimized for development and debugging, while a release build is optimized for application