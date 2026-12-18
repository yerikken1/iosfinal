# Pocket

Мобильное приложение для учёта личных расходов и доходов на Flutter. Записи ведутся по банковским картам и категориям, хранятся на устройстве и собираются в месячную статистику. Курсы валют загружаются из интернета по REST API. Интерфейс на казахском, русском и английском языках.

## Скриншоты

| Карты | Расходы | Статистика |
|---|---|---|
| <img src="docs/screenshots/cards.png" width="260" alt="Список карт"> | <img src="docs/screenshots/expenses.png" width="260" alt="Список расходов"> | <img src="docs/screenshots/statistics.png" width="260" alt="Статистика по категориям"> |

| Курсы валют | Нет интернета | Настройки, тёмная тема |
|---|---|---|
| <img src="docs/screenshots/rates.png" width="260" alt="Курсы валют"> | <img src="docs/screenshots/rates_error.png" width="260" alt="Экран ошибки с кнопкой Retry"> | <img src="docs/screenshots/settings_dark.png" width="260" alt="Настройки в тёмной теме"> |

## Возможности

- **Карты**: сверху расходы и доходы всех карт за месяц, разделённые линией; добавление, редактирование, удаление (записи можно перенести на другую карту). Карта работает как мультивалютный счёт: баланс, доходы и расходы показаны в ₸, $ и €, отдельно видно, сколько внесено в каждой валюте.
- **Операции (расходы и доходы)**: расходы пишутся с минусом, доходы с плюсом; переключатель «Шығыстар | Кірістер», у каждой записи своя валюта, у доходов свои категории. Добавление и редактирование, фильтры по карте, категории и датам. Поиск по описанию и заметкам с debounce 300 мс. Количество операций показано бейджем на вкладке.
- **Статистика**: отдельно расходы и доходы: круговая диаграмма по категориям за месяц и столбцы за 6 месяцев, фильтр по карте, просмотр в ₸, $ или €.
- **Пересчёт**: `сумма × курс исходной валюты к тенге ÷ курс нужной валюты к тенге`, по текущему курсу. Последние курсы сохраняются на устройстве и работают без интернета; если курс ни разу не загружался, вместо пересчёта показывается «—».
- **Курсы валют**: курсы к тенге из облачного API, состояния загрузки, успеха и ошибки с кнопкой Retry, Pull-to-Refresh.
- **Язык**: казахский, русский или английский, переключается сразу и запоминается. Стандартные категории и даты переводятся вместе с интерфейсом; названия, введённые пользователем, остаются как есть.
- **Настройки**: светлая, тёмная или системная тема, свои категории. Необязательный личный API-ключ курсов валют хранится в зашифрованном хранилище.
- **Офлайн**: карты, расходы, категории и тема хранятся локально и восстанавливаются после полного перезапуска приложения.

## Зависимости

