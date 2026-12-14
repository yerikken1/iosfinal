# Money & Currency Bug Fixes Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Remove every path by which Pocket silently shows, stores or sums a wrong amount, with the currency handling fixed first.

**Architecture:** Fixes stay inside the existing layers: input/format rules in `core/utils/formatters.dart`, invariants in `FinanceProvider`, and dialogs/forms only surface what the provider enforces. No new packages, no new state objects, JSON storage format unchanged (amounts stay `double` in JSON, always with at most 2 decimals).

**Tech Stack:** Flutter (Material 3), Provider, shared_preferences, flutter_test. Baseline before any change: `flutter analyze` clean, `flutter test` 60/60 green.

**Spec:** This document, section "Decisions" below (answers given by the owner on 2026-12-15). No separate spec exists; `PROJECT_BRIEF.md` is Milestone 1 only and the app has outgrown it.

## Decisions (from the owner)

| # | Question | Decision |
|---|---|---|
| D1 | Change currency of a card that has expenses | **Forbidden** while the card has expenses |
| D2 | Move expenses to a card of another currency on card delete | **Allowed to any card**; if currencies differ, amounts are **converted at a rate the user types** (no network, no built-in rate table) |
| D3 | Precision | **Round to 2 decimals at input**; sum in integer cents. Storage format unchanged |
| D4 | Future dates | **Forbidden** after today. Already-saved future expenses stay visible in the list |

Conversion rule (my default, change if wrong): rate means "1 unit of the source card's currency = *rate* units of the target card's currency"; each expense is converted and rounded to 2 decimals **individually**, so a converted total can differ from `convert(total)` by a few cents.

## Global Constraints

- `flutter analyze` reports no issues and `flutter test` is fully green after every task.
- No third-party packages added to `pubspec.yaml`.
- UI strings live in `lib/core/constants/app_strings.dart` (Kazakh, like the existing ones); no inline literals in widgets.
- Money values stay `double` in models and JSON; the only place that creates a money `double` from user text is `parseAmount`.
- Commit per task. This repo's convention (see memory): no `Co-Authored-By` trailer for Claude; author name `Aidana Yerkengazina`.

## Verified bugs (what the plan fixes)

Checked by reading the code and, for B1–B4, by running `parseAmount`/`formatMoney` (probe script, output quoted).

| ID | Severity | Where | Problem |
|---|---|---|---|
| B1 | **High** | `expense_form_screen.dart:164`, `formatters.dart:87` | Validator is `amount == null \|\| amount <= 0`. `NaN <= 0` is false, so `NaN` passes. `Infinity`, `1e308` and `1e5` also pass. `formatMoney(double.infinity)` renders `In fin ity,Infinity ₸`; one NaN/Infinity expense poisons every total it is summed into |
| B2 | **High** | `card_form_screen.dart:64`, `finance_provider.dart:99` | Changing the currency of a card with expenses relabels all old amounts without conversion (500 ₸ becomes 500 $) |
| B3 | **High** | `finance_provider.dart:110`, `delete_card_dialog.dart:94` | "Move expenses to card X" ignores X's currency: amounts are relabelled, not converted |
| B4 | Medium | `parseAmount` + `formatMoney` | Amounts keep unlimited decimals: `10.999` is stored as 10.999 but shown as `11 ₸`; two such expenses show `11 + 11 = 22` while the sum is 21.998. Sums drift (`0.1`×10 = `0.9999999999999999`). `formatMoney(-0.001)` returns `-0 ₸` |
| B5 | Medium | `expense_form_screen.dart:77`, `stats_controller.dart:35`, `cards_screen.dart:94` | Date picker allows +365 days, but Statistics cannot page into future months and "this month" ignores them: such expenses are in the list but in no total or chart |
| B6 | Medium | `expense_form_screen.dart:73` | Editing an already-saved future-dated expense passes `initialDate > lastDate` to `showDatePicker` once B5 is fixed (assertion error). Must be clamped as part of B5 |
| B7 | Medium | `local_store.dart:78-91` | One malformed item makes the whole list `null` → `[]`; the next save overwrites storage: total silent data loss. Corrupt `categories` makes defaults with new ids, orphaning every expense |
| B8 | Medium | `expense_tile.dart`, `expenses_screen.dart:160`, `card_detail_screen.dart:169` | An expense whose category (or card) cannot be resolved is rendered as `SizedBox.shrink()` — invisible, but still counted by `FinanceProvider.totalsByCurrency`, so the list and the totals disagree |
| B9 | Low | `finance_provider.dart:195` | `List.sort` is not stable and the date picker returns midnight, so expenses on the same day change order between saves |
| B10 | Low | `expense_form_screen.dart:143-170` | Amount field does not show a currency; switching the card in the dropdown silently changes the unit of the number already typed |

