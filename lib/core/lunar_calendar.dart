import 'dart:math' as math;
import '../models/models.dart';

class LunarCalendarEngine {
  static const List<String> canList = [
    'Giáp', 'Ất', 'Bính', 'Đinh', 'Mậu',
    'Kỷ', 'Canh', 'Tân', 'Nhâm', 'Quý',
  ];

  static const List<String> chiList = [
    'Tý', 'Sửu', 'Dần', 'Mão', 'Thìn', 'Tị',
    'Ngọ', 'Mùi', 'Thân', 'Dậu', 'Tuất', 'Hợi',
  ];

  static const List<String> chiAnimals = [
    'Chuột', 'Trâu', 'Hổ', 'Mèo', 'Rồng', 'Rắn',
    'Ngựa', 'Dê', 'Khỉ', 'Gà', 'Chó', 'Lợn',
  ];

  static const List<String> chiEmojis = [
    '🐭', '🐮', '🐯', '🐱', '🐲', '🐍',
    '🐴', '🐐', '🐵', '🐔', '🐶', '🐷',
  ];

  static const List<String> weekdayNames = [
    'Thứ Hai', 'Thứ Ba', 'Thứ Tư', 'Thứ Năm',
    'Thứ Sáu', 'Thứ Bảy', 'Chủ Nhật',
  ];

  static const List<String> lunarMonthNames = [
    '', 'Tháng Giêng', 'Tháng Hai', 'Tháng Ba', 'Tháng Tư',
    'Tháng Năm', 'Tháng Sáu', 'Tháng Bảy', 'Tháng Tám',
    'Tháng Chín', 'Tháng Mười', 'Tháng Mười Một', 'Tháng Chạp',
  ];

  static const List<String> hourRanges = [
    '23h-1h', '1h-3h', '3h-5h', '5h-7h', '7h-9h', '9h-11h',
    '11h-13h', '13h-15h', '15h-17h', '17h-19h', '19h-21h', '21h-23h',
  ];

  static const List<String> tietKhiNames = [
    'Xuân phân', 'Thanh minh', 'Cốc vũ', 'Lập hạ', 'Tiểu mãn', 'Mang chủng',
    'Hạ chí', 'Tiểu thử', 'Đại thử', 'Lập thu', 'Xử thử', 'Bạch lộ',
    'Thu phân', 'Hàn lộ', 'Sương giáng', 'Lập đông', 'Tiểu tuyết', 'Đại tuyết',
    'Đông chí', 'Tiểu hàn', 'Đại hàn', 'Lập xuân', 'Vũ thủy', 'Kinh trập',
  ];

  static const List<String> hoangDaoStars12 = [
    'Thanh Long', 'Minh Đường', 'Thiên Hình', 'Chu Tước',
    'Kim Quỹ', 'Bảo Quang', 'Bạch Hổ', 'Ngọc Đường',
    'Thiên Lao', 'Nguyên Vũ', 'Tư Mệnh', 'Câu Trận',
  ];

  static const List<bool> hoangDaoFlags12 = [
    true, true, false, false,
    true, true, false, true,
    false, false, true, false,
  ];

  static int jdFromDate(int dd, int mm, int yy) {
    final int a = (14 - mm) ~/ 12;
    final int y = yy + 4800 - a;
    final int m = mm + 12 * a - 3;
    int jd = dd + ((153 * m + 2) ~/ 5) + 365 * y + (y ~/ 4) - (y ~/ 100) + (y ~/ 400) - 32045;
    if (jd < 2299161) {
      jd = dd + ((153 * m + 2) ~/ 5) + 365 * y + (y ~/ 4) - 32083;
    }
    return jd;
  }

  static DateTime jdToDate(int jd) {
    int a, b, c;
    if (jd > 2299160) {
      a = jd + 32044;
      b = (4 * a + 3) ~/ 146097;
      c = a - ((b * 146097) ~/ 4);
    } else {
      b = 0;
      c = jd + 32082;
    }
    final int d = (4 * c + 3) ~/ 1461;
    final int e = c - ((1461 * d) ~/ 4);
    final int m = (5 * e + 2) ~/ 153;
    final int day = e - ((153 * m + 2) ~/ 5) + 1;
    final int month = m + 3 - 12 * (m ~/ 10);
    final int year = b * 100 + d - 4800 + (m ~/ 10);
    return DateTime(year, month, day);
  }

  static double _newMoon(int k) {
    final double t = k / 1236.85;
    final double t2 = t * t;
    final double t3 = t2 * t;
    final double dr = math.pi / 180.0;
    double jd1 = 2415020.75933 + 29.53058868 * k + 0.0001178 * t2 - 0.000000155 * t3;
    jd1 += 0.00033 * math.sin((166.56 + 132.87 * t - 0.009173 * t2) * dr);
    final double m = 359.2242 + 29.10535608 * k - 0.0000333 * t2 - 0.00000347 * t3;
    final double mpr = 306.0253 + 385.81691806 * k + 0.0107306 * t2 + 0.00001236 * t3;
    final double f = 21.2964 + 390.67050646 * k - 0.0016528 * t2 - 0.00000239 * t3;
    double c1 = (0.1734 - 0.000393 * t) * math.sin(m * dr) + 0.0021 * math.sin(2 * dr * m);
    c1 -= 0.4068 * math.sin(mpr * dr) + 0.0161 * math.sin(dr * 2 * mpr);
    c1 -= 0.0004 * math.sin(dr * 3 * mpr);
    c1 += 0.0104 * math.sin(dr * 2 * f) - 0.0051 * math.sin(dr * (m + mpr));
    c1 -= 0.0074 * math.sin(dr * (m - mpr)) + 0.0004 * math.sin(dr * (2 * f + m));
    c1 -= 0.0004 * math.sin(dr * (2 * f - m)) - 0.0006 * math.sin(dr * (2 * f + mpr));
    c1 += 0.0010 * math.sin(dr * (2 * f - mpr)) + 0.0005 * math.sin(dr * (2 * mpr + m));
    double deltaT;
    if (t < -11) {
      deltaT = 0.001 + 0.000839 * t + 0.0002261 * t2 - 0.00000845 * t3 - 0.000000081 * t * t3;
    } else {
      deltaT = -0.000278 + 0.000265 * t + 0.000262 * t2;
    }
    return jd1 + c1 - deltaT;
  }

