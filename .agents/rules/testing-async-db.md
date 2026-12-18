---
description: Deterministic waiting in Flutter widget tests that trigger async SQLite operations
globs:
  - "test/**/*.dart"
---

# Async SQLite Operations in Widget Tests

- **Never rely on a fixed delay** (such as `flushDb` / `Future.delayed(120ms)`) after UI actions (`tap`, `enterText`, `onSubmitted`, `Dismissible` swipe, checkout, undo) that trigger asynchronous SQLite reads/writes or Riverpod notifier updates.
- Fixed delays pass locally on fast macOS machines and **flake on slower Linux CI runners** (`ubuntu-latest` in GitHub Actions).
- **Always use a deterministic `waitUntil(tester, () => ...)` helper** that polls the Riverpod provider state (or expected widget/DB state) in short `runAsync` + `pumpAndSettle()` iterations until the condition is true (with a generous timeout like 5s).
