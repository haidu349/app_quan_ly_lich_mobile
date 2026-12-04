import 'package:flutter_test/flutter_test.dart';
import 'package:quan_ly_lich/services/timetable_pages.dart';

void main() {
  group('dayNumber và dateOfDayNumber', () {
    test('đổi qua lại cho cùng một ngày', () {
      final d = DateTime(2026, 11, 18);
      expect(dateOfDayNumber(dayNumber(d)), d);
    });

    test('ngày thứ Hai làm mốc có số 0 và các thứ Hai chia hết cho 7', () {
      expect(dayNumber(DateTime(2000, 1, 3)), 0);
      expect(dayNumber(DateTime(2026, 11, 16)) % 7, 0); // 16/11/2026 là thứ Hai
    });
  });

  group('clampInt', () {
    test('kẹp vào khoảng', () {
      expect(clampInt(5, 0, 10), 5);
      expect(clampInt(-3, 0, 10), 0);
      expect(clampInt(99, 0, 10), 10);
    });

    test('khoảng ngược thì trả về cận dưới, không báo lỗi', () {
      expect(clampInt(5, 10, 2), 10);
    });
  });
}
