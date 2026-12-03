/// Which shelf of "My List" an entry sits on.
///
/// Stored in the database by [name] (e.g. `"watching"`), so renaming a value
/// would need a migration.
enum WatchStatus {
  watching('Watching'),
  planned('Planned'),
  completed('Completed');

  const WatchStatus(this.label);

  /// Text shown in the UI.
  final String label;
}
