# Памятка по автоматическому релизу Android в Google Play

Релиз настроен через GitHub Actions: [`.github/workflows/release-android.yml`](../.github/workflows/release-android.yml).

## Как запускается релиз

- **Автоматически:** при каждом `git push` в ветку `main` сборка уходит в трек **`internal`** в Google Play.
- **Вручную:** на GitHub откройте **Actions → Release Android to Google Play → Run workflow** и выберите нужный трек (`internal`, `alpha`, `beta` или `production`).

## Версия и `versionCode`

- **`versionName` (например, `2.1.0`):** должна совпадать в двух местах:
  1. `pubspec.yaml` (строка `version: 2.1.0+36`)
  2. `lib/util/app_constants.dart` (`AppConstants.appVersion`)
  Скрипт `sh_flutter_build_aab.sh` проверяет это перед сборкой и остановит CI, если версии расходятся.
- **`versionCode`:** обновлять вручную не нужно. CI автоматически вычисляет его как `36 + github.run_number` и передаёт в `flutter build appbundle --build-number=...`.

## Описание версии («Что нового»)

Есть два режима (приоритет у первого):

1. **Вручную через файлы (если хотите красивый текст по языкам):**
   Создайте папку `distribution/whatsnew/` и положите в неё файлы для нужных локалей (лимит Google Play — **до 500 символов**):
   - `distribution/whatsnew/whatsnew-en-US`
   - `distribution/whatsnew/whatsnew-ru-RU`
   (можно добавить и другие локали, например `whatsnew-uk`, `whatsnew-pl-PL`, `whatsnew-es-ES`, `whatsnew-fr-FR`).

2. **Автоматически из последнего коммита:**
   Если папки `distribution/whatsnew/` нет, CI возьмёт текст последнего коммита (`git log -1 --pretty=%B`, обрезанный до 500 символов) и подставит его в `whatsnew-en-US` и `whatsnew-ru-RU`.

## Настроенные секреты в GitHub

В **Settings → Secrets and variables → Actions** репозитория хранятся:
- `KEYSTORE_BASE64` — закодированный `android/keystore.jks`
- `KEY_PROPERTIES` — содержимое `android/key.properties`
- `PLAY_SERVICE_ACCOUNT_JSON` — ключ Service Account `play-publisher@pecunia-mobile-banzaez.iam.gserviceaccount.com` (проект GCP `pecunia-mobile-banzaez`)

## Полезные детали

- **Тесты:** перед сборкой `.aab` автоматически запускается `flutter test`. Если тесты падают, релиз не уйдёт.
- **Debug-символы:** после каждой сборки `symbols/android` сохраняются в артефактах запуска GitHub Actions (`android-symbols`).
- **Если нужно обновить `KEYSTORE_BASE64` или `KEY_PROPERTIES`:**
  ```bash
  base64 -i android/keystore.jks | gh secret set KEYSTORE_BASE64
  gh secret set KEY_PROPERTIES < android/key.properties
  ```