| Пакет | Для чего |
|---|---|
| [provider](https://pub.dev/packages/provider) | глобальное состояние на `ChangeNotifier` |
| [http](https://pub.dev/packages/http) | HTTP-запросы к REST API |
| [shared_preferences](https://pub.dev/packages/shared_preferences) | хранение данных и темы на устройстве |
| flutter_localizations (из Flutter SDK) | стандартные диалоги Material на выбранном языке |
| [fl_chart](https://pub.dev/packages/fl_chart) | круговая и столбчатая диаграммы |
| [flutter_secure_storage](https://pub.dev/packages/flutter_secure_storage) | API-ключ в Keychain (iOS) / Keystore (Android) |
| [flutter_native_splash](https://pub.dev/packages/flutter_native_splash) (dev) | экран загрузки (светлый и тёмный, Android 12+) |
| [flutter_launcher_icons](https://pub.dev/packages/flutter_launcher_icons) (dev) | иконка приложения для Android, iOS и web |
| flutter_test, flutter_lints (dev) | тесты и статический анализ |

Курсы валют: [Rates By Exchange Rate API](https://www.exchangerate-api.com), бесплатный endpoint `https://open.er-api.com/v6/latest/USD`, ключ не нужен.

## Структура проекта

```
lib/
├── main.dart      загрузка сохранённых данных и runApp()
├── app.dart       MultiProvider, MaterialApp, темы
├── core/          константы, строки, тема, форматирование, Debouncer
├── routing/       AppRoutes: deep link-маршруты, страница «не найдено»
├── models/        BankCard, Expense, ExpenseCategory, EntryKind, ExchangeRate
├── providers/     FinanceProvider, StatsController, ThemeController, RatesProvider, ApiKeyController
├── services/      LocalStore, ExchangeRateService, AnalyticsService, CurrencyConverter, TokenStore
├── screens/       cards/, expenses/, statistics/, rates/, settings/, shell/
└── widgets/       cards/, expenses/, statistics/, rates/, shared/
```

## Где реализованы требования

| Требование | Файл |
|---|---|
| Навигация между экранами (`Navigator`) | `lib/screens/shell/app_shell.dart`, `lib/screens/cards/cards_screen.dart` |
| Hero-анимация карты | `lib/screens/cards/cards_screen.dart` → `lib/screens/cards/card_detail_screen.dart` |
| Pull-to-Refresh | `lib/widgets/rates/rates_list.dart` |
| Provider, `notifyListeners()`, иммутабельные списки | `lib/providers/finance_provider.dart` |
| Синхронизация экранов, бейдж | `lib/widgets/shared/expenses_badge.dart` |
| HTTP-запрос, `try/catch`, `SocketException` | `lib/services/exchange_rate_service.dart` |
| `fromJson` с `(x as num).toDouble()` | `lib/models/exchange_rate.dart` |
| Loading → Success → Error + Retry | `lib/providers/rates_provider.dart`, `lib/screens/rates/rates_screen.dart` |
| Кеширование через `jsonEncode` | `lib/services/local_store.dart` |
| Тема загружается до `runApp()` | `lib/main.dart`, `lib/providers/theme_controller.dart` |

## Бонусные функции

| Бонус | Что сделано | Где |
|---|---|---|
| Шифрованное хранение токенов (+3) | Личный API-ключ exchangerate-api.com вводится в «Баптаулар» и сохраняется через `flutter_secure_storage` (Keychain / Keystore), в `SharedPreferences` его нет. Поле скрыто, сохранённый ключ на экране не показывается. С ключом курсы грузятся с `v6.exchangerate-api.com`, без ключа с открытого endpoint. Любая ошибка хранилища перехватывается и не роняет приложение | `lib/services/token_store.dart`, `lib/providers/api_key_controller.dart`, `lib/widgets/settings/api_key_section.dart`, `lib/services/exchange_rate_service.dart` |
| Deep Linking (+3) | Ссылка `pocket://app/card/<id>` открывает экран карты поверх главного экрана, и при запуске приложения, и когда оно уже открыто. Неизвестная карта или путь ведут на страницу «Бет табылмады», а не к вылету. Ссылку на карту можно скопировать кнопкой на экране карты | `lib/routing/app_routes.dart`, `lib/screens/cards/card_link_screen.dart`, `android/.../AndroidManifest.xml`, `ios/Runner/Info.plist` |
| Поиск и фильтрация с debounce (+2) | Поле поиска на вкладке «Шығыстар» ищет по описанию и заметкам и работает вместе с фильтрами по карте, категории и датам. Список обновляется через 300 мс после последнего символа | `lib/core/utils/debouncer.dart`, `lib/widgets/expenses/expense_search_field.dart`, `lib/screens/expenses/expenses_screen.dart` |
| Иконка и экран загрузки (+2) | Своя иконка (кошелёк) и сплэш-экран через `flutter_native_splash` (светлая и тёмная тема, Android 12+, web) и `flutter_launcher_icons`. Исходники рисует `tool/make_icons.ps1` | `assets/icon/`, раздел `flutter_native_splash` в `pubspec.yaml` |

### Как проверить deep link

Скопируйте ссылку кнопкой с иконкой цепочки на экране карты, затем:

```bash
# Android (эмулятор или телефон по USB)
adb shell am start -a android.intent.action.VIEW -d "pocket://app/card/<id>"

# iOS Simulator
xcrun simctl openurl booted "pocket://app/card/<id>"
```

В браузере (`flutter run -d chrome`) тот же экран открывается по адресу `http://localhost:<порт>/#/card/<id>`.

### Перегенерировать иконку и сплэш

```bash
powershell -ExecutionPolicy Bypass -File tool/make_icons.ps1
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

## Запуск

```bash
flutter pub get
flutter run
```

Проверки:

```bash
flutter analyze
flutter test
dart format --set-exit-if-changed .
```
