/// Result summary returned after restoring a local JSON backup.
class BackupRestoreSummary {
  const BackupRestoreSummary({
    required this.playersCount,
    required this.competitionsCount,
    required this.matchesCount,
  });

  final int playersCount;
  final int competitionsCount;
  final int matchesCount;
}

/// Offline-only local JSON backup export and validated restore contract.
abstract interface class BackupRepository {
  /// Exports all local user data as a versioned JSON string.
  Future<String> exportToJson();

  /// Validates and restores a local backup JSON payload inside a single transaction.
  /// Throws [DomainValidationException] if the payload is malformed or unsupported.
  Future<BackupRestoreSummary> restoreFromJson(String jsonPayload);
}
