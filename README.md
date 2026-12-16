# Pocket

Мобильное приложение для учёта личных расходов на Flutter. Расходы записываются по банковским картам и категориям, хранятся на устройстве и собираются в месячную статистику. Курсы валют загружаются из интернета по REST API. Интерфейс на казахском языке.

## Скриншоты

| Карты | Расходы | Статистика |
|---|---|---|
| <img src="docs/screenshots/cards.png" width="260" alt="Список карт"> | <img src="docs/screenshots/expenses.png" width="260" alt="Список расходов"> | <img src="docs/screenshots/statistics.png" width="260" alt="Статистика по категориям"> |

| Курсы валют | Нет интернета | Настройки, тёмная тема |
|---|---|---|
| <img src="docs/screenshots/rates.png" width="260" alt="Курсы валют"> | <img src="docs/screenshots/rates_error.png" width="260" alt="Экран ошибки с кнопкой Retry"> | <img src="docs/screenshots/settings_dark.png" width="260" alt="Настройки в тёмной теме"> |

## Возможности

- **Карты**: добавление, редактирование, удаление (расходы можно перенести на другую карту), экран карты с графиком за 6 месяцев.
- **Расходы**: добавление и редактирование, фильтры по карте, категории и датам. Количество расходов показано бейджем на вкладке.
- **Статистика**: круговая диаграмма по категориям за месяц, фильтр по карте.
- **Курсы валют**: курсы к тенге из облачного API, состояния загрузки, успеха и ошибки с кнопкой Retry, Pull-to-Refresh.
- **Настройки**: светлая, тёмная или системная тема, свои категории.
- **Офлайн**: карты, расходы, категории и тема хранятся локально и восстанавливаются после полного перезапуска приложения.

## Зависимости

| Пакет | Для чего |
|---|---|
| [provider](https://pub.dev/packages/provider) | глобальное состояние на `ChangeNotifier` |
| [http](https://pub.dev/packages/http) | HTTP-запросы к REST API |
| [shared_preferences](https://pub.dev/packages/shared_preferences) | хранение данных и темы на устройстве |
| [fl_chart](https://pub.dev/packages/fl_chart) | круговая и столбчатая диаграммы |
| flutter_test, flutter_lints (dev) | тесты и статический анализ |

Курсы валют: [Rates By Exchange Rate API](https://www.exchangerate-api.com), бесплатный endpoint `https://open.er-api.com/v6/latest/USD`, ключ не нужен.

## Структура проекта

```
lib/
├── main.dart      загрузка сохранённых данных и runApp()
├── app.dart       MultiProvider, MaterialApp, темы
├── core/          константы, строки, тема, форматирование
├── models/        BankCard, Expense, ExpenseCategory, ExchangeRate
├── providers/     FinanceProvider, StatsController, ThemeController, RatesProvider
├── services/      LocalStore, ExchangeRateService, AnalyticsService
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
