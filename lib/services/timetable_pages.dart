// Bảng giờ lật trang theo ngày. Mỗi ngày được đánh một số tính từ một ngày
// thứ Hai làm mốc; chế độ tuần dùng cùng số này nhưng hiện nhiều ngày một lúc.
final DateTime _epochUtc = DateTime.utc(2000, 1, 3); // một ngày thứ Hai

// Số thứ tự của ngày (dùng UTC để không bị lệch giờ mùa hè)
int dayNumber(DateTime d) =>
    DateTime.utc(d.year, d.month, d.day).difference(_epochUtc).inDays;

DateTime dateOfDayNumber(int n) => DateTime(2000, 1, 3 + n);

// Kẹp số nguyên vào [lo, hi]; nếu hi < lo thì trả về lo (không báo lỗi)
int clampInt(int v, int lo, int hi) {
  if (hi < lo) return lo;
  return v < lo ? lo : (v > hi ? hi : v);
}