  static double _sunLongitude(double jdn) {
    final double t = (jdn - 2451545.0) / 36525.0;
    final double t2 = t * t;
    final double dr = math.pi / 180.0;
    final double m = 357.52910 + 35999.05030 * t - 0.0001559 * t2 - 0.00000048 * t * t2;
    final double l0 = 280.46645 + 36000.76983 * t + 0.0003032 * t2;
    double dl = (1.914600 - 0.004817 * t - 0.000014 * t2) * math.sin(dr * m);
    dl += (0.019993 - 0.000101 * t) * math.sin(dr * 2 * m) + 0.000290 * math.sin(dr * 3 * m);
    double l = l0 + dl;
    l = l * dr;
    l = l - math.pi * 2 * (l / (math.pi * 2)).floor();
    return l;
  }

  static int _getSunLongitude(int dayNumber, double timeZone) {
    return (_sunLongitude(dayNumber - 0.5 - timeZone / 24.0) / math.pi * 6).floor();
  }

  static int _getSunLongitude24(int dayNumber, double timeZone) {
    return (_sunLongitude(dayNumber - 0.5 - timeZone / 24.0) / math.pi * 12).floor();
  }

  static int _getNewMoonDay(int k, double timeZone) {
    return (_newMoon(k) + 0.5 + timeZone / 24.0).floor();
  }

  static int _getLunarMonth11(int yy, double timeZone) {
    final double off = jdFromDate(31, 12, yy) - 2415021.076998695;
    final int k = (off / 29.530588853).floor();
    int nm = _getNewMoonDay(k, timeZone);
    final int sunLong = _getSunLongitude(nm, timeZone);
    if (sunLong >= 9) {
      nm = _getNewMoonDay(k - 1, timeZone);
    }
    return nm;
  }

  static int _getLeapMonthOffset(int a11, double timeZone) {
    final int k = ((a11 - 2415021.076998695) / 29.530588853 + 0.5).floor();
    int last = 0;
    int i = 1;
    int arc = _getSunLongitude(_getNewMoonDay(k + i, timeZone), timeZone);
    do {
      last = arc;
      i++;
      arc = _getSunLongitude(_getNewMoonDay(k + i, timeZone), timeZone);
    } while (arc != last && i < 14);
    return i - 1;
  }

  static LunarDate solarToLunar(int dd, int mm, int yy, {double timeZone = 7.0}) {
    final int dayNumber = jdFromDate(dd, mm, yy);
    final int k = ((dayNumber - 2415021.076998695) / 29.530588853).floor();
    int monthStart = _getNewMoonDay(k + 1, timeZone);
    if (monthStart > dayNumber) {
      monthStart = _getNewMoonDay(k, timeZone);
    }
    int a11 = _getLunarMonth11(yy, timeZone);
    int b11 = a11;
    int lunarYear;
    if (a11 >= monthStart) {
      lunarYear = yy;
      a11 = _getLunarMonth11(yy - 1, timeZone);
    } else {
      lunarYear = yy + 1;
      b11 = _getLunarMonth11(yy + 1, timeZone);
    }
    final int lunarDay = dayNumber - monthStart + 1;
    final int diff = (monthStart - a11) ~/ 29;
    bool lunarLeap = false;
    int lunarMonth = diff + 11;
    if (b11 - a11 > 365) {
      final int leapMonthDiff = _getLeapMonthOffset(a11, timeZone);
      if (diff >= leapMonthDiff) {
        lunarMonth = diff + 10;
        if (diff == leapMonthDiff) {
          lunarLeap = true;
        }
      }
    }
    if (lunarMonth > 12) lunarMonth -= 12;
    if (lunarMonth >= 11 && diff < 4) lunarYear -= 1;
    return LunarDate(
      day: lunarDay,
      month: lunarMonth,
      year: lunarYear,
      isLeapMonth: lunarLeap,
      julianDay: dayNumber,
    );
  }

  static DateTime lunarToSolar(int lunarDay, int lunarMonth, int lunarYear, bool isLeap, {double timeZone = 7.0}) {
    int a11, b11;
    if (lunarMonth < 11) {
      a11 = _getLunarMonth11(lunarYear - 1, timeZone);
      b11 = _getLunarMonth11(lunarYear, timeZone);
    } else {
      a11 = _getLunarMonth11(lunarYear, timeZone);
      b11 = _getLunarMonth11(lunarYear + 1, timeZone);
    }
    final int k = (0.5 + (a11 - 2415021.076998695) / 29.530588853).floor();
    int off = lunarMonth - 11;
    if (off < 0) off += 12;
    if (b11 - a11 > 365) {
      final int leapOff = _getLeapMonthOffset(a11, timeZone);
      int leapMonth = leapOff - 2;
      if (leapMonth < 0) leapMonth += 12;
      if (isLeap && lunarMonth != leapMonth) {
        return DateTime(lunarYear, 1, 1);
      } else if (isLeap || off >= leapOff) {
        off += 1;
      }
    }
    final int monthStart = _getNewMoonDay(k + off, timeZone);
    return jdToDate(monthStart + lunarDay - 1);
  }

