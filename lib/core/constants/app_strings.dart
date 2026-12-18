/// Every user-facing string, in Kazakh, so widgets contain no literals.
abstract final class AppStrings {
  static const String cancel = 'Бас тарту';
  static const String save = 'Сақтау';
  static const String add = 'Қосу';
  static const String edit = 'Өңдеу';
  static const String delete = 'Жою';
  static const String all = 'Барлығы';
  static const String required = 'Міндетті өріс';

  static const String tabCards = 'Карталар';
  static const String tabExpenses = 'Шығыстар';
  static const String tabStatistics = 'Статистика';
  static const String tabRates = 'Бағамдар';
  static const String tabSettings = 'Баптаулар';

  static const String retry = 'Қайталау';
  static const String ratesNoInternet = 'Интернет байланысы жоқ';
  static const String ratesTimeout = 'Сервер тым ұзақ жауап бермеді';
  static const String ratesServerError = 'Бағамдарды жүктеу мүмкін болмады';
  static const String ratesErrorHint = 'Байланысты тексеріп, қайталап көріңіз.';
  static const String ratesSource =
      'Rates By Exchange Rate API · exchangerate-api.com';

  static String currencyName(String code) => switch (code) {
    'USD' => 'АҚШ доллары',
    'EUR' => 'Еуро',
    'RUB' => 'Ресей рублі',
    'CNY' => 'Қытай юані',
    'GBP' => 'Британ фунты',
    'TRY' => 'Түрік лирасы',
    'KGS' => 'Қырғыз сомы',
    _ => code,
  };

  static const String addCard = 'Карта қосу';
  static const String editCard = 'Картаны өңдеу';
  static const String cardName = 'Карта атауы';
  static const String cardNameHint = 'Мысалы, Kaspi Gold';
  static const String bankName = 'Банк атауы (міндетті емес)';
  static const String cardColor = 'Түс';
  static const String currency = 'Валюта';
  static const String currencyLockedHint =
      'Шотта шығыстар бар, валютаны өзгертуге болмайды';
  static const String noCards = 'Әлі карта жоқ';
  static const String noCardsHint =
      'Бірінші картаңызды қосып, шығыстарды жазуды бастаңыз.';
  static const String thisMonth = 'Осы айда';
  static const String allTime = 'Барлық уақыт';
  static const String monthTotalAllCards = 'Осы айдағы барлық шығыс';
  static const String privacyNote =
      'Pocket қолмен есеп жүргізуге арналған. Карта нөмірін, CVV, PIN '
      'немесе банк құпиясөзін енгізбеңіз: олар сақталмайды.';

  static const String deleteCardTitle = 'Картаны жою';
  static const String deleteCardWithExpenses = 'Картамен бірге шығыстарын жою';
  static const String moveExpenses = 'Шығыстарды басқа картаға көшіру';
  static const String moveTo = 'Көшірілетін карта';
  static const String invalidRate = 'Дұрыс бағамды енгізіңіз';
  static const String conversionOutOfRange =
      'Бұл бағамда сома нөлге тең немесе тым үлкен болады';
  static String rateLabel(String from, String to) => 'Бағам: 1 $from = ? $to';
  static String convertedPreview(String amount) => 'Көшірілетін сома: $amount';
  static const String noExpensesOnCard = 'Бұл картада шығыс жоқ.';

  static const String addExpense = 'Шығыс қосу';
  static const String editExpense = 'Шығысты өңдеу';
  static const String card = 'Карта';
  static const String amount = 'Сома';
  static const String category = 'Санат';
  static const String description = 'Сипаттама';
  static const String descriptionHint = 'Мысалы, түскі ас';
  static const String date = 'Күні';
  static const String notes = 'Ескертпелер (міндетті емес)';
  static const String invalidAmount = 'Нөлден үлкен сан енгізіңіз';
  static const String amountTooLarge = 'Сома тым үлкен';
  static const String addCardFirst = 'Алдымен карта қосыңыз';
  static const String deleteExpenseTitle = 'Шығысты жою';
  static const String noExpenses = 'Шығыс табылмады';
  static const String noExpensesHint =
      'Сүзгіні өзгертіңіз немесе шығыс қосыңыз.';
  static const String allCards = 'Барлық карталар';
  static const String allCategories = 'Барлық санаттар';
  static const String anyDate = 'Кез келген күн';
  static const String resetFilters = 'Сүзгілерді тазарту';
  static const String filteredTotal = 'Көрсетілген сома';
  static const String searchHint = 'Сипаттама немесе ескертпе бойынша іздеу';
  static const String clearSearch = 'Іздеуді тазарту';

  static const String statistics = 'Статистика';
  static const String monthTotal = 'Айлық жиын';
  static const String selectedTotal = 'Таңдалған санаттар';
  static const String shareOfMonth = 'айлық жиыннан';
  static const String selectAll = 'Барлығын таңдау';
  static const String clearAll = 'Таңдауды тазарту';
  static const String noDataMonth = 'Бұл айда шығыс жоқ';
  static const String uncategorized = 'Санатсыз';
  static const String noCategorySelected = 'Диаграмма үшін санат таңдаңыз';
  static const String mixedCurrencies =
      'Карталар әртүрлі валютада. Сомалар айырбастаусыз, валюта бойынша '
      'бөлек есептеледі.';
  static const String categoriesTitle = 'Санаттар';
  static const String total = 'Жиыны';
  static const String previousMonth = 'Алдыңғы ай';
  static const String nextMonth = 'Келесі ай';

  static const String history = 'Шығыстар тарихы';
  static const String breakdown = 'Санаттар бойынша';
  static const String lastMonths = 'Соңғы 6 ай';
  static const String monthExpenses = 'Айдағы шығыс';

  static const String settings = 'Баптаулар';
  static const String theme = 'Тақырып';
  static const String themeSystem = 'Жүйелік';
  static const String themeLight = 'Жарық';
  static const String themeDark = 'Күңгірт';
  static const String newCategory = 'Жаңа санат';
  static const String categoryName = 'Санат атауы';
  static const String categoryIcon = 'Белгіше';
  static const String categoryInUse = 'Бұл санат шығыстарда қолданылады';
  static const String privacy = 'Құпиялылық';

  static const String apiKeyTitle = 'Бағам API кілті';
  static const String apiKeyHint =
      'Міндетті емес. Өз exchangerate-api.com кілтіңізді енгізсеңіз, бағамдар '
      'сол арқылы жүктеледі. Кілт құрылғыда шифрланып сақталады (Keychain / '
      'Keystore).';
  static const String apiKeyField = 'API кілті';
  static const String apiKeySaved = 'Кілт шифрланып сақталған';
  static const String apiKeyRemove = 'Кілтті жою';
  static const String apiKeyInvalid =
      'Кілт жарамсыз немесе сақталмады (әріптер мен сандар, 8-128 таңба)';
  static const String ratesInvalidKey = 'API кілті қабылданбады';

  static const String copyLink = 'Сілтемені көшіру';
  static const String linkCopied = 'Сілтеме көшірілді';
  static const String notFoundTitle = 'Бет табылмады';
  static const String notFoundHint = 'Сілтеме ескірген немесе қате.';

  static String confirmDeleteExpense(String title) =>
      '«$title» шығысы жойылсын ба?';

  static String confirmDeleteCard(String name, int count) => count == 0
      ? '«$name» картасы жойылсын ба?'
      : '«$name» картасында $count шығыс бар. Оларды не істейміз?';

  static String confirmDeleteCategory(String name) =>
      '«$name» санаты жойылсын ба?';

  static String selectedOfTotal(int selected, int total) =>
      '$selected / $total санат';
}
