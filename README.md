# Генератор

Приложение для генерации случайных колод Clash Royale и Nulls Royale.

## Возможности
- Режимы Classic и Nulls
- Случайная колода из 8 карт
- Настройки: здания, заклинания, танки, мини-танки, вин-кондишены
- Открытие колоды в игре и копирование ссылки

## Сборка APK через GitHub Actions
1. Загрузите все файлы этого архива в репозиторий (ветка `main`).
2. После push запустится workflow `Build APK`.
3. Готовый APK: Actions → запуск → Artifacts → `release-apk`.

Папка `android/` создаётся автоматически при сборке и в репозитории не хранится.

## Локальная сборка
```
flutter create --platforms=android --project-name gener .
flutter pub get
flutter build apk --release
```

## Иконка
Исходник: `icons/icon.png`. Готовые размеры для Android лежат в `icons/android-res/` и копируются в проект при сборке.
