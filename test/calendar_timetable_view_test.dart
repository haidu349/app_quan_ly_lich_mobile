import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quan_ly_lich/models/event.dart';
import 'package:quan_ly_lich/widgets/calendar_timetable.dart';

// Chế độ tuần hiện 4 ngày một lúc và cuộn ngang tự do; chế độ ngày thụt lề.
void main() {
  final monday = DateTime(2026, 12, 7); // một thứ Hai
  // Đặt lịch ở giờ hiện tại để bảng không cuộn khối ra khỏi màn hình khi test
  final hour = DateTime.now().hour.clamp(1, 22);
  final event = Event(
    id: 1,
    name: 'Họp nhóm',
    start: DateTime(2026, 12, 7, hour),
    end: DateTime(2026, 12, 7, hour + 1),
    location: 'Phòng A',
  );

  Future<void> pump(
    WidgetTester tester,
    TimetableMode mode, {
    ValueChanged<DateTime>? onAnchorChanged,
  }) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CalendarTimetable(
            mode: mode,
            anchorDay: monday,
            events: [event],
            colorOf: (_) => Colors.blue,
            hasConflict: (_) => false,
            isPast: (_) => false,
            onAnchorChanged: onAnchorChanged ?? (_) {},
            onEventChanged: (_, _, _) async {},
            onOpenEvent: (_) {},
            onCreate: (_, _) async {},
            onDeleteEvent: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('tuần: 4 cột, mỗi khối rộng 1/4 bề rộng', (tester) async {
    await pump(tester, TimetableMode.week);

    // Bề rộng cột = (800 - 40 cột giờ) / 4 ngày
    const colW = (800 - 40) / 4;
    final size = tester.getSize(find.byKey(const ValueKey('ev_1')));
    expect(size.width, closeTo(colW - 4, 0.5)); // trừ lề 2 mỗi bên
  });

  testWidgets('ngày: khối thụt vào, không chạm viền', (tester) async {
    await pump(tester, TimetableMode.day);

    final rect = tester.getRect(find.byKey(const ValueKey('ev_1')));
    expect(rect.left, greaterThan(40 + 8)); // cách cột giờ
    expect(rect.right, lessThan(800 - 8)); // không chạm mép phải
  });

  testWidgets('tuần: cuộn ngang đổi ngày đang xem', (tester) async {
    DateTime? anchor;
    await pump(tester, TimetableMode.week, onAnchorChanged: (d) => anchor = d);
    expect(anchor, isNull); // chưa cuộn thì không báo

    await tester.drag(find.byType(CalendarTimetable), const Offset(-200, 0));
    await tester.pumpAndSettle();

    expect(anchor, isNotNull);
    expect(anchor!.isAfter(monday), isTrue);
  });

  testWidgets('chạm ô trống tạo lịch nháp đúng giờ', (tester) async {
    await pump(tester, TimetableMode.week);

    // Ngay dưới khối có sẵn là ô trống kế tiếp, cùng cột
    final r = tester.getRect(find.byKey(const ValueKey('ev_1')));
    await tester.tapAt(Offset(r.center.dx, r.bottom + 24));
    await tester.pumpAndSettle();

    expect(find.text('Lịch mới'), findsOneWidget);
    final next = (hour + 1).toString().padLeft(2, '0');
    expect(find.textContaining('$next:00'), findsWidgets);
  });

  testWidgets('chạm trúng lịch thì chọn lịch đó, không tạo mới', (tester) async {
    await pump(tester, TimetableMode.week);

    // Khối lịch là IgnorePointer; chạm được xử lý ở lớp trang bên dưới
    await tester.tapAt(tester.getRect(find.byKey(const ValueKey('ev_1'))).center);
    await tester.pumpAndSettle();

    expect(find.text('Lịch mới'), findsNothing);
    expect(find.text('Họp nhóm'), findsWidgets); // hiện ở thanh hành động
  });
}
