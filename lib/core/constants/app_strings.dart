import '../../models/app_language.dart';
import '../../models/default_categories.dart';
import '../../models/expense.dart';
import '../../models/expense_category.dart';

/// Every user-facing string in Kazakh, Russian and English, so widgets contain
/// no literals. [LocaleController] sets [language].
abstract final class AppStrings {
  static AppLanguage language = AppLanguage.kk;

  static String _pick(String kk, String ru, String en) => switch (language) {
    AppLanguage.kk => kk,
    AppLanguage.ru => ru,
    AppLanguage.en => en,
  };

  static String get languageTitle => _pick('Тіл', 'Язык', 'Language');
  static String get cancel => _pick('Бас тарту', 'Отмена', 'Cancel');
  static String get save => _pick('Сақтау', 'Сохранить', 'Save');
  static String get add => _pick('Қосу', 'Добавить', 'Add');
  static String get edit => _pick('Өңдеу', 'Изменить', 'Edit');
  static String get delete => _pick('Жою', 'Удалить', 'Delete');
  static String get all => _pick('Барлығы', 'Все', 'All');
  static String get required =>
      _pick('Міндетті өріс', 'Обязательное поле', 'Required field');

  static String get tabCards => _pick('Карталар', 'Карты', 'Cards');
  static String get tabExpenses => _pick('Шығыстар', 'Расходы', 'Expenses');
  static String get tabIncomes => _pick('Кірістер', 'Доходы', 'Income');
  static String get kindExpense => _pick('Шығыс', 'Расход', 'Expense');
  static String get kindIncome => _pick('Кіріс', 'Доход', 'Income');
  static String get addIncome =>
      _pick('Кіріс қосу', 'Добавить доход', 'Add income');
  static String get editIncome =>
      _pick('Кірісті өңдеу', 'Изменить доход', 'Edit income');
  static String get deleteIncomeTitle =>
      _pick('Кірісті жою', 'Удаление дохода', 'Delete income');
  static String get noIncomes =>
      _pick('Кіріс табылмады', 'Доходы не найдены', 'No income found');
  static String get noIncomesHint => _pick(
    'Сүзгіні өзгертіңіз немесе кіріс қосыңыз.',
    'Измените фильтр или добавьте доход.',
    'Change the filter or add income.',
  );
  static String get incomeDescriptionHint =>
      _pick('Мысалы, айлық', 'Например, зарплата', 'For example, salary');
  static String get incomeCategoriesTitle =>
      _pick('Кіріс санаттары', 'Категории доходов', 'Income categories');
  static String confirmDeleteIncome(String title) => _pick(
    '«$title» кірісі жойылсын ба?',
    'Удалить доход «$title»?',
    'Delete the income “$title”?',
  );
  static String get balance => _pick('Баланс', 'Баланс', 'Balance');
  static String get byCurrency =>
      _pick('Валюта бойынша', 'По валютам', 'By currency');
  static String get ratesMissing => _pick(
    'Бағам әлі жүктелмеген, сомаларды есептеу мүмкін емес.',
    'Курс ещё не загружен, пересчитать суммы нельзя.',
    'No rate has been loaded yet, so amounts cannot be converted.',
  );
  static String ratesAsOf(String date) =>
      '${_pick('Бағам күні', 'Курс на', 'Rates as of')}: $date';
  static String get tabStatistics =>
      _pick('Статистика', 'Статистика', 'Statistics');
  static String get tabRates => _pick('Бағамдар', 'Курсы', 'Rates');
  static String get tabSettings => _pick('Баптаулар', 'Настройки', 'Settings');

  static String get retry => _pick('Қайталау', 'Повторить', 'Retry');
  static String get ratesNoInternet => _pick(
    'Интернет байланысы жоқ',
    'Нет подключения к интернету',
    'No internet connection',
  );
  static String get ratesTimeout => _pick(
    'Сервер тым ұзақ жауап бермеді',
    'Сервер слишком долго не отвечал',
    'The server took too long to answer',
  );
  static String get ratesServerError => _pick(
    'Бағамдарды жүктеу мүмкін болмады',
    'Не удалось загрузить курсы',
    'Could not load the rates',
  );
  static String get ratesErrorHint => _pick(
    'Байланысты тексеріп, қайталап көріңіз.',
    'Проверьте подключение и попробуйте ещё раз.',
    'Check your connection and try again.',
  );
  static String get ratesInvalidKey => _pick(
    'API кілті қабылданбады',
    'API-ключ не принят',
    'The API key was rejected',
  );

