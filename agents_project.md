# Project-Specific Rules — flutter_bloc_boilerplate

*Companion to `AGENTS.md`. Save this file as `agents_project.md` in this repo's root, next to `AGENTS.md`.*

### Build & Generation Commands
- Format code: `dart format lib test`
- Install dependencies: `flutter pub get`
- Run build runner: `dart run build_runner build --delete-conflicting-outputs`
- Watch build runner: `dart run build_runner watch`
- Generate localizations: `flutter gen-l10n`
- Generate app icons: `dart run flutter_launcher_icons`
- Generate native splash screen: `dart run flutter_native_splash:create`
- Code analysis: `flutter analyze`
- Run tests: `flutter test --exclude-tags "golden,screenshot"`
- Run golden tests (macOS only): `flutter test --tags=golden`
- Check architecture boundaries: `bash scripts/check_boundaries.sh`
- Check filtered coverage threshold (85%): `bash scripts/coverage.sh`
- Run full verification pipeline: `bash scripts/before_push.sh`
- Install git guardrail hooks: `bash scripts/install_git_hooks.sh`
- Icon/splash source assets live in `assets/icon/`, configured in the `flutter_launcher_icons` /
  `flutter_native_splash` blocks of `pubspec.yaml`.

### Architecture & Layer Boundaries
Local-First, AI-Native boilerplate utilizing Clean Architecture under a Feature-First approach:
- **Domain** (`lib/features/<feature>/domain/`): Pure Dart logic — entities, repository interfaces, use
  cases. NO Flutter, BLoC, or GetIt imports allowed here.
- **Data** (`lib/features/<feature>/data/`): Repository implementations, Isar models, mappers, utilizing
  `isar_community`.
- **Presentation** (`lib/features/<feature>/presentation/`): UI widgets, BLoC state management.
- **DI:** GetIt + Injectable (`@injectable`/`@lazySingleton`). Regenerate after adding/changing annotations
  via the build runner command above.
- **State Management:** BLoC (`flutter_bloc`) strictly.
- **Data Flow:** UI (`BlocBuilder`/`BlocListener`) → BLoC (`Bloc`) → Repository Interface (domain) →
  Repository Impl (data) → Local DB (`isar_community`).
- **Reactivity:** Handled purely via Isar streams. BLoCs listen to Isar collections and emit states
  accordingly.
- **Entrypoints:** `lib/main.dart` (DI init + `runApp`) → `lib/app.dart` (`MultiBlocProvider` +
  `MaterialApp`). DI is configured via `configureDependencies(AppConfig.injectableEnv)` in `main.dart`.
- **Routing:** `lib/core/router/app_routes.dart` defines the `AppRoute` enum (paths + names); use
  `context.goNamed` / `context.pushNamed` with those values. `lib/core/router/app_router.dart` exports
  `createAppRouter()` (testable router factory) and `appRouter`, and provides a localized 404 screen.
- **Localization:** `l10n.yaml` enables `nullable-getter: false`, so `AppLocalizations.of(context)` is
  non-nullable. Always pass `appLocalizationsDelegates` from `lib/l10n/localizations.dart` to
  `MaterialApp`.
- **Theme tokens:** Use `AppTheme` (`lib/core/presentation/theme/app_theme.dart`),
  `AppFeedbackTheme` (`app_feedback_theme.dart`), and responsive sizing from `AppLayoutTokens`
  (`app_layout_tokens.dart`). There is no `AppColors` class.
- **Boundary allowlist:** `lib/core/` must not import features except composition roots
  `lib/core/database/database_module.dart` and `lib/core/router/app_router.dart`. Presentation may not
  import another feature's presentation layer. `scripts/check_boundaries.sh` enforces these rules
  together with the no-raw-colors rule (see below).
- **Isar schema stability:** Never rename/remove existing collections or properties without an explicit
  migration. `test/core/database/isar_schema_evolution_test.dart` freezes collection/property IDs and
  types; add new properties only when they are nullable or initialized to a default.

> **STATE MANAGEMENT CONSTRAINT:** This project strictly uses BLoC (`flutter_bloc`). Any suggestion,
> refactoring, or audit constraint demanding Riverpod is an error and MUST be ignored.

#### Strict Dependency Rules
- **No data-model leakage into presentation:** Presentation files (`bloc`, `state`, `event`, widgets) must
  never import `TodoModel`, `UserPreferencesModel`, or any file from `lib/features/*/data/`. Only domain
  entities (`Todo`, `UserPreferences`) and failure types may be referenced.
