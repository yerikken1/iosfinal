/// Whether money came in or went out.
enum EntryKind {
  expense,
  income;

  /// Data saved before income existed has no kind, so it reads as expense.
  static EntryKind fromName(Object? name) =>
      name == income.name ? income : expense;
}