  static String get addCard =>
      _pick('Карта қосу', 'Добавить карту', 'Add card');
  static String get editCard =>
      _pick('Картаны өңдеу', 'Изменить карту', 'Edit card');
  static String get cardName =>
      _pick('Карта атауы', 'Название карты', 'Card name');
  static String get cardNameHint => _pick(
    'Мысалы, Kaspi Gold',
    'Например, Kaspi Gold',
    'For example, Kaspi Gold',
  );
  static String get bankName => _pick(
    'Банк атауы (міндетті емес)',
    'Банк (необязательно)',
    'Bank name (optional)',
  );
  static String get cardColor => _pick('Түс', 'Цвет', 'Color');
  static String get currency => _pick('Валюта', 'Валюта', 'Currency');
  static String get currencyLockedHint => _pick(
    'Картада жазбалар бар, валютаны өзгертуге болмайды',
    'На карте есть записи, валюту изменить нельзя',
    'The card has records, so its currency cannot change',
  );
  static String get noCards =>
      _pick('Әлі карта жоқ', 'Карт пока нет', 'No cards yet');
  static String get noCardsHint => _pick(
    'Бірінші картаңызды қосып, шығыстарды жазуды бастаңыз.',
    'Добавьте первую карту и начните записывать расходы.',
    'Add your first card and start recording expenses.',
  );
  static String get allTime =>
      _pick('Барлық уақыт', 'За всё время', 'All time');
  static String get monthTotalAllCards => _pick(
    'Осы айдағы барлық шығыс',
    'Все расходы за месяц',
    'All spending this month',
  );
  static String get privacyNote => _pick(
    'Pocket қолмен есеп жүргізуге арналған. Карта нөмірін, CVV, PIN немесе банк құпиясөзін енгізбеңіз: олар сақталмайды.',
    'Pocket предназначен для ручного учёта. Не вводите номер карты, CVV, PIN или пароль от банка: они не сохраняются.',
    'Pocket is for manual bookkeeping. Do not enter a card number, CVV, PIN or bank password: they are not stored.',
  );

  static String get deleteCardTitle =>
      _pick('Картаны жою', 'Удаление карты', 'Delete card');
  static String get deleteCardWithExpenses => _pick(
    'Картамен бірге жазбаларын жою',
    'Удалить вместе с записями',
    'Delete its records too',
  );
  static String get moveExpenses => _pick(
    'Жазбаларды басқа картаға көшіру',
    'Перенести записи на другую карту',
    'Move records to another card',
  );
  static String get moveTo =>
      _pick('Көшірілетін карта', 'Карта для переноса', 'Move to card');
  static String get invalidRate => _pick(
    'Дұрыс бағамды енгізіңіз',
    'Введите правильный курс',
    'Enter a valid rate',
  );
  static String get conversionOutOfRange => _pick(
    'Бұл бағамда сома нөлге тең немесе тым үлкен болады',
    'При таком курсе сумма станет нулевой или слишком большой',
    'At this rate an amount becomes zero or too large',
  );
  static String get noExpensesOnCard => _pick(
    'Бұл картада жазба жоқ.',
    'По этой карте нет записей.',
    'This card has no records.',
  );

