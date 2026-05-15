# Offline-First Flutter To-Do App

A production-style Flutter To-Do application built with a feature-first Clean Architecture approach.

This project demonstrates how to structure a scalable Flutter codebase with:

- Clean Architecture (Data, Domain, Presentation)
- BLoC for state management
- Hive for offline local persistence
- GetIt + Injectable for dependency injection
- GoRouter for navigation
- `flutter_local_notifications` + `timezone` for scheduled reminders

---

## Demo Scope

### Core Task Management

- Create task
- Edit task
- Delete task
- Mark task as completed / pending
- View task details

### Productivity Features

- Search tasks
- Filter tasks:
  - All
  - Pending
  - Completed
  - Due Today
  - Overdue
  - Archived
- Sort tasks:
  - Newest first
  - Oldest first
  - Due date
  - Priority
  - Alphabetical
  - Manual (preserved source order)
- Overdue indicator in list and detail UI

### Reminder Notifications

- Schedule local reminders per task
- Update reminder when task is edited
- Cancel reminder when task is deleted/completed
- Works with app in foreground/background/killed state (platform constraints still apply)
- Notification tap attempts to open related task

---

## Architecture

This app uses **feature-first Clean Architecture** to keep business logic isolated from UI and platform details.

### Layered Flow

`UI -> BLoC -> Use Case -> Repository -> Data Source (Hive)`

### Why this structure

- Easy to scale by feature
- Testable and maintainable boundaries
- Clear dependency direction (outer layers depend on inner abstractions)
- Safer refactoring as complexity grows

---

## Project Structure

```text
lib/
  core/
    constants/
    di/
      injection.dart
      injection.config.dart
    errors/
    notifications/
      notification_service.dart
    routing/
      app_router.dart
    theme/
    utils/

  features/
    tasks/
      data/
        datasources/
        models/
        repositories/
      domain/
        entities/
        repositories/
        usecases/
      presentation/
        bloc/
        pages/
        widgets/
```

---

## State Management (BLoC)

The `TaskBloc` orchestrates all task interactions and UI state transitions.

Typical events include:

- loading tasks
- creating/updating/deleting tasks
- toggling completion
- changing search query
- changing filter and sort modes

This keeps widgets thin and moves business decisions into predictable, testable state handlers.

---

## Dependency Injection

Dependency injection is managed via:

- `get_it` as service locator
- `injectable` for declarative registrations
- generated config via `build_runner`

Entry points:

- `lib/core/di/injection.dart`
- `lib/core/di/injection.config.dart` (generated)

Generate/update DI code:

```bash
fvm flutter pub run build_runner build
```

---

## Offline Persistence (Hive)

Tasks are stored locally using Hive through a dedicated local data source.

- Model mapping is handled in `TaskModel`
- Domain entity remains framework/storage-agnostic
- App works offline by design

---

## Notifications & Scheduling

Reminders are handled by `NotificationService`:

- initializes local notifications
- configures timezone
- requests required platform permissions
- schedules, updates, and cancels task reminders

Android scheduling strategy:

- exact scheduling first
- alarm clock fallback
- inexact fallback as last resort

> Note: exact reminder delivery can still be affected by OEM battery restrictions and device-level background policies.

---

## Routing

Navigation uses `GoRouter` with centralized route definitions in:

- `lib/core/routing/app_router.dart`

Current flow includes task list and task detail navigation with route data passing.

---

## UI Approach

- Material 3 styling
- modernized task form sheet
- responsive bottom-sheet behavior with keyboard
- clear empty states and status indicators
- action-focused task list cards

---

## Run Locally

### Prerequisites

- Flutter SDK managed with FVM
- Dart/Flutter toolchain matching project setup

### Commands

```bash
fvm flutter pub get
fvm flutter pub run build_runner build
fvm flutter run
```

For static analysis:

```bash
fvm flutter analyze
```

---

## Tech Stack

- Flutter
- Dart
- flutter_bloc
- hive + hive_flutter
- get_it
- injectable + injectable_generator
- go_router
- flutter_local_notifications
- timezone
- flutter_timezone

---

## Developer Focus

This repository is intentionally built to showcase:

- clean code organization at scale
- practical architecture in Flutter
- thoughtful state management patterns
- platform-aware local notification handling
- maintainable feature-first implementation practices