Not planned (noted): saves are `unawaited` with no error handling (a full web storage quota fails silently); duplicate category names are allowed; `pubspec.yaml` uses Provider/fl_chart while `PROJECT_BRIEF.md` §3 forbids it — confirm with the course requirements if this is still graded as Milestone 1.

## Review Focus

1. Amount text that is not a plain decimal (`NaN`, `Infinity`, `1e5`, `-5`, `0`, `0,004`, `''`) — rejected with the existing invalid-amount message, never stored.
2. Amount at the upper bound (`999 999 999 999,99`) — accepted and does not overflow `ExpenseTile` at 360 px width; one cent more is rejected.
3. Card with expenses opened for editing — currency visibly locked, other fields still editable.
4. Delete card → move to a different-currency card — nothing is deleted or moved until a valid rate is confirmed; cancel leaves data untouched.
5. Storage with one broken expense among valid ones — valid ones survive and are not overwritten by an empty list.

---

### Task 1: Strict amount parsing, rounding and limits (B1, B4, B10-parser part)

**Files:**
- Modify: `lib/core/utils/formatters.dart`, `lib/core/constants/app_constants.dart`, `lib/core/constants/app_strings.dart`
- Test: `test/core/formatters_test.dart`

**Interfaces:**
- Produces: `double? parseAmount(String input)` — null unless `input`, after removing whitespace, matches `^\d+([.,]\d*)?$|^[.,]\d+$`; returns the value rounded **half-up** to 2 decimals, computed from the digits (not via `double * 100`), and null if the result is `<= 0` or `> AppConstants.maxAmount`.
- Produces: `AppConstants.maxAmount = 999999999999.99`.
- Produces: `formatMoney` never prints a minus sign when the rounded value is zero.

- [ ] **Step 1: Write the failing tests** in `test/core/formatters_test.dart` (replace the old `parseAmount` test):

```dart
test('parseAmount accepts plain decimals with comma, dot and spaces', () {
  expect(parseAmount('12 500,50'), 12500.5);
  expect(parseAmount('3.5'), 3.5);
  expect(parseAmount('.5'), 0.5);
  expect(parseAmount('5.'), 5);
});
test('parseAmount rounds half up to 2 decimals', () {
  expect(parseAmount('10.999'), 11);
  expect(parseAmount('1.005'), 1.01);
  expect(parseAmount('2.675'), 2.68);
});
test('parseAmount rejects non-plain, non-positive and too large input', () {
  for (final bad in ['NaN', 'Infinity', '1e5', '1e308', '+5', '-5', '0',
      '0,004', '', ' ', 'abc', '1.234,56', '1,234.56', '1_000']) {
    expect(parseAmount(bad), isNull, reason: bad);
  }
  expect(parseAmount('999999999999,99'), 999999999999.99);
  expect(parseAmount('1000000000000'), isNull);
});
test('formatMoney shows no minus for a value that rounds to zero', () {
  expect(formatMoney(-0.001), '0 ₸');
  expect(formatMoney(-5), '-5 ₸');
});
```