  static int yearCanIndex(int lunarYear) => (lunarYear + 6) % 10;
  static int yearChiIndex(int lunarYear) => (lunarYear + 8) % 12;

  static int monthCanIndex(int lunarMonth, int lunarYear) =>
      (lunarYear * 12 + lunarMonth + 3) % 10;
  static int monthChiIndex(int lunarMonth) => (lunarMonth + 1) % 12;

  static int dayCanIndex(int jd) => (jd + 9) % 10;
  static int dayChiIndex(int jd) => (jd + 1) % 12;

  static String canChiYear(int lunarYear) =>
      '${canList[yearCanIndex(lunarYear)]} ${chiList[yearChiIndex(lunarYear)]}';

  static String canChiMonth(int lunarMonth, int lunarYear) =>
      '${canList[monthCanIndex(lunarMonth, lunarYear)]} ${chiList[monthChiIndex(lunarMonth)]}';

  static String canChiDay(int jd) =>
      '${canList[dayCanIndex(jd)]} ${chiList[dayChiIndex(jd)]}';

  static int hourChiIndex(int hour24) => ((hour24 + 1) ~/ 2) % 12;

  static String canChiHour(int hour24, int jd) {
    final int hChi = hourChiIndex(hour24);
    final int dCan = dayCanIndex(jd);
    final int tyCan = (dCan % 5) * 2;
    final int hCan = (tyCan + hChi) % 10;
    return '${canList[hCan]} ${chiList[hChi]}';
  }

  /// Thanh Long starts at:
  /// Month 1,7 -> Tý(0); 2,8 -> Dần(2); 3,9 -> Thìn(4); 4,10 -> Ngọ(6); 5,11 -> Thân(8); 6,12 -> Tuất(10)
  static int _hoangDaoStartChiForMonth(int lunarMonth) {
    return ((lunarMonth - 1) % 6) * 2;
  }

  static bool isHoangDaoDay(int lunarMonth, int dChi) {
    final int start = _hoangDaoStartChiForMonth(lunarMonth);
    final int idx = (dChi - start + 12) % 12;
    return hoangDaoFlags12[idx];
  }

  static String hoangDaoDayStar(int lunarMonth, int dChi) {
    final int start = _hoangDaoStartChiForMonth(lunarMonth);
    final int idx = (dChi - start + 12) % 12;
    return hoangDaoStars12[idx];
  }

  /// Giờ Hoàng Đạo starting Chi (Thanh Long) by Day Chi:
  /// Tý/Ngọ -> Thân(8); Sửu/Mùi -> Tuất(10); Dần/Thân -> Tý(0);
  /// Mão/Dậu -> Dần(2); Thìn/Tuất -> Thìn(4); Tị/Hợi -> Ngọ(6)
  static int _hoangDaoHourStartChi(int dChi) {
    const List<int> starts = [8, 10, 0, 2, 4, 6];
    return starts[dChi % 6];
  }

  static List<HourSlot> allHourSlots(int jd) {
    final int dCan = dayCanIndex(jd);
    final int dChi = dayChiIndex(jd);
    final int tyCan = (dCan % 5) * 2;
    final int startStarChi = _hoangDaoHourStartChi(dChi);

    return List.generate(12, (hChi) {
      final int hCan = (tyCan + hChi) % 10;
      final int starIdx = (hChi - startStarChi + 12) % 12;
      return HourSlot(
        canChi: '${canList[hCan]} ${chiList[hChi]}',
        timeRange: hourRanges[hChi],
        starName: hoangDaoStars12[starIdx],
        isHoangDao: hoangDaoFlags12[starIdx],
      );
    });
  }

  static String tietKhi(int jd) {
    final int idx = _getSunLongitude24(jd, 7.0);
    return tietKhiNames[idx % 24];
  }

  static const List<String> _napAm60 = [
    'Hải Trung Kim', 'Lư Trung Hỏa', 'Đại Lâm Mộc', 'Lộ Bàng Thổ', 'Kiếm Phong Kim',
    'Sơn Đầu Hỏa', 'Giản Hạ Thủy', 'Thành Đầu Thổ', 'Bạch Lạp Kim', 'Dương Liễu Mộc',
    'Tuyền Trung Thủy', 'Ốc Thượng Thổ', 'Tích Lịch Hỏa', 'Tùng Bách Mộc', 'Trường Lưu Thủy',
    'Sa Trung Kim', 'Sơn Hạ Hỏa', 'Bình Địa Mộc', 'Bích Thượng Thổ', 'Kim Bạch Kim',
    'Phúc Đăng Hỏa', 'Thiên Hà Thủy', 'Đại Trạch Thổ', 'Thoa Xuyến Kim', 'Tang Đố Mộc',
    'Đại Khê Thủy', 'Sa Trung Thổ', 'Thiên Thượng Hỏa', 'Thạch Lựu Mộc', 'Đại Hải Thủy',
  ];

  static String napAm(int canIdx, int chiIdx) {
    // 60 Hoa Giáp index
    int sexagenary = 0;
    for (int i = 0; i < 60; i++) {
      if (i % 10 == canIdx && i % 12 == chiIdx) {
        sexagenary = i;
        break;
      }
    }
    return _napAm60[sexagenary ~/ 2];
  }

  static String nguHanhOfCan(int canIdx) {
    const List<String> map = ['Mộc', 'Mộc', 'Hỏa', 'Hỏa', 'Thổ', 'Thổ', 'Kim', 'Kim', 'Thủy', 'Thủy'];
    return map[canIdx];
  }

