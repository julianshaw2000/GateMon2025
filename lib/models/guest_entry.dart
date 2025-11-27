import 'guest_status.dart';

class GuestEntry {
  final int? id;
  final String guestName;
  final String apartment;
  final int personCount;
  final GuestStatus status;
  final DateTime timestamp;

  const GuestEntry({
    this.id,
    required this.guestName,
    required this.apartment,
    required this.personCount,
    required this.status,
    required this.timestamp,
  });

  /// Creates a GuestEntry from a map.
  /// Status is normalized via GuestStatusUtils.fromRaw().
  factory GuestEntry.fromMap(Map<String, dynamic> map) {
    return GuestEntry(
      id: map['id'] as int?,
      guestName: map['guestName'] as String,
      apartment: map['apartment'] as String,
      personCount: map['personCount'] as int,
      status: GuestStatusUtils.fromRaw(map['status'] as String?),
      timestamp: DateTime.parse(map['timestamp'] as String),
    );
  }

  /// Converts GuestEntry to a map.
  /// Status is converted via GuestStatusUtils.toRaw().
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'guestName': guestName,
      'apartment': apartment,
      'personCount': personCount,
      'status': GuestStatusUtils.toRaw(status),
      'timestamp': timestamp.toIso8601String(),
    };
  }

  /// Creates a copy of this entry with updated fields.
  GuestEntry copyWith({
    int? id,
    String? guestName,
    String? apartment,
    int? personCount,
    GuestStatus? status,
    DateTime? timestamp,
  }) {
    return GuestEntry(
      id: id ?? this.id,
      guestName: guestName ?? this.guestName,
      apartment: apartment ?? this.apartment,
      personCount: personCount ?? this.personCount,
      status: status ?? this.status,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}


