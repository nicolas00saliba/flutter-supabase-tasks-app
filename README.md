# Taskboard Demo

A public demonstration of a cross-platform Flutter task board (Android and web) with a Supabase-shaped data layer, an in-memory mode that runs with no credentials, and a documented concurrency bug fix.

This repository is portfolio work. It is not a client project, and the workspaces in the app are sample data.

![Task board](docs/task-board.png)

## Overview

The app opens on three fictional workspaces: Northwind Studio, Harbor & Co., and Lumen Field. Each workspace has its own projects and tasks. The board is a three-lane kanban (`To do`, `In progress`, `Done`) with priority chips, status filters, create and edit, and an offline banner.

Demo mode is the default. `DemoTaskRepository` serves the seeded board from memory, so `flutter run` and `flutter test` need no Supabase project. `SupabaseTaskRepository` talks to the multi-tenant `organizations`, `projects`, and `tasks` tables in [`supabase/schema.sql`](supabase/schema.sql) when a URL and anon key are provided.

The bug-fix write-up is [docs/CASE-STUDY-BUGFIX.md](docs/CASE-STUDY-BUGFIX.md). It covers a stale-workspace race: an in-flight list or a failed optimistic update from the previous organization must not paint over the workspace the user just selected.

## Architecture

```mermaid
flowchart LR
  subgraph client [Flutter client]
    UI[Task board]
    Controller[TaskBoardController]
    UI --> Controller
  end
  Controller --> Repo[TaskRepository]
  Repo --> Demo[DemoTaskRepository]
  Repo --> Live[SupabaseTaskRepository]
  Live --> DB[(organizations / projects / tasks)]
```

Switching workspaces bumps a generation counter. A response is applied only when that generation and the organization id are still current.

```mermaid
sequenceDiagram
  participant UI
  participant Controller
  participant Repo
  UI->>Controller: refresh Northwind
  Controller->>Repo: listTasks(Northwind)
  UI->>Controller: switch to Harbor
  Controller->>Controller: generation++ and clear board
  Controller->>Repo: listTasks(Harbor)
  Repo-->>Controller: Harbor tasks
  Repo-->>Controller: Northwind tasks (late)
  Controller->>Controller: drop the late Northwind payload
```

## Screenshots

The board, with sample tasks across all three lanes:

![Task board with priority chips and workspace header](docs/task-board.png)

The workspace switcher. Selecting another organization drops the previous board immediately:

![Organization switcher over the task board](docs/org-switcher.png)

## Quickstart

Requirements: Flutter stable (this project was built with 3.50 / Dart 3.14) and Chrome for the web target. Android Studio or a device is enough for the Android target.

```bash
flutter pub get
flutter run -d chrome
```

```bash
flutter run -d android
```

That is demo mode. The header says "SAMPLE DATA", and the offline pill simulates a dropped connection. No account and no `.env` file are required.

### Supabase mode

1. Create a throwaway Supabase project and enable email sign-in.
2. Run [`supabase/schema.sql`](supabase/schema.sql) in the SQL editor.
3. Create a user, then insert an organization, a membership row for that user's id, a project, and a task. The bottom of the schema file has a commented seed. Do not commit real ids or keys.
4. Copy the example env file and fill in the project URL and the public anon (publishable) key:

```bash
cp .env.example .env
flutter run -d chrome --dart-define-from-file=.env
```

The app reads `SUPABASE_URL` and `SUPABASE_ANON_KEY`. When both are set it initializes Supabase and shows a sign-in screen. The anon key is the public client key. Do not put a service-role key in `.env`. `.env` is gitignored.

## Bug-fix case study

[Stale workspace after an organization switch](docs/CASE-STUDY-BUGFIX.md) records the reproduction, the root cause, the generation guard in `TaskBoardController`, and the before/after behavior.

The regression group is `organization switch races` in `test/task_board_controller_test.dart`. Those tests fail if the guard is removed, because a held repository call is released only after the switch.

```bash
flutter test test/task_board_controller_test.dart
```

## Tests and CI

```bash
flutter analyze
flutter test
flutter build web --release
```

[`.github/workflows/ci.yml`](.github/workflows/ci.yml) runs those three commands on Ubuntu with Flutter stable. The web build uses demo mode, so CI does not need secrets.

## Project layout

```text
lib/
  core/            config, theme, formatting
  domain/          models and TaskRepository
  data/demo/       seeded in-memory repository
  data/supabase/   live repository and row parsing
  features/board/  controller, kanban, dialogs
  features/auth/   sign-in used only in Supabase mode
test/              unit tests, widget tests, race regression
supabase/schema.sql
docs/              case study and screenshots
```

## Fonts

Syne and Outfit are bundled under `assets/fonts/` and used under the [SIL Open Font License](assets/fonts/OFL-Syne.txt). See also `assets/fonts/OFL-Outfit.txt`.

## License

[MIT](LICENSE).