  static String nguHanhOfChi(int chiIdx) {
    const List<String> map = [
      'Thủy', 'Thổ', 'Mộc', 'Mộc', 'Thổ', 'Hỏa',
      'Hỏa', 'Thổ', 'Kim', 'Kim', 'Thổ', 'Thủy',
    ];
    return map[chiIdx];
  }

  static String tuoiXungKhac(int dCan, int dChi) {
    // Tứ hành xung / Lục xung + khắc Can
    final int xungChi = (dChi + 6) % 12;
    final int xungCan1 = (dCan + 4) % 10;
    final int xungCan2 = (dCan + 6) % 10;
    return '${canList[xungCan1]} ${chiList[xungChi]}, ${canList[xungCan2]} ${chiList[xungChi]}';
  }

  static String lucHopTamHop(int dChi) {
    const List<int> lucHop = [1, 0, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2];
    const List<List<int>> tamHop = [
      [8, 0, 4], [5, 9, 1], [2, 6, 10], [11, 3, 7],
    ];
    final group = tamHop[dChi % 4];
    return 'Lục hợp: ${chiList[lucHop[dChi]]} • Tam hợp: ${group.map((e) => chiList[e]).join(', ')}';
  }

  static Map<String, String> huongXuatHanh(int dCan) {
    const List<String> hyThan = [
      'Đông Bắc', 'Tây Bắc', 'Tây Nam', 'Chính Nam', 'Đông Nam',
      'Đông Bắc', 'Tây Bắc', 'Tây Nam', 'Chính Nam', 'Đông Nam',
    ];
    const List<String> taiThan = [
      'Đông Nam', 'Đông Nam', 'Chính Đông', 'Chính Đông', 'Chính Bắc',
      'Chính Nam', 'Tây Nam', 'Tây Nam', 'Chính Tây', 'Tây Bắc',
    ];
    const List<String> hacThan = [
      'Đông Bắc', 'Chính Đông', 'Đông Nam', 'Đông Nam', 'Chính Nam',
      'Tây Nam', 'Tây Nam', 'Chính Tây', 'Tây Bắc', 'Tây Bắc',
    ];
    return {
      'hy': hyThan[dCan],
      'tai': taiThan[dCan],
      'hac': hacThan[dCan],
    };
  }

  static const List<TrucInfo> _truc12 = [
    TrucInfo(name: 'Trực Kiến', rating: 'Bình thường', nenLam: 'Xuất hành, giá thú, nhận chức, cầu tài, sửa chữa nhỏ.', kiengCu: 'Động thổ, chôn cất, lợp nhà, đào giếng.'),
    TrucInfo(name: 'Trực Trừ', rating: 'Tốt', nenLam: 'Cúng tế, giải trừ, chữa bệnh, dọn dẹp, cắt may.', kiengCu: 'Xuất hành xa, cầu tài lớn, nhận chức.'),
    TrucInfo(name: 'Trực Mãn', rating: 'Tốt', nenLam: 'Khai trương, cầu tài, lập khế ước, sửa kho, cúng tế.', kiengCu: 'Kiện tụng, nhậm chức, an táng.'),
    TrucInfo(name: 'Trực Bình', rating: 'Tốt', nenLam: 'Tu sửa, giao dịch, giá thú, cầu phúc, san đường.', kiengCu: 'Động thổ lớn, kiện tụng.'),
    TrucInfo(name: 'Trực Định', rating: 'Tốt', nenLam: 'Nhập học, ký kết, giá thú, giao dịch, cầu tài.', kiengCu: 'Kiện tụng, xuất hành xa, chữa bệnh.'),
    TrucInfo(name: 'Trực Chấp', rating: 'Trung bình', nenLam: 'Xây dựng, tu sửa, lập khế ước, trồng trọt.', kiengCu: 'Khai trương, xuất hành, dời chỗ ở.'),
    TrucInfo(name: 'Trực Phá', rating: 'Xấu', nenLam: 'Phá dỡ nhà cũ, chữa bệnh, giải trừ.', kiengCu: 'Khai trương, cưới hỏi, ký hợp đồng, cầu tài.'),
    TrucInfo(name: 'Trực Nguy', rating: 'Xấu', nenLam: 'Cúng tế, cầu phúc, an sàng.', kiengCu: 'Đi thuyền, leo cao, khởi công, xuất hành.'),
    TrucInfo(name: 'Trực Thành', rating: 'Rất tốt', nenLam: 'Khai trương, nhập trạch, cưới hỏi, ký hợp đồng, xuất hành.', kiengCu: 'Kiện tụng, tranh chấp.'),
    TrucInfo(name: 'Trực Thu', rating: 'Trung bình', nenLam: 'Thu hoạch, nạp tài, cất giữ, tu sửa kho.', kiengCu: 'Khởi công xây dựng, mai táng, xuất hành.'),
    TrucInfo(name: 'Trực Khai', rating: 'Rất tốt', nenLam: 'Khai trương, động thổ, xuất hành, nhậm chức, cầu tài.', kiengCu: 'An táng, động thổ nơi hung.'),
    TrucInfo(name: 'Trực Bế', rating: 'Xấu', nenLam: 'Đắp đê, lấp hố, thu dọn, cúng tế.', kiengCu: 'Khai trương, cưới hỏi, xuất hành, động thổ.'),
  ];

  static TrucInfo trucNgay(int lunarMonth, int dChi) {
    final int monthChi = monthChiIndex(lunarMonth);
    final int idx = (dChi - monthChi + 12) % 12;
    return _truc12[idx];
  }

