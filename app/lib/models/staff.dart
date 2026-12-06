/// A salon staff member. Parsing never throws on missing or wrong-typed fields:
/// every field falls back to a safe default so one bad record cannot break the screen.
class Staff {
  final int id;
  final String name;
  final String role;
  final String? phone;
  final String? email;
  final bool active;

  const Staff({
    required this.id,
    required this.name,
    required this.role,
    this.phone,
    this.email,
    this.active = true,
  });

  factory Staff.fromJson(Map<String, dynamic>? json) {
    final j = json ?? const <String, dynamic>{};
    return Staff(
      id: _asInt(j['id']) ?? 0,
      name: _asString(j['name']) ?? 'Unknown',
      role: _asString(j['role']) ?? 'unknown',
      phone: _asString(j['phone']),
      email: _asString(j['email']),
      active: j['active'] is bool ? j['active'] as bool : true,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'role': role,
        'phone': phone,
        'email': email,
        'active': active,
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