- [ ] **Step 2: Run** `flutter test test/core/formatters_test.dart` — Expected: FAIL (`NaN`, `1e5`, `1.005`, `-0.001` cases).
- [ ] **Step 3: Implement** `parseAmount` and the `formatMoney` zero-sign rule in `formatters.dart`; add `AppConstants.maxAmount`. Approach: validate with the regex, split on the first `,`/`.`, round on the third fractional digit (`>= 5` → up), build integer cents, return `cents / 100`.
- [ ] **Step 4: Point the form validator at the same function.** In `expense_form_screen.dart` the `validator` becomes `parseAmount(value ?? '') == null ? AppStrings.invalidAmount : null` (the `<= 0` check now lives in the parser). Add an `AppStrings.amountTooLarge` message shown when the text parses as a plain decimal but exceeds the limit (the validator may re-check with a second helper `bool isAmountTooLarge(String)` exported from `formatters.dart`).
- [ ] **Step 5: Run** `flutter test` — Expected: all green. `flutter analyze` — no issues.
- [ ] **Step 6: Commit** `git commit -m "fix: strict amount parsing with 2-decimal rounding and upper limit"`

### Task 2: Sum money in integer cents (B4)

**Files:**
- Modify: `lib/core/utils/formatters.dart` (or new `lib/core/utils/money.dart` if `formatters.dart` passes ~150 lines), `lib/providers/finance_provider.dart`, `lib/services/analytics_service.dart`
- Test: `test/services/analytics_service_test.dart`, `test/providers/finance_provider_test.dart`

**Interfaces:**
- Produces: `double sumMoney(Iterable<double> amounts)` — sums as `(a * 100).round()` integer cents, returns `cents / 100`.
- Consumes: used by `FinanceProvider.totalsByCurrency`, `AnalyticsService.summarize` (`fullTotal`, `selectedTotal`, per-category amounts) and `AnalyticsService.monthTotal`.

- [ ] **Step 1: Write failing tests:** ten expenses of `0.1` in one month → `AnalyticsService.monthTotal` equals exactly `1.0` and `summarize(...).fullTotal == 1.0`; `FinanceProvider.totalsByCurrency` of the same ten expenses is `{'KZT': 1.0}`; `sumMoney([0.1, 0.2]) == 0.3`.
- [ ] **Step 2: Run** the three files — Expected: FAIL (`0.9999999999999999`).
- [ ] **Step 3: Implement** `sumMoney` and replace the `+=`/`update(... sum + amount)` accumulations in the three places with it (collect the amounts per bucket, then `sumMoney`).
- [ ] **Step 4: Run** `flutter test` — Expected: all green.
- [ ] **Step 5: Commit** `git commit -m "fix: sum amounts in integer cents"`

### Task 3: Lock card currency once it has expenses (B2, D1)

**Files:**
- Modify: `lib/providers/finance_provider.dart`, `lib/features/cards/card_form_screen.dart`, `lib/core/constants/app_strings.dart`
- Test: `test/providers/finance_provider_test.dart`, `test/features/app_flow_test.dart`

**Interfaces:**
- Produces: `bool FinanceProvider.canChangeCurrency(String cardId)` — true when the card has no expenses.
- Produces: `bool FinanceProvider.updateCard(BankCard card)` — now returns `false` and changes nothing when `card.currency` differs from the stored card's currency and `canChangeCurrency` is false; returns `false` also when the card id is not found; otherwise saves and returns `true`.

- [ ] **Step 1: Write failing tests:** (provider) card with one expense → `updateCard(card.copyWith(currency: 'USD'))` returns `false` and the stored currency is still `KZT`; renaming the same card returns `true`; a card without expenses can change currency. (widget, in `app_flow_test.dart`) open the edit form of a card that has an expense → the currency dropdown is disabled and the helper text `AppStrings.currencyLockedHint` is visible; for a card without expenses it is enabled.
- [ ] **Step 2: Run** both files — Expected: FAIL.
- [ ] **Step 3: Implement** the provider guard, and in `CardFormScreen` set `DropdownButtonFormField.onChanged: null` plus `decoration.helperText` when editing a card with `!canChangeCurrency`. Existing callers ignoring the new `bool` stay valid.
- [ ] **Step 4: Run** `flutter test` — Expected: all green.
- [ ] **Step 5: Commit** `git commit -m "fix: forbid changing currency of a card that has expenses"`

