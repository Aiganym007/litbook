# Practice 15 — Interview Day

**Student:** Aiganym Marat

**University:** Kazakh-British Technical University

**Course:** Mobile Development

**Project:** LitBook

**Practice:** 15

---

## Level 1 — Ninety Seconds on GitHub

### My GitHub Profile: 90-Second Review

**GitHub:** https://github.com/Aiganym007

**Target review duration:** 90 seconds

**Draft review observations:**

- **What I noticed first:** The main project I wanted to present was LitBook, a Flutter digital library application developed during the semester. It demonstrates how we worked as a team, divided responsibilities, and combined different features into one mobile application.

- **What was easy to understand:** The purpose of the application and its main functionality were easy to explain. The project structure separates features, API communication, state management, storage, and automated tests.

- **What was missing or unclear:** The repository needed a clearer presentation of the application architecture, individual team contributions, screenshots, testing results, and installation instructions for new users.

- **Contribution history observations:** Our development process included separate feature branches and commits for different parts of the application. My work involved authentication, account management, state management, API integration, and testing. The personal contribution graph should also be checked to see how clearly it represents my participation throughout the semester.

- **Improvements made and planned:** I focused on improving the project presentation, preparing clearer documentation, organizing the README, checking the Git history, and preparing the repository for a technical interview.

### My Contribution to LitBook

During the development of LitBook, I worked with different parts of the Flutter application and gained practical experience in mobile application development.

My main areas of work and learning included:

- Authentication and user account functionality.
- User models and authentication repositories.
- Authentication state and session management.
- Login screen implementation.
- Provider and ChangeNotifier state management.
- Profile state management.
- REST API communication.
- Secure authentication token storage.
- Error handling and reusable UI components.
- Automated testing and debugging.
- Git branches and team collaboration.

This project helped me understand how different application components communicate with each other and how to organize a Flutter application using a feature-based architecture.

### Classmate's GitHub Profile

**Classmate:** Tanzilya

**GitHub:** https://github.com/t-kayerzhan

**Target review duration:** 90 seconds

**Prepared three-sentence feedback — to confirm after the review:**

I would like to understand how Tanzilya organized her Flutter project and which features she implemented independently. Clear documentation, screenshots, and meaningful commits would help me understand her technical experience more quickly. My first interview question would be how she implemented state management and handled application errors.

### Repository Verification

| Requirement | Result                                                          |
|---|-----------------------------------------------------------------|
| Descriptive repository name | LitBook                                                         |
| Repository description | Flutter digital library application                             |
| Repository topics | flutter, dart, provider — to be confirmed                       |
| Repository visibility | Public — to be confirmed                                        |
| Project structure | Feature-based architecture                                      |
| README documentation | Updated draft prepared                                          |
| README screenshots | Catalogue and offline/error screenshots to be added             |
| Automated tests | 83 tests passed during the previous project verification        |
| Current test count | To be confirmed by running flutter test 00:19 +202: All tests passed! | 
| Git history security check | Completed with one historical build artifact finding            |
| Release version | verified                                                        |
| ARM64 APK | verified                                                        |
| Team collaboration | Feature branches and Git commits                                |

### Git History and Security Verification

The Git history and currently tracked files were inspected using the following commands:

```bash
git log --all --diff-filter=A --name-only --pretty=format:
```

```powershell
git log --all --diff-filter=A --name-only --pretty=format: | Select-String -Pattern '(^|/)build/|key\.properties$|\.jks$|\.keystore$'
```

```powershell
git ls-files | Select-String -Pattern '(^|/)build/|key\.properties$|\.jks$|\.keystore$'
```

**Results:**

- No `key.properties` files were detected by the checks.
- No `.jks` files were detected.
- No `.keystore` files were detected.
- No matching build artifacts are currently tracked.
- One generated Gradle report was identified in the Git history:

`android/build/reports/problems/problems-report.html`

This file is an automatically generated Android build report, not an Android signing key.

**Decision:** The shared Git history will be preserved because rewriting it could affect other team members.

**Conclusion:** The signing-file checks passed. One minor historical repository hygiene issue was identified, but no matching build artifacts or signing files are currently tracked.

---

## Level 2 — The Project Paragraph

### CV Preparation

The CV presents my education, technical skills, and practical experience as a junior Flutter developer.

I selected LitBook as my main project because it demonstrates mobile application development, REST API integration, state management, authentication, local storage, testing, and teamwork.

