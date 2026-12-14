# Pecunia

Офлайн-приложение для учёта личных финансов на Flutter (Android).

## Требования

- Flutter **3.50+** / Dart **3.14+**
- Android SDK / JDK 21 (для release CI)

## Быстрый старт

```bash
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
flutter run
```

## Структура

```
lib/
  data/sql/     # SQLite + SQLCipher, миграции
  models/       # Wallet, Transaction, …
  providers/    # Riverpod
  screen/       # Экраны
  widgets/      # Общие виджеты
  l10n/         # Локализации (en, ru, uk, es, fr, pl)
```

## Безопасность данных

- Локальная БД шифруется SQLCipher. При обновлении со старой версии plaintext `pecunia.db` один раз мигрирует в зашифрованный вид (с откатом при ошибке).
- Экспорт бэкапа: зашифрованный контейнер `.pecunia` (на устройстве с тем же ключом) либо обычный `.db` в тестах. Старые plaintext `.db` бэкапы по-прежнему восстанавливаются.
- Восстановление бэкапа требует подтверждения и заменяет текущие данные.
- Опциональная блокировка приложения (PIN / биометрия).
- Android `allowBackup=false`.

## Версия

- `versionName` / display: `pubspec.yaml` → `version: X.Y.Z+build`
- `AppConstants.appVersion` должен совпадать с `X.Y.Z` (проверяет `sh_flutter_build_aab.sh`)
- Профиль показывает версию через `package_info_plus`

## Релиз Android

См. [docs/RELEASE_ANDROID.md](docs/RELEASE_ANDROID.md).

Релиз запускается **вручную** (`workflow_dispatch`). Для трека `production` нужен GitHub Environment `play-production`.