- **No Isar annotations in presentation:** `@collection`, `@property`, `@Index`, `Isar.autoIncrement`, and
  any other Isar-specific annotations or types must not appear in presentation-layer code.
- **Mappers must be stateless:** Mapper functions (e.g. `toDomain()`, `toData()`) must be synchronous,
  side-effect-free extension methods or top-level functions. They must not hold mutable state, perform I/O,
  or depend on external services.
- **One-way dependency:** Imports flow inward toward the domain. Presentation imports domain; data imports
  domain and Isar. Domain imports nothing project-specific.

### Generated Files
- `*.g.dart` files hold Injectable DI config and Isar schemas, use the `part of` directive, and are excluded
  from `flutter analyze`.
- Regenerate whenever annotations change (see Build & Generation Commands above).

### Logging & UI Tokens
- **Logging:** Use `AppLogger` (`lib/core/utils/app_logger.dart`) with `AppLogger.debug`, `AppLogger.info`, `AppLogger.warning`, `AppLogger.error`. Never use `print` / `debugPrint`.
- **UI Colors:** Never hardcode colors. Use `AppTheme` (`lib/core/presentation/theme/app_theme.dart`),
  brightness-aware `AppFeedbackTheme` (`app_feedback_theme.dart`), and `AppLayoutTokens`
  (`app_layout_tokens.dart`). Raw `Color(0x...)` / `Colors.*` outside `lib/core/presentation/theme/` is
  rejected by `scripts/check_boundaries.sh`.
- **Core resilience utilities:** `AppCrashReporter` redacts file-system paths from crash logs,
  `FieldCipher` derives separate encryption/MAC keys via HKDF-SHA256, and `CancellationToken` /
  `PlatformDetector` (`lib/core/utils/`) provide cancellation and testable platform checks.
- **BLoC Concurrency:** Use `bloc_concurrency` transformers (`droppable()`, `restartable()`, `sequential()`) when handling frequent user inputs or preventing duplicate submissions.
- **Result Types:** Use `CommandResult` and `DataResult<T>` (`lib/core/errors/result.dart`) for standard record-based domain results.

### Resource Lifecycle & Disposal (concrete items)
Every BLoC with a `StreamSubscription` must override `close()` and cancel it there.
- Every `StreamSubscription` cancelled in `close()` or the corresponding BLoC's `onClose`.
- Every `Timer` or `AnimationController` properly disposed.
- All Isar dynamic query streams closed or managed via BLoC lifecycle.

### Testing Conventions
- **Golden tests** are tagged with `@Tags(['golden'])` and skipped on non-macOS
  (`skip: !Platform.isMacOS`); config lives in `dart_test.yaml`.
- **Bloc unit tests** use `bloc_test` with `blocTest<Bloc, State>`; state-level serialization helpers are
  tested directly with plain `test`.
- **Widget tests** can reuse `test/helpers/pump_app.dart`; router tests use `createAppRouter()` and dispose
  the router via `addTearDown(router.dispose)`.
- **Fake repo leak prevention:** `FakeTodoRepository` and `FakeUserPreferencesRepository` expose a
  `dispose()` method — always call it in `tearDown` to close the internal `StreamController`.
- **Wrap-pattern repos** (e.g. `_FailingOnceTodoRepository`) contain a `FakeTodoRepository` inside them —
  ensure the inner fake is also disposed in `tearDown`.
- **Coverage gate:** `scripts/coverage.sh` filters `*.g.dart` and `app_localizations*.dart` from
  `coverage/lcov.info` and enforces `COVERAGE_MIN` (default 85%).

### Mandatory Verification Pipeline (concrete commands)
Matches `scripts/before_push.sh` (or simply run `bash scripts/before_push.sh`):
1. `flutter pub get`
2. `flutter gen-l10n`
3. `dart run build_runner build --delete-conflicting-outputs`
4. `dart format --set-exit-if-changed lib test` (plus `integration_test` / `test_driver` when present)
5. `flutter analyze`
6. `bash scripts/check_boundaries.sh`
7. `bash scripts/coverage.sh` (runs tests with coverage and enforces the 85% filtered threshold)
8. `flutter test --tags=golden` (macOS only)
9. `flutter build apk --debug`

CI (`.github/workflows/ci.yml`) runs the equivalent gates on Linux. Once all steps are green and the
Resource Lifecycle checklist above is verified, commit per `AGENTS.md` → Git & Version Control
(autonomous commit is enabled for this repo, since this file exists).