  static const List<NhiThapBatTuInfo> _sao28 = [
    NhiThapBatTuInfo(name: 'Giác', nguHanh: 'Mộc', animal: 'Giao Long', isGood: true, nenLam: 'Tạo tác, cưới hỏi, xuất hành, thi cử.', kiengCu: 'Chôn cất, sửa mộ.'),
    NhiThapBatTuInfo(name: 'Cang', nguHanh: 'Kim', animal: 'Rồng', isGood: false, nenLam: 'Cắt may, cúng tế.', kiengCu: 'Cưới hỏi, động thổ, đi thuyền.'),
    NhiThapBatTuInfo(name: 'Đê', nguHanh: 'Thổ', animal: 'Lạc', isGood: false, nenLam: 'Sửa chữa nhỏ.', kiengCu: 'Khởi công, cưới hỏi, xuất hành.'),
    NhiThapBatTuInfo(name: 'Phòng', nguHanh: 'Nhật', animal: 'Thỏ', isGood: true, nenLam: 'Động thổ, nhập trạch, cưới hỏi, khai trương.', kiengCu: 'Làm việc vội vàng.'),
    NhiThapBatTuInfo(name: 'Tâm', nguHanh: 'Nguyệt', animal: 'Chồn', isGood: false, nenLam: 'Tế lễ.', kiengCu: 'Xây dựng, cưới hỏi, kiện tụng.'),
    NhiThapBatTuInfo(name: 'Vĩ', nguHanh: 'Hỏa', animal: 'Hổ', isGood: true, nenLam: 'Cưới hỏi, khởi công, khai trương, xuất hành.', kiengCu: 'Kiện tụng.'),
    NhiThapBatTuInfo(name: 'Cơ', nguHanh: 'Thủy', animal: 'Báo', isGood: true, nenLam: 'Tu tạo, đào ao, khai trương, cầu tài.', kiengCu: 'Cưới hỏi.'),
    NhiThapBatTuInfo(name: 'Đẩu', nguHanh: 'Mộc', animal: 'Giải', isGood: true, nenLam: 'Xây dựng, giao dịch, cắt may, trồng cây.', kiengCu: 'Đi xa đường thủy.'),
    NhiThapBatTuInfo(name: 'Ngưu', nguHanh: 'Kim', animal: 'Trâu', isGood: false, nenLam: 'Cúng tế.', kiengCu: 'Động thổ, cưới hỏi, xuất hành.'),
    NhiThapBatTuInfo(name: 'Nữ', nguHanh: 'Thổ', animal: 'Dơi', isGood: false, nenLam: 'Học hành.', kiengCu: 'Cưới hỏi, khởi công, kiện tụng.'),
    NhiThapBatTuInfo(name: 'Hư', nguHanh: 'Nhật', animal: 'Chuột', isGood: false, nenLam: 'Sửa sang nhỏ.', kiengCu: 'Khởi tạo, cưới hỏi, xuất hành.'),
    NhiThapBatTuInfo(name: 'Nguy', nguHanh: 'Nguyệt', animal: 'Én', isGood: false, nenLam: 'An sàng.', kiengCu: 'Xây dựng, đi thuyền, cưới hỏi.'),
    NhiThapBatTuInfo(name: 'Thất', nguHanh: 'Hỏa', animal: 'Lợn', isGood: true, nenLam: 'Khởi công, cưới hỏi, nhập trạch, cầu tài.', kiengCu: 'Tranh chấp.'),
    NhiThapBatTuInfo(name: 'Bích', nguHanh: 'Thủy', animal: 'Rái cá', isGood: true, nenLam: 'Xây dựng, cưới hỏi, khai trương, an táng.', kiengCu: 'Đi xa vội.'),
    NhiThapBatTuInfo(name: 'Khuê', nguHanh: 'Mộc', animal: 'Sói', isGood: false, nenLam: 'Học hành, viết lách.', kiengCu: 'Khai trương, động thổ.'),
    NhiThapBatTuInfo(name: 'Lâu', nguHanh: 'Kim', animal: 'Chó', isGood: true, nenLam: 'Khởi công, cưới hỏi, xuất hành, giao dịch.', kiengCu: 'Chôn cất.'),
    NhiThapBatTuInfo(name: 'Vị', nguHanh: 'Thổ', animal: 'Trĩ', isGood: true, nenLam: 'Xây dựng, cưới hỏi, khai trương, lập khế ước.', kiengCu: 'Kiện tụng.'),
    NhiThapBatTuInfo(name: 'Mão', nguHanh: 'Nhật', animal: 'Gà', isGood: false, nenLam: 'Dọn dẹp.', kiengCu: 'Xây dựng, cưới hỏi, khai trương.'),
    NhiThapBatTuInfo(name: 'Tất', nguHanh: 'Nguyệt', animal: 'Quạ', isGood: true, nenLam: 'Khởi tạo, cưới hỏi, khai trương, đào giếng.', kiengCu: 'Đi xa ban đêm.'),
    NhiThapBatTuInfo(name: 'Chủy', nguHanh: 'Hỏa', animal: 'Khỉ', isGood: false, nenLam: 'Nghỉ ngơi.', kiengCu: 'Mọi việc trọng đại.'),
    NhiThapBatTuInfo(name: 'Sâm', nguHanh: 'Thủy', animal: 'Vượn', isGood: true, nenLam: 'Thi cử, nhậm chức, xây dựng, giao dịch.', kiengCu: 'Cưới hỏi.'),
    NhiThapBatTuInfo(name: 'Tỉnh', nguHanh: 'Mộc', animal: 'Hươu', isGood: true, nenLam: 'Cầu tài, đào giếng, nhậm chức, tu tạo.', kiengCu: 'An táng.'),
    NhiThapBatTuInfo(name: 'Quỷ', nguHanh: 'Kim', animal: 'Dê', isGood: false, nenLam: 'Cúng tế.', kiengCu: 'Cưới hỏi, khởi công, khai trương.'),
    NhiThapBatTuInfo(name: 'Liễu', nguHanh: 'Thổ', animal: 'Hoẵng', isGood: false, nenLam: 'Sửa chữa nhỏ.', kiengCu: 'Động thổ, cưới hỏi, đi xa.'),
    NhiThapBatTuInfo(name: 'Tinh', nguHanh: 'Nhật', animal: 'Ngựa', isGood: false, nenLam: 'Cúng tế.', kiengCu: 'Cưới hỏi, an táng.'),
    NhiThapBatTuInfo(name: 'Trương', nguHanh: 'Nguyệt', animal: 'Hươu', isGood: true, nenLam: 'Cưới hỏi, khai trương, nhập trạch, cầu tài.', kiengCu: 'Kiện tụng.'),
    NhiThapBatTuInfo(name: 'Dực', nguHanh: 'Hỏa', animal: 'Rắn', isGood: false, nenLam: 'Cắt may.', kiengCu: 'Cưới hỏi, xây dựng.'),
    NhiThapBatTuInfo(name: 'Chẩn', nguHanh: 'Thủy', animal: 'Giun', isGood: true, nenLam: 'Xuất hành, cưới hỏi, nhậm chức, học hành.', kiengCu: 'Cãi vã.'),
  ];

