# Changelog

## Unreleased

### Fixed

- **[main]** Use the Rails test server origin for Chrome storage cleanup in both browser suites, update CI actions for Node 24 and retain failure screenshots for five days.

### Added

- **[main]** Added Rails language selection, a responsive header with a globe control, and checks for progress, navigation and terminology across both languages.

- **[ci]** Added GitHub Actions for pushes, pull requests and manual runs, including headless Chrome coverage for switching languages mid-quiz without losing progress.
- **[main]** First-run owner setup, local sign-in and sign-out, plus administrator and learner roles.
- **[main]** Account management, blocking and session revocation. Plans, answers, recordings and quiz history are scoped to each account.
- **[main]** Behavioral navigation with 23 questions, expandable personal originals and separate practice notes.
- **[main]** Added a project rule requiring every contributing agent to record its own changes here.

### Changed

- **[main]** Isolated both test runners from development and restricted database resets to the test SQLite path.

- **[ci]** Rewrote the English readings for lessons 00–09 and localized their Russian explanations, preserving SQL examples, execution plans and source links.
- **[practice]** Translated all 36 behavioral, code review and diagnostic cards into Russian while preserving patch code and scoring positions. Prepared English and Russian readings for lessons 19–26 with standard technical names.
- **[ui]** Localized account management, study plans, practice cards, imports and audio controls in English and Russian. Preserved private originals and prepared English and Russian readings for lessons 10–18. Reviewed all 82 Russian quiz questions and clarified scenarios, answer choices and explanations.
- **[diagnostics]** Replaced five diagnostic prompts and one mock interview with English scenarios that include constraints, evidence, and assessment criteria.
- **[review_cases]** Reworked seven English code reviews with reproducible bugs, proposed patches, constraints and acceptance criteria.
- **[quizzes]** Translated 82 technical questions, choices and explanations into English and updated the matching UI tests. Quiz IDs and answer order are preserved.

## Initial local version

- Rails course with 27 lessons, personal plans, SQLite-backed study history, optional recording and local model follow-ups.
