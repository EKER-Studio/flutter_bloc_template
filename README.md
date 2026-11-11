# 🚀 Flutter Local-First Blueprint — BLoC + GetIt + Injectable + Isar Clean Architecture (v1.5.0)

[![Release](https://img.shields.io/badge/Release-v1.5.0-blue.svg)](CHANGELOG.md)
[![Flutter](https://img.shields.io/badge/Flutter-3.50+-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.14+-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![State](https://img.shields.io/badge/State-BLoC_9.x-0553B1)](https://bloclibrary.dev)
[![Database](https://img.shields.io/badge/Database-Isar_Community-00B4D8)](https://isar-community.dev)
[![Routing](https://img.shields.io/badge/Routing-GoRouter-teal)](https://pub.dev/packages/go_router)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

A production-grade reference architecture and starter blueprint for Flutter applications, engineered for offline resilience, predictable state boundaries, and lean scalability.

> **Note:** While distributed as an advanced starter boilerplate to remain easily discoverable for developers, this repository is fully documented and structured as a comprehensive Reference Architecture.

## 🎯 Philosophy: Why This Blueprint Exists

Most Flutter boilerplates suffer from "kitchen-sink syndrome" — they inject dozens of third-party packages "just in case," forcing your project into unnecessary architectural debt from day one.

This Blueprint is built on a different conviction: **maximal architectural control through deliberate minimalism.** It is tailored specifically for **Local-First** applications to achieve:
- **Reduced Infrastructure Dependency**: Designed to minimize reliance on backend infrastructure and optimize client-side resources.
- **Offline-First Predictability**: Complete data reliability even in complete network dead-zones.
- **High Testability**: A codebase where business logic is entirely decoupled from the UI, enabling predictable visual and unit regression testing.
- **Lean Engineering**: Leveraging native language features instead of relying on heavy code-generation wrappers wherever possible.

## ✨ Key Features

This application serves as a full-fledged testing ground for the implemented patterns. It includes:
- **Full CRUD** for tasks (Todo).
- **Todo List**: A reactive list with checkboxes and Swipe-to-delete functionality.
- **Todo Detail Screen**: A standalone view routed declaratively via GoRouter (`/todos/:id`) using named `AppRoute` definitions, reactively synced with `TodoBloc` and supporting instant completion toggling and deletion with automatic route pop.
- **Settings Module**: Global configuration (`ThemeMode` and notifications) backed by an Isar database singleton collection (`id=0`), reactively bound to the root `MaterialApp` via BLoCs, plus in-app Open Source Licenses and Privacy Policy screens.
- **Declarative Routing & Localized Errors**: `createAppRouter()` builds named nested routes (`/`, `/todos/:id`, `/settings`, `/settings/licenses`, `/settings/privacy-policy`) with a localized `pageNotFound` error screen.
- **Core Resilience & Security**: On-device rotating crash log (`crash_log.txt`, 1 MB) with file-path redaction, `FieldCipher` with HKDF-SHA256 key separation and constant-time MAC verification, `CancellationToken`, testable `PlatformDetector`, Isar auto-compaction with corrupted-database backup/recovery, and an Isar schema-evolution guard test.
- **Architecture & Quality Gates**: `scripts/check_boundaries.sh` enforces Clean Architecture layer/feature import direction and semantic color tokens; `scripts/coverage.sh` enforces an 85% filtered line coverage floor while excluding generated files.
- **Testability**: A comprehensive suite of unit tests (BLoC), widget tests, router tests, core utility tests, schema evolution tests, and golden tests.
- **Visual Regression (Screenshot Testing)**: Implementation of Golden Tests to ensure pixel-perfect stability across the app UI.

## 🛠 Tech Stack

- **Framework**: [Flutter 3.50+](https://flutter.dev/) with `material_ui` / `cupertino_ui` widget packages
- **State Management**: [BLoC](https://bloclibrary.dev/) & [HydratedBloc](https://pub.dev/packages/hydrated_bloc) (persisting UI preferences)
- **Routing**: [GoRouter](https://pub.dev/packages/go_router) (declarative routing)
- **Dependency Injection & Service Locator**: [GetIt](https://pub.dev/packages/get_it) & [Injectable](https://pub.dev/packages/injectable) (powered by `build_runner` code generation)
- **Database**: [Isar Community](https://pub.dev/packages/isar_community) (type-safe, reactive streams)
- **Architecture**: Clean Architecture (Feature-First) with pure Domain Use Cases
- **Testing**: `flutter_test`, `mocktail`, `bloc_test`, Golden screenshot tests
- **Internationalization**: Flutter `gen-l10n` (`.arb` based with EN and PL support)

## 📐 Design Principles

- **Feature-First Organization**: Keeps the codebase modular and self-contained as the application grows.
- **Pure Domain with Use Cases**: Explicit use case classes isolate single business actions and make BLoCs lean and unit-testable.
- **Local-First by Default**: The local database dictates the application state, ensuring 100% offline resilience.
- **Dependency Inversion**: Strict compilation boundaries where Data and Presentation layers depend on the pure Domain core.
- **Single Source of Truth**: UI components subscribe directly to reactive database streams via targeted identifiers.
- **Minimal Dependencies**: Leveraging native Dart 3+ features (Records, Pattern Matching, sealed classes) to minimize reliance on third-party macro layers.
- **Synchronous Mappers**: Complete isolation between database schemas and domain logic via stateless transformers.
- **Test-Driven Predictability**: Built to support deterministic unit, widget, and visual regression (Golden) testing.

---
## 🎯 Target Audience: When to Use This Blueprint

This blueprint is highly opinionated and tailored for specific architectural requirements.

| ✅ Ideal For | ❌ Not Designed For |
| :--- | :--- |
| • Offline-first & Local-First applications | • Backend-heavy dashboards with minimal local state |
| • Productivity, utility, and personal knowledge tools | • API-first applications that serve as thin clients |
| • Apps requiring instant persistence & reactive local UI streams | • Real-time collaborative multi-user document editors |
| • High-fidelity MVPs designed to validate local core logic | • Enterprise systems strictly tied to microservice clients |

## 🧠 Architectural Decisions

An architect is defined by what they choose *not* to include. Below is the technical rationale behind selecting native patterns over several industry-standard packages in this blueprint:

| Package | Why it was chosen / omitted |
| :--- |:--- |
| **GoRouter** | Declarative, URL-friendly navigation configured centrally in `lib/core/router/app_router.dart`, eliminating cross-feature direct screen imports. |
| **HydratedBloc** | Automatic state serialization and hydration without requiring separate database models for simple presentation state (like theme mode). |
| **Freezed / Equatable** | Native Dart 3+ features (Records, Pattern Matching, and sealed Class Modifiers) significantly reduce the need for additional code-generation layers to achieve data immutability and deep comparison. |
| **Riverpod** | BLoC provides explicit, event-driven state management with a unidirectional data flow that is easier to reason about in complex Local-First scenarios. |
| **Isar Community** | Chosen for its native multi-platform speed, type-safe query links, and powerful watch streams, which integrate flawlessly with BLoC reactive pipelines. |

## 📂 Project Structure (Feature-First)

The project is thematically divided by features. Each feature contains three independent layers with strictly defined dependency directions (Data & Presentation -> Domain).

```text
lib/
├── main.dart                    # Entry point (HydratedStorage + DI init + runApp)
├── app.dart                     # MaterialApp.router + MultiBlocProvider + typography clamp
├── core/
│   ├── config/                  # AppConfig & AppEnvironment (APP_ENV)
│   ├── database/                # Isar database module (@module, @preResolve, recovery)
│   ├── di/                      # Dependency injection setup (GetIt + Injectable)
│   ├── errors/                  # Failure sealed hierarchy & record Result aliases
│   ├── presentation/            # Adaptive scaffold, shared screens/widgets, utilities
│   │   └── theme/               # AppTheme, AppFeedbackTheme, AppLayoutTokens
│   ├── router/                  # GoRouter setup (app_router.dart) & AppRoute enum (app_routes.dart)
│   └── utils/                   # AppLogger, AppCrashReporter, FieldCipher, CancellationToken, PlatformDetector
├── features/
│   ├── todos/
│   │   ├── domain/              # Pure Dart entities, repository interface, use cases
│   │   ├── data/                # Isar model, sync mapper, repository implementation
│   │   └── presentation/        # TodoBloc, screens, widgets
│   └── settings/
│       ├── domain/              # UserPreferences entity, repository interface, use cases
│       ├── data/                # Isar singleton model, mapper, repository implementation
│       └── presentation/        # SettingsBloc, AppThemeBloc, screens, dialogs & settings widgets
├── l10n/                        # ARB catalogs (EN/PL) + appLocalizationsDelegates
└── ...
test/
├── core/                        # Router, theme, utils, database schema guard & shared widgets
├── features/                    # BLoC, repository, mapper, use case, screen & widget tests
└── helpers/                     # Fake repositories, pump_app.dart, hydrated storage mocks
scripts/
├── before_push.sh               # Full verification pipeline
├── check_boundaries.sh          # Layer/feature boundary & color-token guard
├── coverage.sh                  # Filtered LCOV coverage gate (85%)
├── install_git_hooks.sh         # Optional local pre-commit / pre-push hooks
└── screenshots/                 # Automated store screenshot runners
```

---

## 🏗 Architectural Overview

This blueprint places maximum emphasis on Dependency Inversion and the predictability of behaviors during asynchronous I/O operations.

### Layer Separation (Class Diagram)

The lines indicate strict dependency directions. The Data and Presentation layers point towards the center (Domain), meaning database models can be swapped without affecting the business core.

```mermaid
classDiagram
    %% Presentation Layer
    namespace Presentation {
        class TodoDetailScreen
        class TodoBloc
        class SettingsBloc
    }

    %% Data Layer
    namespace Data {
        class TodoRepositoryImpl
        class UserPreferencesRepositoryImpl
        class TodoModel
        class UserPreferencesModel
        class TodoMapper
        class UserPreferencesMapper
    }

    %% Domain Layer (Center)
    namespace Domain {
        class Todo
        class UserPreferences
        class TodoRepository {
            <<interface>>
        }
        class UserPreferencesRepository {
            <<interface>>
        }
    }

    %% Dependencies UI -> Bloc -> Domain
    TodoDetailScreen --> TodoBloc : Injects (via GetIt)
    TodoBloc --> TodoRepository : Injects (via GetIt)
    TodoBloc ..> Todo : Holds state (sealed class)

    SettingsScreen --> SettingsBloc : Injects (via GetIt)
    SettingsBloc --> UserPreferencesRepository : Injects (via GetIt)
    SettingsBloc ..> UserPreferences : Holds state (sealed class)

    %% Dependencies Data -> Domain
    TodoRepositoryImpl ..|> TodoRepository : Implements
    UserPreferencesRepositoryImpl ..|> UserPreferencesRepository : Implements
    TodoMapper ..> Todo : Creates entities (toEntity)
    TodoMapper ..> TodoModel : Maps (toModel)
    UserPreferencesMapper ..> UserPreferences : Creates entities (toEntity)
    UserPreferencesMapper ..> UserPreferencesModel : Maps (toModel)
    TodoRepositoryImpl --> TodoModel : DB (Reads / Writes)
    UserPreferencesRepositoryImpl --> UserPreferencesModel : DB (Reads / Writes)
```

### Reactivity and Single Source of Truth (Sequence Diagram)

Subscribing to the repository stream via a BLoC event guarantees a **Single Source of Truth** – the database (Isar) dictates what state the UI renders. Mappers do not handle asynchronous queries; all I/O isolation logic resides entirely in the Repository's implementation.

```mermaid
sequenceDiagram
    participant UI as TodoScreen / TodoDetailScreen
    participant Bloc as TodoBloc
    participant Repo as TodoRepositoryImpl
    participant Mapper as TodoMapper
    participant DB as Isar Database

    UI->>Bloc: WatchTodos()
    activate Bloc
    Bloc->>Repo: watchAll()
    activate Repo
    Repo->>DB: watch(fireImmediately: true)
    activate DB
    DB-->>Repo: Emits: List~TodoModel~
    deactivate DB
    
    note right of Repo: map uses toEntity()
    
    Repo->>Mapper: toEntity()
    activate Mapper
    Mapper-->>Repo: Returns List~Todo~ entities
    deactivate Mapper
    
    Repo-->>Bloc: Emits List~Todo~ (Mapped Stream)
    deactivate Repo
    
    Bloc->>Bloc: emit(TodoLoadSuccess(todos))
    Bloc-->>UI: Triggers rebuild (BlocBuilder delivers state)
    deactivate Bloc
```

### 🧠 Key Architectural Concepts:

1. **I/O Isolation Pattern**: Mappers (e.g., `TodoMapper`), following best practices, remain fully **synchronous, stateless functions (extensions)**. The mapper never executes I/O operations.
2. **Single Source of Truth**: Layers exchange domain entities and identifiers. Reactive streams ensure any database mutation instantly propagates across all active screens.
3. **Constructor Injection & Resource Deallocation**: BLoCs receive their repository dependencies via constructor injection (managed by GetIt/Injectable). BLoC lifecycle hooks ensure stream subscriptions are cleanly cancelled on `close()`.

---

## 🚀 Setup and Development

The `injectable` library works alongside `isar_community_generator` under a shared `build_runner` pipeline.

```bash
# Install dependencies
flutter pub get

# Generate localization classes from ARB catalogs
flutter gen-l10n

# Generate files (.g.dart for Injectable DI graph, Isar schemas)
dart run build_runner build --delete-conflicting-outputs

# Run on the selected device
flutter run

# Generate App Icons
dart run flutter_launcher_icons

# Generate Native Splash Screen
dart run flutter_native_splash:create

# Optional: install local pre-commit / pre-push hooks
bash scripts/install_git_hooks.sh
```

## 🧪 Verification

All core concepts are covered by unit, widget, router, schema-evolution, and golden tests that verify asynchronous behavior, BLoC lifecycle, and navigation.

```bash
# Linter (code analysis)
flutter analyze

# Architecture boundaries & raw-color-token guard
bash scripts/check_boundaries.sh

# Tests with coverage and 85% filtered coverage gate
bash scripts/coverage.sh

# Golden regression tests (macOS only)
flutter test --tags=golden

# Full pre-push pipeline: pub get, gen-l10n, build_runner, format,
# analyze, boundary check, coverage gate, golden tests, debug APK
bash scripts/before_push.sh
```

- **BLoC Tests (Unit)**: Validate loading / success / failure states, intercept event handling, confirm stream subscription cancellation, and verify direct reactive I/O operations. Powered by `bloc_test` and `mocktail`.
- **Widget Tests (UI)**: Dedicated, simulated resources using `async*` events are injected into the widgets to faithfully replicate the database's delay cycle (fixing potential `pumpAndSettle` pitfalls). Shared helpers live in `test/helpers/pump_app.dart`.
- **Router & Core Tests**: Cover `AppRoute` definitions, named navigation, the localized 404 screen, theme tokens, snackbars, crash-log path redaction, HKDF-based `FieldCipher`, and the frozen Isar schema IDs.
- **Coverage Gate**: `scripts/coverage.sh` filters generated `*.g.dart` and `app_localizations*.dart` files from LCOV and fails when filtered line coverage drops below `COVERAGE_MIN` (default `85%`).
- **CI**: GitHub Actions runs the same formatting, analysis, boundary, coverage, and debug APK build gates; Dependabot keeps pub, GitHub Actions, and Gradle dependencies up to date.

## 📋 New Project Setup & Renaming Checklist

When using this template for a new application:

1. **Rename the package**:
   - `pubspec.yaml`: update `name:` and `description:`
   - Search & replace `flutter_bloc_boilerplate` imports across `lib/` and `test/`
   - Update the `package:flutter_bloc_boilerplate/` prefix in `scripts/check_boundaries.sh`
2. **Configure Application IDs**:
   - Android (`android/app/build.gradle.kts`): update `namespace` and `applicationId`
   - iOS (`ios/Runner.xcodeproj/project.pbxproj`): update `PRODUCT_BUNDLE_IDENTIFIER` for Release, Debug, Profile
   - App display name: `ios/Runner/Info.plist` (`CFBundleDisplayName`) & `android/app/src/main/AndroidManifest.xml`
3. **Regenerate Assets & DI**:
   ```bash
   flutter pub get
   flutter gen-l10n
   dart run build_runner build --delete-conflicting-outputs
   dart run flutter_launcher_icons
   dart run flutter_native_splash:create
   ```
4. **Verify**:
   ```bash
   ./scripts/before_push.sh
   ```

## 🏗️ Feature Scaffold Guide: Adding a New Feature

Follow this canonical 5-step workflow to implement any new feature while preserving architectural purity:

### 1. Domain Layer (`lib/features/<feature>/domain/`)
*Pure Dart — Zero Flutter or third-party persistence dependencies.*
- **Entity**: Define immutable data models (e.g. `lib/features/<feature>/domain/entities/item.dart`).
- **Repository Interface**: Define the abstract contract using Dart Streams and Records for errors:
  ```dart
  abstract interface class ItemRepository {
    Stream<List<Item>> watchAll();
    Future<(bool success, Failure? failure)> add(Item item);
  }
  ```
- **Use Cases**: Create single-responsibility use cases with `@injectable` or pass repository via constructor.

### 2. Data Layer (`lib/features/<feature>/data/`)
*Database schemas, mappers, and repository implementations.*
- **Isar Model**: Create `@collection` class with type-safe schema (`models/item_model.dart`).
- **Stateless Mapper**: Extension methods converting `ItemModel` <-> `Item` without side-effects (`mappers/item_mapper.dart`).
- **Repository Impl**: Implement the domain repository interface and annotate with `@LazySingleton(as: ItemRepository)`:
  ```dart
  @LazySingleton(as: ItemRepository)
  class ItemRepositoryImpl implements ItemRepository { ... }
  ```

### 3. Presentation Layer (`lib/features/<feature>/presentation/`)
*BLoC state management and UI widgets.*
- **State & Events**: Sealed classes defining explicit lifecycle states (`Initial`, `InProgress`, `Success`, `Failure`).
- **BLoC**: Annotate with `@injectable` (instantiated as factory per screen lifecycle). Store stream subscriptions and cleanly cancel them in `close()`.
- **UI Screen & Widgets**: Pure presentation widgets listening to states via `BlocBuilder` / `BlocConsumer`.

### 4. Routing & Dependency Injection
- Add the route constant to `AppRoute` in `lib/core/router/app_routes.dart` and register the nested `GoRoute` in `lib/core/router/app_router.dart`.
- Navigate using `context.goNamed` / `context.pushNamed` with `AppRoute.<name>.name`.
- Provide the BLoC to the route using `BlocProvider(create: (_) => GetIt.instance<ItemBloc>()..add(const WatchItems()))`.

### 5. Regenerate & Verify
```bash
# Regenerate Injectable DI graph and Isar schemas:
dart run build_runner build --delete-conflicting-outputs

# Verify formatting, static analysis, and test suite:
./scripts/before_push.sh
```

## 🗺️ Roadmap

- [x] BLoC state management with `flutter_bloc`
- [x] GetIt & Injectable compile-time dependency injection
- [x] Isar Community database integration with reactive streams
- [x] Strict I/O Isolation Pattern via Synchronous Mappers
- [x] Comprehensive Test Suite (Unit, Widget, Router, Schema & Golden Tests)
- [x] Production-ready GitHub Actions CI/CD Pipeline
- [x] Multi-language Localization (intl & l10n architectural blueprint)
- [x] Architecture Boundary Check, Filtered Coverage Gate & Dependabot Maintenance
- [x] Core Resilience Primitives (Crash-Log Path Redaction, HKDF Key Separation, Isar Schema Guard)
- [ ] Reference Network Sync Module (Edge-to-Cloud sync draft)
- [ ] CLI Feature Template Generator for faster scaffolding

## 📝 Changelog

See [CHANGELOG.md](CHANGELOG.md) for release history. Current version: **v1.5.0** — [Release notes](CHANGELOG.md#150---2026-12-16).