  // Reference: JD 2461400 (24/12/2026) -> Sao Đẩu (idx 7) or standard 28-star cycle
  static NhiThapBatTuInfo nhiThapBatTu(int jd) {
    final int idx = (jd + 11) % 28;
    final s = _sao28[idx];
    return NhiThapBatTuInfo(
      name: s.name,
      nguHanh: s.nguHanh,
      animal: s.animal,
      isGood: s.isGood,
      nenLam: s.nenLam,
      kiengCu: s.kiengCu,
      poem: 'Sao ${s.name} (${s.nguHanh} - ${s.animal}): ${s.isGood ? "Cát tinh chiếu mệnh, thuận lợi mưu sự." : "Nên cẩn trọng, tránh việc lớn."}',
    );
  }

  static List<LyThuanPhongSlot> lyThuanPhong(int lunarMonth, int lunarDay) {
    const List<String> names = [
      'Đại An', 'Lưu Niên', 'Tốc Hỷ', 'Xích Khẩu', 'Tiểu Cát', 'Không Vong',
    ];
    const List<bool> goods = [true, false, true, false, true, false];
    const List<String> descs = [
      'Cầu tài đi hướng Tây Nam, nhà cửa yên lành, người xuất hành bình an.',
      'Mưu sự khó thành, cầu tài mờ mịt, đề phòng thị phi, giấy tờ chậm trễ.',
      'Tin vui sắp tới, cầu tài hướng Nam, đi đường bình an, gặp quý nhân.',
      'Hay xảy ra cãi cọ, bất hòa; đi việc quan cần giữ lời ăn tiếng nói.',
      'Rất tốt lành, đi thường gặp may, buôn bán có lời, mọi việc hòa hợp.',
      'Hay gặp trắc trở, cầu tài không có, dễ hao tài tốn của, nên hoãn việc lớn.',
    ];
    const List<String> slots = [
      '23h-1h & 11h-13h (Tý, Ngọ)',
      '1h-3h & 13h-15h (Sửu, Mùi)',
      '3h-5h & 15h-17h (Dần, Thân)',
      '5h-7h & 17h-19h (Mão, Dậu)',
      '7h-9h & 19h-21h (Thìn, Tuất)',
      '9h-11h & 21h-23h (Tị, Hợi)',
    ];

    final int base = (lunarMonth + lunarDay - 2) % 6;
    return List.generate(6, (i) {
      final int idx = (base + i) % 6;
      return LyThuanPhongSlot(
        timeRange: slots[i],
        name: names[idx],
        isGood: goods[idx],
        description: descs[idx],
      );
    });
  }

  static String khongMinhDay(int lunarMonth, int lunarDay) {
    const List<String> days = [
      'Hảo Thương (Tốt): Xuất hành thuận lợi, gặp quý nhân phù trợ.',
      'Đạo Tặc (Xấu): Đề phòng mất cắp, hao tài, không nên đi xa.',
      'Thuần Dương (Rất tốt): Xuất hành tốt, cầu tài được tài, cầu lộc được lộc.',
      'Chu Tước (Xấu): Dễ gặp tranh chấp, thị phi, hao tốn.',
      'Thiên Đạo (Tốt): Xuất hành cầu tài tốt, mọi việc hanh thông.',
      'Thiên Thương (Tốt): Gặp nhiều may mắn, thuận lợi giao dịch.',
      'Thiên Hầu (Xấu): Đề phòng tai nạn, cãi cọ, không nên xuất hành.',
      'Thiên Dương (Tốt): Tốt cho cầu tài, gặp người giúp đỡ.',
    ];
    return days[(lunarMonth + lunarDay) % days.length];
  }

  static const List<List<String>> _quotes = [
    ['Người muốn đi thì số phận dẫn đi. Người không muốn đi thì số phận kéo lê.', 'Ngạn ngữ Latin'],
    ['Tâm bình thế giới bình, lòng an vạn sự an.', 'Thiền ngữ'],
    ['Một ngày biết đủ là một ngày hạnh phúc.', 'Lão Tử'],
    ['Không có con đường nào dẫn đến hạnh phúc, hạnh phúc chính là con đường.', 'Đức Phật'],
    ['Việc hôm nay chớ để ngày mai, phúc đức tại tâm.', 'Ngạn ngữ Việt Nam'],
    ['Biết người là trí, biết mình là sáng.', 'Đạo Đức Kinh'],
    ['Gieo nhân nào gặt quả nấy, làm lành ắt gặp dữ hóa lành.', 'Phật giáo'],
  ];