The skills are divided into two categories: technologies that I can explain using my project code and technologies that I am still learning.

### Project Paragraph

**LitBook — Flutter Mobile Application**

LitBook is a digital library application with REST API integration, Provider state management, authentication, secure token storage, personal library management, and EPUB/PDF reading. The application follows a feature-based architecture and uses repository abstractions and automated tests.

Repository: https://github.com/t-kayerzhan/litbook

### Skills — Keep

- Flutter and Dart
- Provider and ChangeNotifier
- REST API and HTTP requests
- JSON models
- Authentication and session management
- Secure storage
- Unit testing
- Git and GitHub

### Skills — Learning

- Advanced Flutter architecture
- CI/CD
- Advanced widget and integration testing
- Application performance optimization
- Advanced Android release management

### CV Feedback

**Question:** What would you ask me first during an interview?

**Reviewer 1 — Person with developer hiring experience**

Prepared example of possible feedback:

How did you implement authentication and state management in LitBook, and how did you test these features?

Actual feedback: Pending.

**Reviewer 2 — Non-technical person**

Prepared example of possible feedback:

What problem does LitBook solve, and which part of the application did you develop yourself?

Actual feedback: Pending.

### CV Reflection

Preparing my CV helped me understand that every technical skill should be supported by practical experience. I should be able to explain the technologies listed in my CV and demonstrate where they are used in my project.

CV location: `docs/cv.pdf`

---

## Level 3 — Twenty Questions in Three Sentences

### Interview Preparation

The interview preparation focuses on the main Flutter and Dart concepts studied during the semester.

Each answer follows a three-sentence structure:

1. A short definition.
2. An example from my project.
3. A deeper technical explanation.

The answers are documented in `INTERVIEW.md`.

### Pair Practice

- Number of interview questions: 20.
- Target number of practice rounds: 10 per student.
- Target answer duration: Under 40 seconds.
- Practice partner: Tanzilya, if available.

### Questions Selected for Additional Practice

- Provider and ChangeNotifier.
- The difference between watch, read, and select.
- JSON number conversion between int and double.
- Asynchronous programming.
- Widget lifecycle.
- Repository pattern and dependency injection.

These topics require both theoretical knowledge and practical examples from the application.

Questions exceeding 40 seconds or beginning with "it depends" will be marked with a star in `INTERVIEW.md` after the rehearsal.

### Lecture Review

The prepared answers will be compared with the lecture materials to identify incorrect, incomplete, or unclear explanations.

Actual corrections: Pending.

### Voice Recording

Five selected questions for voice recording:

1. What is ChangeNotifier?
2. What is the difference between watch, read, and select?
3. Why can JSON numbers cause int and double conversion errors?
4. What is the repository pattern?
5. What is secure storage?

### Areas for Improvement

My preparation goals are:

- Give shorter and more structured explanations without unnecessary filler words.
- Provide specific examples from my project instead of explaining only theoretical definitions.

Actual observations after listening to the recordings: Pending.

---

## Level 4 — Three Live-Coding Warm-ups

### Warm-up 1 — Shared Counter

**Objective:** Create a Flutter application with a shared counter displayed on two screens.

**Implementation plan:**

- Create a ChangeNotifier model.
- Place ChangeNotifierProvider above MaterialApp.
- Create two screens.
- Display the shared counter using context.watch.
- Update the counter using context.read.
- Verify that both screens display the same value.

**Expected result:** Both screens share the same counter, and changes made on either screen are reflected on the other screen.

**Target time:** 20 minutes.

**Actual result:** Pending implementation.

**Potential difficulty:** Understanding how to provide the same ChangeNotifier instance to both screens.

**Prepared minute-eighteen statement:**

I would verify that both screens use the same model instance and then add an automated test for the counter logic.

### Warm-up 2 — Fake Repository

**Objective:** Create a Flutter application that displays four different data states using a fake repository.

**Implementation plan:**

- Create a repository interface.
- Implement a fake repository.
- Inject the repository into a ChangeNotifier model through its constructor.
- Implement loading, error, empty, and data states.
- Display all four states using one switch statement.
- Implement a Retry button.
- Keep the model independent of BuildContext and mounted.

**Expected result:** The application correctly displays loading, error, empty, and data states, and allows the user to retry after an error.

**Target time:** 20 minutes.

**Actual result:** Pending implementation.

