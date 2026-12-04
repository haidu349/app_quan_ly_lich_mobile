import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quan_ly_lich/models/event.dart';
import 'package:quan_ly_lich/providers/app_data.dart';
import 'package:quan_ly_lich/screens/bulk_reschedule_screen.dart';
import 'package:quan_ly_lich/screens/event_actions.dart';
import 'package:quan_ly_lich/utils/format.dart';
import 'package:quan_ly_lich/widgets/calendar_timetable.dart';

enum CalendarMode { day, week }

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  CalendarMode _mode = CalendarMode.week;
  DateTime _selectedDay = _dateOnly(DateTime.now());
  bool _selecting = false; // đang chọn một khối trên bảng giờ

  void _setMode(CalendarMode m) {
    setState(() {
      _selecting = false;
      _mode = m;
    });
  }

  void _goToday() {
    setState(() => _selectedDay = _dateOnly(DateTime.now()));
  }

  // Chuyển sang tuần trước/sau: dịch đúng 7 ngày nên giữ nguyên thứ đang xem
  void _shiftWeek(int dir) {
    setState(() {
      _selectedDay = _selectedDay.add(Duration(days: 7 * dir));
    });
  }

  Future<void> _jumpToDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDay,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    setState(() => _selectedDay = _dateOnly(picked));
  }

  String _headerTitle() {
    switch (_mode) {
      case CalendarMode.day:
        return formatDayHeader(_selectedDay);
      case CalendarMode.week:
        final monday = _selectedDay.subtract(
          Duration(days: _selectedDay.weekday - 1),
        );
        final sunday = monday.add(const Duration(days: 6));
        return 'Tuần ${monday.day}/${monday.month} - ${sunday.day}/${sunday.month}';
    }
  }

  // Sau khi dời hoặc đổi giờ trên bảng: chỉ lưu, không hiện thông báo
  Future<void> _onEventChanged(Event old, DateTime start, DateTime end) {
    return context.read<AppData>().updateEvent(
      old.copyWith(start: start, end: end),
    );
  }

  Future<void> _deleteEvent(Event e) async {
    final ok = await confirmDeleteEvent(context, e);
    if (ok && mounted) deleteEventAndNotify(context, e);
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 12, 4),
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: _jumpToDate,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 6,
                    horizontal: 4,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          _headerTitle(),
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const Icon(Icons.arrow_drop_down),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SegmentedButton<CalendarMode>(
            showSelectedIcon: false,
            style: const ButtonStyle(visualDensity: VisualDensity.compact),
            segments: const [
              ButtonSegment(value: CalendarMode.day, label: Text('Ngày')),
              ButtonSegment(value: CalendarMode.week, label: Text('Tuần')),
            ],
            selected: {_mode},
            onSelectionChanged: (s) => _setMode(s.first),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppData>();
    final isDay = _mode == CalendarMode.day;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lịch'),
        actions: [
          if (_mode == CalendarMode.week) ...[
            IconButton(
              icon: const Icon(Icons.chevron_left),
              tooltip: 'Tuần trước',
              onPressed: () => _shiftWeek(-1),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              tooltip: 'Tuần sau',
              onPressed: () => _shiftWeek(1),
            ),
          ],
          IconButton(
            icon: const Icon(Icons.event_repeat),
            tooltip: 'Dời lịch hàng loạt',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const BulkRescheduleScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.today),
            tooltip: 'Về hôm nay',
            onPressed: _goToday,
          ),
        ],
      ),
      body: data.loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: CalendarTimetable(
                    key: ValueKey(isDay ? 'timetable_day' : 'timetable_week'),
                    mode: isDay ? TimetableMode.day : TimetableMode.week,
                    anchorDay: _selectedDay,
                    events: data.events,
                    colorOf: (e) => data.labelOf(e)?.colorValue ?? Colors.grey,
                    hasConflict: data.hasConflict,
                    isPast: data.isPast,
                    onAnchorChanged: (d) => setState(() => _selectedDay = d),
                    onDayTap: (d) => setState(() => _selectedDay = d),
                    onEventChanged: _onEventChanged,
                    onOpenEvent: (e) => openEventForm(context, event: e),
                    onCreate: (s, e) =>
                        openEventForm(context, initialStart: s, initialEnd: e),
                    onDeleteEvent: _deleteEvent,
                    onSelectionChanged: (v) => setState(() => _selecting = v),
                  ),
                ),
              ],
            ),
      // Đang chọn khối thì ẩn nút "+" để không đè lên thanh hành động
      floatingActionButton: _selecting
          ? null
          : FloatingActionButton(
              heroTag:
                  'calendar_fab', // tránh trùng tag với nút "+" của Danh sách
              onPressed: () =>
                  openEventForm(context, initialDate: _selectedDay),
              child: const Icon(Icons.add),
            ),
    );
  }
}