  static DailyAlmanacData buildDailyAlmanac(DateTime date) {
    final lunar = solarToLunar(date.day, date.month, date.year);
    final jd = lunar.julianDay;
    final dCan = dayCanIndex(jd);
    final dChi = dayChiIndex(jd);
    final allHours = allHourSlots(jd);
    final huong = huongXuatHanh(dCan);
    final quotePair = _quotes[jd % _quotes.length];
    final hdDay = isHoangDaoDay(lunar.month, dChi);
    final star = hoangDaoDayStar(lunar.month, dChi);

    return DailyAlmanacData(
      solarDate: DateTime(date.year, date.month, date.day),
      lunarDate: lunar,
      weekdayName: weekdayNames[date.weekday - 1],
      canChiYear: canChiYear(lunar.year),
      canChiMonth: canChiMonth(lunar.month, lunar.year),
      canChiDay: canChiDay(jd),
      dayZodiacAnimal: chiList[dChi],
      isHoangDaoDay: hdDay,
      hoangDaoStarName: star,
      tietKhi: tietKhi(jd),
      napAm: napAm(dCan, dChi),
      nguHanhDetail: 'Can ${canList[dCan]} (${nguHanhOfCan(dCan)}) • Chi ${chiList[dChi]} (${nguHanhOfChi(dChi)})',
      tuoiXungKhac: tuoiXungKhac(dCan, dChi),
      lucHopTamHop: lucHopTamHop(dChi),
      hyThan: huong['hy']!,
      taiThan: huong['tai']!,
      hacThan: huong['hac']!,
      truc: trucNgay(lunar.month, dChi),
      saoNhiThapBatTu: nhiThapBatTu(jd),
      hoangDaoHours: allHours.where((h) => h.isHoangDao).toList(),
      hacDaoHours: allHours.where((h) => !h.isHoangDao).toList(),
      lyThuanPhongSlots: lyThuanPhong(lunar.month, lunar.day),
      khongMinhDay: khongMinhDay(lunar.month, lunar.day),
      quote: quotePair[0],
      quoteAuthor: quotePair[1],
    );
  }

  /// Sao Hạn Cửu Diệu (Tuổi Mụ = targetYear - birthYear + 1)
  static Map<String, String> saoHanCuuDieu(int birthYear, int targetYear, bool isMale) {
    final int tuoiMu = targetYear - birthYear + 1;
    final int rem = ((tuoiMu % 9) == 0) ? 9 : (tuoiMu % 9);

    const Map<int, String> namSao = {
      1: 'La Hầu (Hung tinh - đề phòng thị phi, mắt, hao tài)',
      2: 'Thổ Tú (Trung bình - đề phòng tiểu nhân, đi xa)',
      3: 'Thủy Diệu (Cát tinh - thuận lợi tài lộc, tránh sông nước)',
      4: 'Thái Bạch (Hung tinh - cẩn thận tiền bạc, hao tài)',
      5: 'Thái Dương (Đại cát - công danh rạng rỡ, tài lộc vượng)',
      6: 'Vân Hớn (Trung bình - giữ hòa khí, tránh kiện tụng)',
      7: 'Kế Đô (Hung tinh - buồn phiền, cẩn trọng sức khỏe)',
      8: 'Thái Âm (Cát tinh - hanh thông, quý nhân phù trợ)',
      9: 'Mộc Đức (Cát tinh - bình an, may mắn, hôn sự tốt)',
    };
    const Map<int, String> nuSao = {
      1: 'Kế Đô (Hung tinh - cẩn trọng tâm lý, đi lại)',
      2: 'Vân Hớn (Trung bình - giữ hòa khí gia đình)',
      3: 'Mộc Đức (Cát tinh - bình an, tài lộc ổn định)',
      4: 'Thái Âm (Đại cát - vượng tài lộc, hỷ sự)',
      5: 'Thổ Tú (Trung bình - đề phòng kẻ gian, sức khỏe)',
      6: 'La Hầu (Hung tinh - cẩn thận lời ăn tiếng nói)',
      7: 'Thái Dương (Cát tinh - công việc thăng tiến)',
      8: 'Thái Bạch (Hung tinh - giữ gìn tài chính)',
      9: 'Thủy Diệu (Cát tinh - có lộc bất ngờ, tránh thị phi)',
    };
    const List<String> han8 = [
      'Huỳnh Tuyền (Chú ý sức khỏe, tránh sông nước)',
      'Tam Kheo (Cẩn thận chân tay, mắt mũi)',
      'Ngũ Mộ (Đề phòng hao tài, mua đồ không rõ nguồn gốc)',
      'Thiên Tinh (Cẩn trọng lời nói, kiện tụng, tiêu hóa)',
      'Tán Tận (Đề phòng hao tán tiền bạc, tai nạn)',
      'Thiên La (Tâm lý bất an, giữ gìn sức khỏe)',
      'Địa Võng (Tránh đi đêm, đề phòng thị phi)',
      'Diêm Vương (Chú ý sức khỏe người thân, đi lại cẩn thận)',
    ];

    final int hanIdx = (tuoiMu - 10) % 8;
    final String han = han8[hanIdx < 0 ? (hanIdx + 8) % 8 : hanIdx];

    // Tam Tai
    final int bChi = yearChiIndex(birthYear);
    final int tChi = yearChiIndex(targetYear);
    bool isTamTai = false;
    if ([8, 0, 4].contains(bChi) && [2, 3, 4].contains(tChi)) isTamTai = true;
    if ([2, 6, 10].contains(bChi) && [8, 9, 10].contains(tChi)) isTamTai = true;
    if ([11, 3, 7].contains(bChi) && [5, 6, 7].contains(tChi)) isTamTai = true;
    if ([5, 9, 1].contains(bChi) && [11, 0, 1].contains(tChi)) isTamTai = true;

    // Kim Lâu
    final int kl = tuoiMu % 9;
    String kimLau = 'Không phạm Kim Lâu';
    if (kl == 1) kimLau = 'Phạm Kim Lâu Thân (kỵ bản thân)';
    if (kl == 3) kimLau = 'Phạm Kim Lâu Thê (kỵ vợ/chồng)';
    if (kl == 6) kimLau = 'Phạm Kim Lâu Tử (kỵ con cái)';
    if (kl == 8) kimLau = 'Phạm Kim Lâu Súc (kỵ gia súc, làm ăn)';

    // Hoang Ốc (10-15+)
    final int ho = ((tuoiMu ~/ 10) + (tuoiMu % 10)) % 6;
    const List<String> hoNames = [
      'Nhất Cát (Tốt)', 'Nhì Nghi (Tốt)', 'Tam Địa Sát (Xấu)',
      'Tứ Tấn Tài (Tốt)', 'Ngũ Thọ Tử (Xấu)', 'Lục Hoang Ốc (Xấu)',
    ];

    return {
      'tuoiMu': '$tuoiMu tuổi (${canChiYear(birthYear)})',
      'menh': napAm(yearCanIndex(birthYear), yearChiIndex(birthYear)),
      'sao': isMale ? namSao[rem]! : nuSao[rem]!,
      'han': han,
      'tamTai': isTamTai ? 'Phạm Tam Tai năm ${canChiYear(targetYear)}' : 'Không phạm Tam Tai',
      'kimLau': kimLau,
      'hoangOc': hoNames[ho],
    };
  }

