# Памятка по автоматическому релизу Android в Google Play

Релиз настроен через GitHub Actions: [`.github/workflows/release-android.yml`](../.github/workflows/release-android.yml).

Проверки на PR: [`.github/workflows/ci.yml`](../.github/workflows/ci.yml) (`flutter analyze`, `flutter test`).

## Как запускается релиз

- **Только вручную:** GitHub → **Actions → Release Android to Google Play → Run workflow**.
- Выберите трек: `internal`, `alpha`, `beta` или `production`.
- Трек `production` использует Environment `play-production` (настройте required reviewers в GitHub).
- Остальные треки используют Environment `play-nonprod`.

Автопубликация при push в `main` отключена.

## Версия и `versionCode`

- **`versionName` (например, `2.2.0`):** должна совпадать в двух местах:
  1. `pubspec.yaml` (строка `version: 2.2.0+38`)
  2. `lib/util/app_constants.dart` (`AppConstants.appVersion`)
  Скрипт `sh_flutter_build_aab.sh` проверяет это перед сборкой и остановит CI, если версии расходятся.
- **`versionCode`:** CI считает как `100 + github.run_number` и передаёт в `flutter build appbundle --build-number=...`.

## Описание версии («Что нового»)

1. **Вручную:** файлы в `docs/distribution/whatsnew/whatsnew-*` (лимит Play — 500 символов).
2. **Автоматически:** текст последнего коммита (до 500 символов) в `whatsnew-en-US` и `whatsnew-ru-RU`.

## Секреты GitHub Actions

В **Settings → Secrets and variables → Actions**:

- `KEYSTORE_BASE64` — base64 от `android/keystore.jks`
- `KEY_PROPERTIES` — содержимое `android/key.properties`
- `PLAY_SERVICE_ACCOUNT_JSON` — JSON ключ Service Account для Play Developer API

После сборки signing-файлы удаляются шагом cleanup.

## Полезные детали

- Перед AAB: `flutter analyze --fatal-infos` и `flutter test`.
- Debug-символы: артефакт `android-symbols`.
- Обновление секретов:

```bash
base64 -i android/keystore.jks | gh secret set KEYSTORE_BASE64
gh secret set KEY_PROPERTIES < android/key.properties
```
