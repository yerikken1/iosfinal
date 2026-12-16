import 'package:pocket/models/bank_card.dart';
import 'package:pocket/models/default_categories.dart';
import 'package:pocket/models/expense.dart';
import 'package:pocket/providers/finance_provider.dart';
import 'package:pocket/services/local_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A store backed by in-memory preferences that start with [initial].
Future<LocalStore> createStore([Map<String, Object> initial = const {}]) async {
  SharedPreferences.setMockInitialValues(initial);
  return LocalStore(await SharedPreferences.getInstance());
}

/// A fresh store over the preferences already on the "device", as after a restart.
Future<LocalStore> reopenStore() async =>
    LocalStore(await SharedPreferences.getInstance());

/// The month the fixtures live in.
final DateTime fixtureMonth = DateTime(2026, 10);

/// The three cards and eight expenses from the specification's example.
class SpecExample {
  SpecExample(this.finance, {DateTime? date})
    : _date = date ?? DateTime(2026, 10, 5),
      kaspi = finance.addCard(
        cardName: 'Kaspi Gold',
        bankName: 'Kaspi',
        colorValue: 0xFFE53935,
        currency: 'KZT',
      ),
      halyk = finance.addCard(
        cardName: 'Halyk',
        bankName: '',
        colorValue: 0xFF43A047,
        currency: 'KZT',
      ),
      freedom = finance.addCard(
        cardName: 'Freedom',
        bankName: 'Freedom Bank',
        colorValue: 0xFF1E88E5,
        currency: 'KZT',
      ) {
    _add(kaspi, DefaultCategories.food, 5000);
    _add(kaspi, DefaultCategories.transport, 1500);
    _add(kaspi, DefaultCategories.shopping, 12000);
    _add(halyk, DefaultCategories.food, 3000);
    _add(halyk, DefaultCategories.education, 25000);
    _add(halyk, DefaultCategories.entertainment, 7000);
    _add(freedom, DefaultCategories.travel, 40000);
    _add(freedom, DefaultCategories.food, 4000);
  }

  final FinanceProvider finance;
  final DateTime _date;
  final BankCard kaspi;
  final BankCard halyk;
  final BankCard freedom;

  Expense _add(BankCard card, String categoryId, double amount) {
    return finance.addExpense(
      cardId: card.id,
      categoryId: categoryId,
      amount: amount,
      description: categoryId,
      date: _date,
      notes: '',
    );
  }
}

/// A successful answer of the exchange rate API, with round numbers.
const String ratesResponseBody =
    '{"result":"success","base_code":"USD","rates":{"USD":1,"EUR":0.8,'
    '"RUB":80,"CNY":6,"GBP":0.75,"TRY":48,"KGS":96,"KZT":480}}';
