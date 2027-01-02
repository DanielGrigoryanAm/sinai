# Релиз SKap: Google Play и App Store

Всё делает `tool/release.sh`. Обычно запускает его Claude по вашему слову:

- **«выпусти»** — новая сборка в Google Play (внутреннее тестирование) и TestFlight;
- **«в продакшен»** — эта же сборка на проверку в Google Play. В App Store релиз
  запускает Даниэль сам, в App Store Connect, из сборки в TestFlight.

## Ключи (один раз)

Ключи лежат в папке `~/.skap-release`, вне репозитория. В чат их не присылать.

```bash
mkdir -p ~/.skap-release && chmod 700 ~/.skap-release
```

### 1. Google Play — файл `play.json`

1. [Google Cloud Console](https://console.cloud.google.com): выберите или создайте проект.
2. Найдите **Google Play Android Developer API** и нажмите **Enable**.
3. **IAM & Admin → Service Accounts → Create service account**. Имя, например,
   `skap-release`. Роли в Cloud не нужны.
4. Откройте этот аккаунт: **Keys → Add key → Create new key → JSON**. Скачается файл.
5. [Play Console](https://play.google.com/console): **Users and permissions →
   Invite new users**. Вставьте email сервисного аккаунта
   (`…@….iam.gserviceaccount.com`) и дайте права только на приложение SKap:
   просмотр информации о приложении, выпуск в тестовые каналы, выпуск в продакшен.
6. Переименуйте скачанный файл в `play.json` и переложите в `~/.skap-release`.
7. В Play Console откройте **Testing → Internal testing** и добавьте список
   тестировщиков (хотя бы себя), иначе сборку никто не увидит.

### 2. App Store Connect — `AuthKey_….p8` и `issuer_id.txt`

**Сейчас не используется** (решение от 2027-01-02): релиз iOS запускается
вручную, а в TestFlight сборка уходит через аккаунт в Xcode. Ключ нужен, только
если отправлять на проверку в App Store тоже скриптом.

1. [App Store Connect](https://appstoreconnect.apple.com): **Users and Access →
   Integrations → App Store Connect API → Team Keys**. Если доступа к API ещё
   нет, сначала нажмите **Request Access**.
2. **Generate API Key**: имя `skap-release`, доступ **App Manager**.
3. Скачайте файл `AuthKey_XXXXXXXXXX.p8`. Скачать его можно **один раз**. Имя не
   меняйте: в нём ID ключа. Переложите в `~/.skap-release`.
4. Там же скопируйте **Issuer ID** и сохраните его в файл:

```bash
pbpaste > ~/.skap-release/issuer_id.txt
```

### 3. Закрыть доступ и проверить

```bash
chmod 600 ~/.skap-release/*
```

```bash
tool/release.sh status
```

`status` ничего не меняет в магазинах. Если ключи верны, он покажет сборки в
Google Play и App Store. Если ключ утёк, удалите его в той же консоли и
создайте новый.

## Порядок релиза

1. `tool/release.sh bump` — номер сборки +1. Если версия `X.Y.Z` уже вышла в
   App Store, нужна новая: `tool/release.sh bump 1.0.2`.
2. Тексты «Что нового» в `docs/store/release_notes.json`: поле `version` как в
   `pubspec.yaml`, до 500 символов на язык. В магазин идут только языки, на
   которых там есть страница приложения; без своего текста берётся английский.
3. Закоммитить код приложения: незакоммиченный скрипт не выпускает.
4. `tool/release.sh test` — проверки, сборка, загрузка в оба тестовых канала.
5. Проверить на телефоне.
6. `tool/release.sh submit android --yes` — на проверку в Google Play. После
   одобрения версия выходит сама и сразу для всех.
7. iOS: в App Store Connect создать версию, выбрать сборку, вставить «Что нового»
   из `release_notes.json` и отправить на проверку.

К командам `build`, `upload`, `test`, `submit` можно добавить `android` или
`ios`. Если загрузился только один магазин, повторите `upload` для второго.
Сборки и логи лежат в `build/release/<номер>/`.

Скрипт не меняет баннер обновления (Remote Config `latest_build`, `min_build`):
его поднимают вручную, когда версия уже вышла.
