import 'package:flutter_test/flutter_test.dart';
import 'package:glow_front_desk/models/attendance_record.dart';
import 'package:glow_front_desk/models/staff.dart';

void main() {
  group('AttendanceRecord.fromJson', () {
    test('parses a complete record', () {
      final r = AttendanceRecord.fromJson({
        'id': 1,
        'staffId': 3,
        'date': '2026-12-05',
        'checkIn': '10:03',
        'checkOut': '17:59',
        'status': 'present',
      });
      expect(r.staffId, 3);
      expect(r.checkIn, '10:03');
      expect(r.status, 'present');
    });

    test('missing field (checkOut + status) gives safe defaults, no crash', () {
      final r = AttendanceRecord.fromJson({
        'id': 2,
        'staffId': 4,
        'date': '2026-12-05',
        'checkIn': '10:05',
      });
      expect(r.checkOut, isNull); // safe default for missing value
      expect(r.status, 'present'); // inferred from checkIn
    });

    test('record with no checkIn and no status is "unknown"', () {
      final r = AttendanceRecord.fromJson({'id': 3, 'staffId': 5, 'date': '2026-12-05'});
      expect(r.checkIn, isNull);
      expect(r.status, 'unknown');
    });

    test('wrong types and empty map do not throw', () {
      final r = AttendanceRecord.fromJson({'id': '7', 'staffId': 'x', 'checkIn': 5});
      expect(r.id, 7);
      expect(r.staffId, 0);
      expect(AttendanceRecord.fromJson({}).date, '');
      expect(AttendanceRecord.fromJson(null).id, 0);
    });

    test('toJson round-trips', () {
      final r = AttendanceRecord.fromJson({
        'id': 1,
        'staffId': 3,
        'date': '2026-12-05',
        'checkIn': '10:03',
        'checkOut': null,
        'status': 'late',
      });
      expect(AttendanceRecord.fromJson(r.toJson()).toJson(), r.toJson());
    });
  });

  group('Staff.fromJson', () {
    test('missing name/role/active fall back to safe defaults', () {
      final s = Staff.fromJson({'id': 9});
      expect(s.name, 'Unknown');
      expect(s.role, 'unknown');
      expect(s.phone, isNull);
      expect(s.active, true);
    });

    test('parses a full record', () {
      final s = Staff.fromJson({
        'id': 3,
        'name': 'Sana Rehman',
        'role': 'stylist',
        'phone': '0300-1333333',
        'email': 'sana@glow-sample.invalid',
        'active': false,
      });
      expect(s.name, 'Sana Rehman');
      expect(s.active, false);
    });
  });
}