  static String get addExpense =>
      _pick('Шығыс қосу', 'Добавить расход', 'Add expense');
  static String get editExpense =>
      _pick('Шығысты өңдеу', 'Изменить расход', 'Edit expense');
  static String get card => _pick('Карта', 'Карта', 'Card');
  static String get amount => _pick('Сома', 'Сумма', 'Amount');
  static String get category => _pick('Санат', 'Категория', 'Category');
  static String get description =>
      _pick('Сипаттама', 'Описание', 'Description');
  static String get descriptionHint =>
      _pick('Мысалы, түскі ас', 'Например, обед', 'For example, lunch');
  static String get date => _pick('Күні', 'Дата', 'Date');
  static String get notes => _pick(
    'Ескертпелер (міндетті емес)',
    'Заметки (необязательно)',
    'Notes (optional)',
  );
  static String get invalidAmount => _pick(
    'Нөлден үлкен сан енгізіңіз',
    'Введите число больше нуля',
    'Enter a number above zero',
  );
  static String get amountTooLarge => _pick(
    'Сома тым үлкен',
    'Слишком большая сумма',
    'The amount is too large',
  );
  static String get addCardFirst => _pick(
    'Алдымен карта қосыңыз',
    'Сначала добавьте карту',
    'Add a card first',
  );
  static String get deleteExpenseTitle =>
      _pick('Шығысты жою', 'Удаление расхода', 'Delete expense');
  static String get noExpenses =>
      _pick('Шығыс табылмады', 'Расходы не найдены', 'No expenses found');
  static String get noExpensesHint => _pick(
    'Сүзгіні өзгертіңіз немесе шығыс қосыңыз.',
    'Измените фильтр или добавьте расход.',
    'Change the filter or add an expense.',
  );
  static String get allCards =>
      _pick('Барлық карталар', 'Все карты', 'All cards');
  static String get allCategories =>
      _pick('Барлық санаттар', 'Все категории', 'All categories');
  static String get anyDate =>
      _pick('Кез келген күн', 'Любая дата', 'Any date');
  static String get resetFilters =>
      _pick('Сүзгілерді тазарту', 'Сбросить фильтры', 'Reset filters');
  static String get filteredTotal =>
      _pick('Көрсетілген сома', 'Показано', 'Shown');
  static String get searchHint => _pick(
    'Сипаттама немесе ескертпе бойынша іздеу',
    'Поиск по описанию и заметкам',
    'Search descriptions and notes',
  );
  static String get clearSearch =>
      _pick('Іздеуді тазарту', 'Очистить поиск', 'Clear search');

  static String get statistics =>
      _pick('Статистика', 'Статистика', 'Statistics');
  static String get monthTotal =>
      _pick('Айлық жиын', 'Итого за месяц', 'Month total');
  static String get selectedTotal =>
      _pick('Таңдалған санаттар', 'Выбранные категории', 'Selected categories');
  static String get shareOfMonth =>
      _pick('айлық жиыннан', 'от суммы за месяц', 'of the month total');
  static String get selectAll =>
      _pick('Барлығын таңдау', 'Выбрать все', 'Select all');
  static String get clearAll =>
      _pick('Таңдауды тазарту', 'Снять выбор', 'Clear all');
  static String get noDataMonth => _pick(
    'Бұл айда шығыс жоқ',
    'В этом месяце расходов нет',
    'No spending this month',
  );
  static String get uncategorized =>
      _pick('Санатсыз', 'Без категории', 'Uncategorized');
  static String get noCategorySelected => _pick(
    'Диаграмма үшін санат таңдаңыз',
    'Выберите категорию для диаграммы',
    'Choose a category for the chart',
  );
  static String convertedNote(String code) => _pick(
    'Басқа валютадағы сомалар бүгінгі бағаммен $code валютасына есептелген.',
    'Суммы в других валютах пересчитаны в $code по сегодняшнему курсу.',
    'Amounts in other currencies are converted to $code at today\'s rate.',
  );
  static String get noIncomeMonth => _pick(
    'Бұл айда кіріс жоқ',
    'В этом месяце доходов нет',
    'No income this month',
  );
  static String get categoriesTitle =>
      _pick('Санаттар', 'Категории', 'Categories');
  static String get total => _pick('Жиыны', 'Итого', 'Total');
  static String get previousMonth =>
      _pick('Алдыңғы ай', 'Предыдущий месяц', 'Previous month');
  static String get nextMonth =>
      _pick('Келесі ай', 'Следующий месяц', 'Next month');

  static String get history =>
      _pick('Тарих', 'История', 'History');
  static String get breakdown =>
      _pick('Санаттар бойынша', 'По категориям', 'By category');
  static String get lastMonths =>
      _pick('Соңғы 6 ай', 'Последние 6 месяцев', 'Last 6 months');

