enum GuestStatus {
  beach,
  condo,
}

class GuestStatusUtils {
  /// Normalizes any input string into either beach or condo.
  /// Never returns any other status.
  ///
  /// Mapping:
  /// - "IN", "BEACH", "ENTER" → beach
  /// - "OUT", "CONDO", "EXIT" → condo
  /// - null, "", "invalid" → default → beach
  static GuestStatus fromRaw(String? value) {
    if (value == null || value.isEmpty) {
      return GuestStatus.beach;
    }

    final normalized = value.toUpperCase().trim();

    switch (normalized) {
      case 'IN':
      case 'BEACH':
      case 'ENTER':
        return GuestStatus.beach;
      case 'OUT':
      case 'CONDO':
      case 'EXIT':
        return GuestStatus.condo;
      default:
        // Default to beach for any invalid input
        return GuestStatus.beach;
    }
  }

  /// Converts GuestStatus to raw string format.
  /// Always returns 'BEACH' or 'CONDO'.
  static String toRaw(GuestStatus status) {
    switch (status) {
      case GuestStatus.beach:
        return 'BEACH';
      case GuestStatus.condo:
        return 'CONDO';
    }
  }
}