### Task 4: Convert expenses when moving to a card of another currency (B3, D2)

**Files:**
- Modify: `lib/providers/finance_provider.dart`, `lib/features/cards/delete_card_dialog.dart`, `lib/core/constants/app_strings.dart`, `lib/core/utils/formatters.dart` (`parseRate`)
- Test: `test/providers/finance_provider_test.dart`, `test/features/app_flow_test.dart`, `test/core/formatters_test.dart`

**Interfaces:**
- Produces: `double? parseRate(String input)` — plain decimal with comma or dot, up to 6 decimals, `> 0` and `<= 1000000`; otherwise null. No rounding of the rate.
- Produces: `double convertAmount(double amount, double rate)` — `amount * rate` rounded half-up to 2 decimals, via integer cents.
- Produces: `void FinanceProvider.deleteCard(String cardId, {String? moveToCardId, double? rate})`. Behaviour: delete with `moveToCardId == null` unchanged; move to a card of the **same** currency ignores `rate`; move to a card of a **different** currency requires `rate` (throws `ArgumentError` when it is null or `<= 0`, and changes nothing) and replaces each moved expense's `amount` with `convertAmount(amount, rate)`.

- [ ] **Step 1: Write failing tests:** (provider) a KZT card with expenses `1000` and `250,5`, moved to a USD card with `rate: 0.002` → the USD card's expenses are `2` and `0.5` (`250.5*0.002 = 0.501` → `0.5`), the source card is gone; same-currency move leaves amounts untouched and accepts `rate: null`; different currency with `rate: null` throws and both cards and all expenses are unchanged. (formatters) `parseRate('0,002') == 0.002`, `parseRate('0') == null`, `parseRate('1e3') == null`, `parseRate('0.0000001') == null`, `convertAmount(1000, 0.002) == 2`. (widget) in the delete dialog choose "move", pick a card with another currency → the rate field appears with the label "1 KZT = ? USD"; the Delete button is disabled until a valid rate is typed; Cancel leaves the card and its expenses in place.
- [ ] **Step 2: Run** the three files — Expected: FAIL.
- [ ] **Step 3: Implement** `parseRate`, `convertAmount` and the `deleteCard` change; in `_DeleteCardDialogState` show a rate `TextField` only when `_move` and the chosen target's currency differs, and return `_DeleteChoice(moveToCardId, rate)`; `deleteCardWithConfirm` passes `rate` through. Also show the converted preview of the card's month-independent total (`convertAmount(sum, rate)` formatted in the target currency) under the field so the user sees the effect before confirming.
- [ ] **Step 4: Run** `flutter test` — Expected: all green.
- [ ] **Step 5: Commit** `git commit -m "fix: convert expenses by a user-entered rate when moving across currencies"`

### Task 5: No future dates, stable order (B5, B6, B9, D4)

**Files:**
- Modify: `lib/features/expenses/expense_form_screen.dart`, `lib/providers/finance_provider.dart`
- Test: `test/features/app_flow_test.dart`, `test/providers/finance_provider_test.dart`

**Interfaces:**
- Produces: the date picker's `lastDate` is today (date only); `initialDate` is `min(_date, lastDate)`. An existing future-dated expense can still be opened and saved; its date is shown unchanged until the user picks another.
- Produces: expense ordering `date` descending, ties broken by `id` descending (ids start with a microsecond timestamp, so later-created first), in the single sort in `_saveExpenses` and in the constructor.

- [ ] **Step 1: Write failing tests:** (provider) three expenses added with the same date appear newest-created first, and the order is identical after re-creating the provider from the same store; (widget) opening the expense form for an expense dated tomorrow does not throw and shows its date, opening the picker shows no selectable day after today (tap `Today` in picker and save works).
- [ ] **Step 2: Run** — Expected: FAIL.
- [ ] **Step 3: Implement** the picker bounds and the tie-break comparator (one shared `int _compare(Expense a, Expense b)` used by both sort sites).
- [ ] **Step 4: Run** `flutter test` — Expected: all green.
- [ ] **Step 5: Commit** `git commit -m "fix: forbid future expense dates and keep same-day order stable"`