  static String get settings => _pick('Баптаулар', 'Настройки', 'Settings');
  static String get theme => _pick('Тақырып', 'Тема', 'Theme');
  static String get themeSystem => _pick('Жүйелік', 'Система', 'System');
  static String get themeLight => _pick('Жарық', 'Светлая', 'Light');
  static String get themeDark => _pick('Күңгірт', 'Тёмная', 'Dark');
  static String get newCategory =>
      _pick('Жаңа санат', 'Новая категория', 'New category');
  static String get categoryName =>
      _pick('Санат атауы', 'Название категории', 'Category name');
  static String get categoryIcon => _pick('Белгіше', 'Значок', 'Icon');
  static String get categoryInUse => _pick(
    'Бұл санат шығыстарда қолданылады',
    'Эта категория используется в расходах',
    'This category is used by expenses',
  );
  static String get privacy =>
      _pick('Құпиялылық', 'Конфиденциальность', 'Privacy');

  static String get apiKeyTitle =>
      _pick('Бағам API кілті', 'API-ключ курсов', 'Rates API key');
  static String get apiKeyHint => _pick(
    'Міндетті емес. Өз exchangerate-api.com кілтіңізді енгізсеңіз, бағамдар сол арқылы жүктеледі. Кілт құрылғыда шифрланып сақталады (Keychain / Keystore).',
    'Необязательно. Если ввести свой ключ exchangerate-api.com, курсы будут загружаться по нему. Ключ хранится на устройстве в зашифрованном виде (Keychain / Keystore).',
    'Optional. With your own exchangerate-api.com key the rates are loaded through it. The key is stored encrypted on the device (Keychain / Keystore).',
  );
  static String get apiKeyField => _pick('API кілті', 'API-ключ', 'API key');
  static String get apiKeySaved => _pick(
    'Кілт шифрланып сақталған',
    'Ключ сохранён в зашифрованном виде',
    'The key is saved encrypted',
  );
  static String get apiKeyRemove =>
      _pick('Кілтті жою', 'Удалить ключ', 'Remove key');
  static String get apiKeyInvalid => _pick(
    'Кілт жарамсыз немесе сақталмады (әріптер мен сандар, 8-128 таңба)',
    'Ключ неверный или не сохранился (буквы и цифры, 8-128 символов)',
    'The key is invalid or was not saved (letters and digits, 8-128 characters)',
  );

  static String get copyLink =>
      _pick('Сілтемені көшіру', 'Скопировать ссылку', 'Copy link');
  static String get linkCopied =>
      _pick('Сілтеме көшірілді', 'Ссылка скопирована', 'Link copied');
  static String get notFoundTitle =>
      _pick('Бет табылмады', 'Страница не найдена', 'Page not found');
  static String get notFoundHint => _pick(
    'Сілтеме ескірген немесе қате.',
    'Ссылка устарела или неверна.',
    'The link is outdated or wrong.',
  );

  static const String ratesSource =
      'Rates By Exchange Rate API · exchangerate-api.com';

  static String currencyName(String code) => switch (code) {
    'USD' => _pick('АҚШ доллары', 'Доллар США', 'US dollar'),
    'EUR' => _pick('Еуро', 'Евро', 'Euro'),
    'RUB' => _pick('Ресей рублі', 'Российский рубль', 'Russian ruble'),
    'CNY' => _pick('Қытай юані', 'Китайский юань', 'Chinese yuan'),
    'GBP' => _pick('Британ фунты', 'Британский фунт', 'British pound'),
    'TRY' => _pick('Түрік лирасы', 'Турецкая лира', 'Turkish lira'),
    'KGS' => _pick('Қырғыз сомы', 'Киргизский сом', 'Kyrgyz som'),
    _ => code,
  };

  static String rateLabel(String from, String to) =>
      '${_pick('Бағам', 'Курс', 'Rate')}: 1 $from = ? $to';

  static String convertedPreview(String amount) =>
      '${_pick('Көшірілетін сома', 'Будет перенесено', 'Amount to move')}: '
      '$amount';

  static String confirmDeleteExpense(String title) => _pick(
    '«$title» шығысы жойылсын ба?',
    'Удалить расход «$title»?',
    'Delete the expense “$title”?',
  );