  /// Bát Trạch Quái Mệnh & Hướng Nhà
  static Map<String, dynamic> batTrach(int birthYear, bool isMale) {
    int sum = 0;
    for (final ch in birthYear.toString().split('')) {
      sum += int.parse(ch);
    }
    while (sum >= 10) {
      int next = 0;
      for (final ch in sum.toString().split('')) {
        next += int.parse(ch);
      }
      sum = next;
    }
    int quai;
    if (birthYear < 2000) {
      quai = isMale ? (11 - sum) % 9 : (4 + sum) % 9;
    } else {
      quai = isMale ? (10 - sum) % 9 : (5 + sum) % 9;
    }
    if (quai == 0) quai = 9;
    if (quai == 5) quai = isMale ? 2 : 8;

    const Map<int, String> quaiNames = {
      1: 'Khảm (Thủy)', 2: 'Khôn (Thổ)', 3: 'Chấn (Mộc)', 4: 'Tốn (Mộc)',
      6: 'Càn (Kim)', 7: 'Đoài (Kim)', 8: 'Cấn (Thổ)', 9: 'Ly (Hỏa)',
    };
    final bool dongTuMenh = [1, 3, 4, 9].contains(quai);

    return {
      'quai': quaiNames[quai]!,
      'nhom': dongTuMenh ? 'Đông Tứ Mệnh' : 'Tây Tứ Mệnh',
      'huongTot': dongTuMenh
          ? ['Đông Nam', 'Đông', 'Nam', 'Bắc']
          : ['Tây', 'Tây Bắc', 'Tây Nam', 'Đông Bắc'],
      'huongXau': dongTuMenh
          ? ['Tây', 'Tây Bắc', 'Tây Nam', 'Đông Bắc']
          : ['Đông Nam', 'Đông', 'Nam', 'Bắc'],
    };
  }

  /// Pythagorean Numerology (Thần Số Học)
  static Map<String, int> thanSoHoc(String fullName, DateTime birthDate) {
    int reduce(int n) {
      while (n > 9 && n != 11 && n != 22 && n != 33) {
        int s = 0;
        for (final c in n.toString().split('')) {
          s += int.parse(c);
        }
        n = s;
      }
      return n;
    }

    final int d = reduce(birthDate.day);
    final int m = reduce(birthDate.month);
    final int y = reduce(birthDate.year);
    final int lifePath = reduce(d + m + y);

    final String clean = _stripVietnamese(fullName).toUpperCase().replaceAll(RegExp(r'[^A-Z]'), '');
    const String vowels = 'AEIOU';
    int suMenhSum = 0;
    int linhHonSum = 0;
    int nhanCachSum = 0;

    for (final rune in clean.runes) {
      final String ch = String.fromCharCode(rune);
      final int val = ((rune - 65) % 9) + 1;
      suMenhSum += val;
      if (vowels.contains(ch)) {
        linhHonSum += val;
      } else {
        nhanCachSum += val;
      }
    }

    return {
      'soChuDao': lifePath,
      'ngaySinh': d,
      'suMenh': clean.isEmpty ? lifePath : reduce(suMenhSum),
      'linhHon': clean.isEmpty ? lifePath : reduce(linhHonSum),
      'nhanCach': clean.isEmpty ? lifePath : reduce(nhanCachSum),
    };
  }

  static String _stripVietnamese(String s) {
    const from = 'àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ'
        'ÀÁẠẢÃÂẦẤẬẨẪĂẰẮẶẲẴÈÉẸẺẼÊỀẾỆỂỄÌÍỊỈĨÒÓỌỎÕÔỒỐỘỔỖƠỜỚỢỞỠÙÚỤỦŨƯỪỨỰỬỮỲÝỴỶỸĐ';
    const to = 'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd'
        'AAAAAAAAAAAAAAAAAEEEEEEEEEEEIIIIIOOOOOOOOOOOOOOOOOUUUUUUUUUUUYYYYYD';
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final idx = from.indexOf(s[i]);
      buf.write(idx >= 0 ? to[idx] : s[i]);
    }
    return buf.toString();
  }
}