### Task 6: Survive broken storage and never hide an expense (B7, B8)

**Files:**
- Modify: `lib/data/storage/local_store.dart`, `lib/features/shared/expense_tile.dart`, `lib/features/expenses/expenses_screen.dart`, `lib/features/cards/card_detail_screen.dart`, `lib/core/constants/app_strings.dart`
- Test: `test/providers/finance_provider_test.dart` (persistence group), new `test/data/local_store_test.dart`

**Interfaces:**
- Produces: `LocalStore._readList` decodes item by item: an item that throws is skipped; if the whole string is not a JSON list the result is `null` as before. Valid items are never dropped because of a bad neighbour.
- Produces: `ExpenseTile` accepts `ExpenseCategory? category` and `BankCard? card`; a missing category renders as `AppStrings.uncategorized` with the fallback icon/color, a missing card renders the amount with `AppConstants.defaultCurrency`. The three call sites stop returning `SizedBox.shrink()`.

- [ ] **Step 1: Write failing tests:** (store) `expenses` JSON with 3 valid items and 1 item missing `amount` → `loadExpenses()` returns the 3 valid ones; garbage string → empty list. (widget) an expense whose `categoryId` does not exist is visible in the expenses list as "Without category" with its amount, and the list total includes it.
- [ ] **Step 2: Run** — Expected: FAIL.
- [ ] **Step 3: Implement** the tolerant decode and the nullable tile parameters.
- [ ] **Step 4: Run** `flutter test` — Expected: all green; `flutter analyze` clean.
- [ ] **Step 5: Commit** `git commit -m "fix: tolerate corrupt stored items and show expenses with unknown category"`

### Task 7: Show the currency next to the amount field (B10)

**Files:**
- Modify: `lib/features/expenses/expense_form_screen.dart`
- Test: `test/features/app_flow_test.dart`

**Interfaces:**
- Produces: the amount `TextFormField` has `suffixText` equal to `Currency.symbolOf(card.currency)` of the currently selected card, updated when the card dropdown changes.

- [ ] **Step 1: Write failing test:** form with a KZT and a USD card; the field shows `₸`; after selecting the USD card it shows `$`.
- [ ] **Step 2: Run** — Expected: FAIL.
- [ ] **Step 3: Implement** the suffix from `finance.cardById(_cardId)`.
- [ ] **Step 4: Run** `flutter test` and `flutter analyze` — Expected: all green / no issues.
- [ ] **Step 5: Commit** `git commit -m "fix: show the card currency next to the amount field"`

### Task 8: Final check

- [ ] `flutter analyze` and `flutter test` green.
- [ ] Layout check at 360 px width with one expense of `999 999 999 999,99` in the expense list, the card detail and the statistics banner: no overflow (add to `test/features/layout_test.dart` if it is not already covered by Task 1's Review Focus).
- [ ] Manual smoke on the web build: add card → add expense `10,999` → shows `11 ₸`; try `NaN`, `1e5`, `0` → rejected; edit card currency → locked; delete card moving to a USD card with rate → amounts converted.

## Self-review

- **Spec coverage:** D1 → Task 3, D2 → Task 4, D3 → Tasks 1–2, D4 → Task 5; every bug B1–B10 maps to a task (B1/B4 T1+T2, B2 T3, B3 T4, B5/B6/B9 T5, B7/B8 T6, B10 T1+T7).
- **Order matters:** Task 1 before Task 4 (`parseRate` and `convertAmount` reuse the integer-cent rounding); Task 2 before Task 4 (the preview total uses `sumMoney`).
- **Known risk:** existing stored amounts with more than 2 decimals are not migrated; they display rounded but sum exactly (to cents) after Task 2. Acceptable for a local, single-user dataset; say so if a migration is wanted.