  // Worded so that no noun has to agree with the number.
  static String confirmDeleteCard(String name, int count) => count == 0
      ? _pick(
          '«$name» картасы жойылсын ба?',
          'Удалить карту «$name»?',
          'Delete the card “$name”?',
        )
      : _pick(
          '«$name» картасында $count жазба бар. Оларды не істейміз?',
          'Записей на карте «$name»: $count. Что с ними сделать?',
          'Records on “$name”: $count. What should happen to them?',
        );

  static String confirmDeleteCategory(String name) => _pick(
    '«$name» санаты жойылсын ба?',
    'Удалить категорию «$name»?',
    'Delete the category “$name”?',
  );

  static String selectedOfTotal(int selected, int total) => _pick(
    '$selected / $total санат',
    'выбрано $selected из $total',
    '$selected of $total selected',
  );

  /// The name to show: built-in categories are translated, the user's own
  /// keep the name they typed.
  static String categoryTitle(ExpenseCategory category) =>
      switch (category.id) {
        DefaultCategories.food => _pick('Тамақ', 'Еда', 'Food'),
        DefaultCategories.transport => _pick('Көлік', 'Транспорт', 'Transport'),
        DefaultCategories.shopping => _pick('Сауда', 'Покупки', 'Shopping'),
        DefaultCategories.education => _pick(
          'Білім',
          'Образование',
          'Education',
        ),
        DefaultCategories.entertainment => _pick(
          'Ойын-сауық',
          'Развлечения',
          'Entertainment',
        ),
        DefaultCategories.travel => _pick('Саяхат', 'Путешествия', 'Travel'),
        DefaultCategories.salary => _pick('Жалақы', 'Зарплата', 'Salary'),
        DefaultCategories.scholarship => _pick(
          'Стипендия',
          'Стипендия',
          'Scholarship',
        ),
        DefaultCategories.transfer => _pick('Аударым', 'Перевод', 'Transfer'),
        DefaultCategories.gift => _pick('Сыйлық', 'Подарок', 'Gift'),
        DefaultCategories.otherIncome => _pick(
          'Басқа кіріс',
          'Другой доход',
          'Other income',
        ),
        '' => uncategorized,
        _ => category.name,
      };

  /// The description the user typed; empty when there is none.
  ///
  /// Earlier versions saved the Kazakh category name as the description of an
  /// expense entered without one, so that text counts as empty too.
  static String typedDescription(Expense expense) {
    for (final category in DefaultCategories.create()) {
      if (category.id == expense.categoryId &&
          category.name == expense.description) {
        return '';
      }
    }
    return expense.description;
  }

  /// An expense's title: its description, or else its category's name.
  static String expenseTitle(Expense expense, ExpenseCategory? category) {
    final typed = typedDescription(expense);
    if (typed.isNotEmpty) {
      return typed;
    }
    return category == null ? uncategorized : categoryTitle(category);
  }

  static const List<String> _monthsKk = [
    'қаңтар',
    'ақпан',
    'наурыз',
    'сәуір',
    'мамыр',
    'маусым',
    'шілде',
    'тамыз',
    'қыркүйек',
    'қазан',
    'қараша',
    'желтоқсан',
  ];

  static const List<String> _monthsRu = [
    'январь',
    'февраль',
    'март',
    'апрель',
    'май',
    'июнь',
    'июль',
    'август',
    'сентябрь',
    'октябрь',
    'ноябрь',
    'декабрь',
  ];

  static const List<String> _monthsRuOfDay = [
    'января',
    'февраля',
    'марта',
    'апреля',
    'мая',
    'июня',
    'июля',
    'августа',
    'сентября',
    'октября',
    'ноября',
    'декабря',
  ];

  static const List<String> _monthsEn = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  /// The name of [month] (1-12) on its own, as in a heading.
  static String monthName(int month) => switch (language) {
    AppLanguage.kk => _monthsKk,
    AppLanguage.ru => _monthsRu,
    AppLanguage.en => _monthsEn,
  }[month - 1];

  /// The name of [month] after a day number; Russian changes its ending.
  static String monthNameInDate(int month) =>
      language == AppLanguage.ru ? _monthsRuOfDay[month - 1] : monthName(month);
}