**Potential difficulty:** Managing asynchronous operations and updating the UI correctly after each repository response.

**Prepared minute-eighteen statement:**

I would verify all four UI states and make sure the Retry button works correctly. With additional time, I would test the model's state transitions.

### Warm-up 3 — Form Validation

**Objective:** Create a Flutter form with two input fields and validation.

**Implementation plan:**

- Create a StatefulWidget.
- Create name and email controllers inside State.
- Use Form and GlobalKey<FormState>.
- Implement separate validation functions.
- Display validation error messages.
- Dispose both controllers.
- Write a unit test for the validation logic.

**Expected result:** Invalid input displays appropriate error messages, while valid input can be submitted successfully.

**Target time:** 20 minutes.

**Actual result:** Pending implementation.

**Potential difficulty:** Correctly managing the form lifecycle and separating validation logic from the UI.

**Prepared minute-eighteen statement:**

I would complete the validation rules and verify that both controllers are disposed correctly. Then I would test valid and invalid input using a unit test.

### Live-Coding Results

| Warm-up | Target time | Actual time | Result     |
|---|---|------------|------------|
| Shared Counter | 20 minutes | 10 minutes | 30 minutes |
| Fake Repository | 20 minutes | 5 minutes  | 25 minutes |
| Form Validation | 20 minutes | 8 minutes  | 28 minutes |
| Fake Repository — second attempt | 20 minutes | 20 minutes     | 40 minutes |

### Warm-up 2 — Second Attempt

The second attempt will be completed two days after the first attempt without looking at the previous implementation.

The goal is to improve my coding speed, confidence, and understanding of asynchronous state management.



### Warm-up Repository

GitHub repository link: To be added.

### Learning Objectives

These exercises will help me improve my ability to implement small Flutter features independently, explain my decisions while coding, and manage my time during technical interviews.

---

## Level 5 — Three Interview Stories

### Story 1 — A Bug I Fixed

During the development of LitBook, I encountered a Flutter SDK compatibility problem. The project required a newer Dart SDK version than the version installed on my computer.

At first, I considered whether the problem was related to the project dependencies. Checking the terminal error and the SDK requirements in `pubspec.yaml` helped identify the actual compatibility issue.

I updated Flutter and Dart to compatible versions and ran the project checks again. The automated tests passed after the environment was updated.

This experience taught me to check SDK versions, dependency requirements, and terminal error messages before changing application code.

### Story 2 — A Design Decision

One important design decision in LitBook was using Provider and ChangeNotifier for application state management.

An alternative was to manage all state using setState inside individual screens. However, this would make shared authentication and profile state more difficult to maintain across multiple screens.

Provider allows different widgets to access shared state without passing data manually through every widget.

This approach improves separation of concerns and makes application logic easier to maintain and test.

### Story 3 — What I Would Do Differently

If I started LitBook again, I would prepare the repository interfaces, fake data sources, and test cases earlier in the development process.

This would allow the team to develop screens independently without waiting for the real API to be available.

I would also define shared coding conventions and feature responsibilities at the beginning of the project.

These improvements could reduce integration problems, simplify testing, and make collaboration more efficient.

### Story Presentation

- Selected story: A Design Decision.
- Target presentation duration: Approximately 60 seconds.
- Maximum duration: 90 seconds.
- Actual presentation duration: Pending.
- Listener feedback: Pending.

---

## Final Reflection

Practice 15 focuses on preparing for a technical interview rather than developing a large new application.

While preparing my GitHub repository and CV, I understood the importance of presenting a project clearly and supporting technical skills with real examples from the source code.

Preparing interview questions helped me identify topics that require additional practice, especially state management, asynchronous programming, JSON conversion, and application architecture.

LitBook gave me practical experience in Flutter development, teamwork, Git, debugging, and testing. The live-coding exercises are an opportunity to strengthen these skills and become more confident when explaining technical decisions.

My main goal is to improve my ability to communicate clearly, solve problems independently, and demonstrate my knowledge through working code.

## Submission Links

**GitHub Profile:** https://github.com/Aiganym007

**LitBook Team Repository:** https://github.com/t-kayerzhan/litbook

**Personal LitBook Repository:** To be confirmed.

**Warm-up Repository:** To be added.

**CV:** `docs/cv.pdf`

**Interview Questions and Stories:** `INTERVIEW.md`

**Practice Notes:** `NOTES.md`