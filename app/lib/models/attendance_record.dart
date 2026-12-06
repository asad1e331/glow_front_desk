/// One staff member's attendance for one day.
/// `checkIn` / `checkOut` are nullable on purpose: absent staff have neither.
class AttendanceRecord {
  final int id;
  final int staffId;
  final String date; // YYYY-MM-DD
  final String? checkIn; // HH:mm
  final String? checkOut; // HH:mm
  final String status; // present | late | absent | unknown

  const AttendanceRecord({
    required this.id,
    required this.staffId,
    required this.date,
    this.checkIn,
    this.checkOut,
    this.status = 'unknown',
  });

  /// Safe against missing keys, nulls and wrong types.
  factory AttendanceRecord.fromJson(Map<String, dynamic>? json) {
    final j = json ?? const <String, dynamic>{};
    final checkIn = _asString(j['checkIn']);
    return AttendanceRecord(
      id: _asInt(j['id']) ?? 0,
      staffId: _asInt(j['staffId']) ?? 0,
      date: _asString(j['date']) ?? '',
      checkIn: checkIn,
      checkOut: _asString(j['checkOut']),
      // Missing status: infer from checkIn so the UI still shows something sensible.
      status: _asString(j['status']) ?? (checkIn != null ? 'present' : 'unknown'),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'staffId': staffId,
        'date': date,
        'checkIn': checkIn,
        'checkOut': checkOut,
        'status': status,
      };

  /// Body for POST /attendance/checkin
  Map<String, dynamic> toCheckInRequest() => {
        'staffId': staffId,
        if (date.isNotEmpty) 'date': date,
        if (checkIn != null) 'checkIn': checkIn,
      };
}

int? _asInt(Object? v) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v);
  return null;
}

String? _asString(Object? v) {
  if (v == null) return null;
  final s = v.toString().trim();
  return s.isEmpty ? null : s;
}
