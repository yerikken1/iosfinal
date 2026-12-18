import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pocket/app.dart';
import 'package:pocket/core/constants/app_strings.dart';
import 'package:pocket/providers/api_key_controller.dart';
import 'package:pocket/services/exchange_rate_service.dart';
import 'package:pocket/services/token_store.dart';

import '../support/fixtures.dart';
import '../support/pump_app.dart';

/// A secure storage whose every call fails, like a broken Keystore.
class _BrokenStorage implements FlutterSecureStorage {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw PlatformException(code: 'keystore', message: 'unavailable');
}

const String _keyedBody =
    '{"result":"success","base_code":"USD","conversion_rates":{"USD":1,'
    '"EUR":0.8,"RUB":80,"CNY":6,"GBP":0.75,"TRY":48,"KGS":96,"KZT":480}}';

void main() {
  group('SecureTokenStore', () {
    setUp(() => FlutterSecureStorage.setMockInitialValues({}));

    test('writes, reads and deletes the token', () async {
      final store = SecureTokenStore();

      expect(await store.read(), isNull);
      expect(await store.write('abcdef123456'), isTrue);
      expect(await store.read(), 'abcdef123456');
      await store.delete();
      expect(await store.read(), isNull);
    });

    test('a failing Keystore never throws', () async {
      final store = SecureTokenStore(storage: _BrokenStorage());

      expect(await store.read(), isNull);
      expect(await store.write('abcdef123456'), isFalse);
      await store.delete();
    });
  });

  group('ApiKeyController', () {
    test('only letters, digits, - and _ are accepted', () {
      expect(ApiKeyController.isValid('abcDEF123456'), isTrue);
      expect(ApiKeyController.isValid('abc-def_123'), isTrue);
      expect(ApiKeyController.isValid('short'), isFalse);
      expect(ApiKeyController.isValid('has space 12345'), isFalse);
      expect(ApiKeyController.isValid('a/b/c/d/e/f/g/h'), isFalse);
      expect(ApiKeyController.isValid(''), isFalse);
    });

    test('knows about a key saved earlier', () async {
      final controller = ApiKeyController(MemoryTokenStore('abcdef123456'));
      await Future<void>.delayed(Duration.zero);

      expect(controller.hasKey, isTrue);
    });

    test('save and clear update hasKey', () async {
      final store = MemoryTokenStore();
      final controller = ApiKeyController(store);

      expect(await controller.save(' abcdef123456 '), isTrue);
      expect(controller.hasKey, isTrue);
      expect(await store.read(), 'abcdef123456');

      await controller.clear();
      expect(controller.hasKey, isFalse);
      expect(await store.read(), isNull);
    });

    test('a malformed key is rejected and not stored', () async {
      final store = MemoryTokenStore();
      final controller = ApiKeyController(store);

      expect(await controller.save('bad key'), isFalse);
      expect(controller.hasKey, isFalse);
      expect(await store.read(), isNull);
    });

    test('a failed write leaves hasKey false', () async {
      final controller = ApiKeyController(
        SecureTokenStore(storage: _BrokenStorage()),
      );

      expect(await controller.save('abcdef123456'), isFalse);
      expect(controller.hasKey, isFalse);
    });
  });

  group('ExchangeRateService with a token', () {
    test('without a token it uses the open endpoint', () async {
      Uri? requested;
      final service = ExchangeRateService(
        tokens: MemoryTokenStore(),
        client: MockClient((request) async {
          requested = request.url;
          return http.Response(ratesResponseBody, 200);
        }),
      );

      await service.fetchRates();

      expect(requested?.host, 'open.er-api.com');
    });

    test('with a token it uses the keyed endpoint and its table', () async {
      Uri? requested;
      final service = ExchangeRateService(
        tokens: MemoryTokenStore('abcdef123456'),
        client: MockClient((request) async {
          requested = request.url;
          return http.Response(_keyedBody, 200);
        }),
      );

      final rates = await service.fetchRates();

      expect(
        requested,
        Uri.parse('https://v6.exchangerate-api.com/v6/abcdef123456/latest/USD'),
      );
      expect(rates.first.tengePerUnit, 480.0);
    });

    test('a rejected key is reported as invalidKey', () {
      final service = ExchangeRateService(
        tokens: MemoryTokenStore('abcdef123456'),
        client: MockClient((_) async => http.Response('{}', 403)),
      );

      expect(
        service.fetchRates(),
        throwsA(
          isA<RatesException>().having(
            (e) => e.error,
            'error',
            RatesError.invalidKey,
          ),
        ),
      );
    });

    test('the key is read again on every request', () async {
      final tokens = MemoryTokenStore();
      final hosts = <String>[];
      final service = ExchangeRateService(
        tokens: tokens,
        client: MockClient((request) async {
          hosts.add(request.url.host);
          return http.Response(
            request.url.host == 'open.er-api.com'
                ? ratesResponseBody
                : _keyedBody,
            200,
          );
        }),
      );

      await service.fetchRates();
      await tokens.write('abcdef123456');
      await service.fetchRates();

      expect(hosts, ['open.er-api.com', 'v6.exchangerate-api.com']);
    });
  });

  group('API key on the settings tab', () {
    testWidgets('a saved key is stored encrypted and never shown again', (
      tester,
    ) async {
      final store = await createStore();
      final tokens = MemoryTokenStore();
      await tester.binding.setSurfaceSize(const Size(360, 2000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(PocketApp(store: store, tokenStore: tokens));
      await tester.pumpAndSettle();
      await openTab(tester, AppStrings.tabSettings);

      final field = find.widgetWithText(TextField, AppStrings.apiKeyField);
      await tester.ensureVisible(field);
      expect(tester.widget<TextField>(field).obscureText, isTrue);

      await tester.enterText(field, 'abcdef123456');
      await tester.tap(find.byTooltip(AppStrings.save));
      await tester.pumpAndSettle();

      expect(await tokens.read(), 'abcdef123456');
      expect(find.text(AppStrings.apiKeySaved), findsOneWidget);
      expect(find.text('abcdef123456'), findsNothing);
      expect(find.byType(TextField), findsNothing);

      await tester.tap(find.byTooltip(AppStrings.apiKeyRemove));
      await tester.pumpAndSettle();

      expect(await tokens.read(), isNull);
      expect(find.widgetWithText(TextField, AppStrings.apiKeyField), findsOne);
    });

    testWidgets('a malformed key shows an error and is not stored', (
      tester,
    ) async {
      final store = await createStore();
      final tokens = MemoryTokenStore();
      await tester.binding.setSurfaceSize(const Size(360, 2000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(PocketApp(store: store, tokenStore: tokens));
      await tester.pumpAndSettle();
      await openTab(tester, AppStrings.tabSettings);

      final field = find.widgetWithText(TextField, AppStrings.apiKeyField);
      await tester.ensureVisible(field);
      await tester.enterText(field, 'bad key');
      await tester.tap(find.byTooltip(AppStrings.save));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.apiKeyInvalid), findsOneWidget);
      expect(await tokens.read(), isNull);
    });

    testWidgets('saving a key reloads the rates through the keyed endpoint', (
      tester,
    ) async {
      final store = await createStore();
      final tokens = MemoryTokenStore();
      final hosts = <String>[];
      final client = MockClient((request) async {
        hosts.add(request.url.host);
        return http.Response(
          request.url.host == 'open.er-api.com'
              ? ratesResponseBody
              : _keyedBody,
          200,
        );
      });
      await tester.binding.setSurfaceSize(const Size(360, 2000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        PocketApp(
          store: store,
          tokenStore: tokens,
          ratesService: ExchangeRateService(client: client, tokens: tokens),
        ),
      );
      await tester.pumpAndSettle();
      await openTab(tester, AppStrings.tabRates);
      expect(hosts, ['open.er-api.com']);

      await openTab(tester, AppStrings.tabSettings);
      final field = find.widgetWithText(TextField, AppStrings.apiKeyField);
      await tester.ensureVisible(field);
      await tester.enterText(field, 'abcdef123456');
      await tester.tap(find.byTooltip(AppStrings.save));
      await tester.pumpAndSettle();

      expect(hosts, ['open.er-api.com', 'v6.exchangerate-api.com']);
    });
  });
}
