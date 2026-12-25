import 'lunar_calendar.dart';

class LoBanReading {
  final String rulerTitle;
  final double cycleCm;
  final String cungLon;
  final String cungNho;
  final bool isGood;
  final String description;
  final String usageNote;

  const LoBanReading({
    required this.rulerTitle,
    required this.cycleCm,
    required this.cungLon,
    required this.cungNho,
    required this.isGood,
    required this.description,
    this.usageNote = '',
  });
}

class CheckStatus {
  final String title;
  final String detail;
  final bool isGood;

  const CheckStatus({
    required this.title,
    required this.detail,
    required this.isGood,
  });
}

class BorrowAgeSuggestion {
  final int birthYear;
  final String canChi;
  final int tuoiMu;
  final String chiWithOwner;
  final String chiWithYear;
  final String canWithYear;
  final String napAm;

  const BorrowAgeSuggestion({
    required this.birthYear,
    required this.canChi,
    required this.tuoiMu,
    required this.chiWithOwner,
    required this.chiWithYear,
    required this.canWithYear,
    required this.napAm,
  });
}

class TuoiLamNhaResult {
  final int birthYear;
  final int buildYear;
  final bool isMale;
  final String ownerCanChi;
  final int ownerTuoiMu;
  final String ownerQuai;
  final String ownerNapAm;
  final String buildCanChi;
  final String buildNapAm;
  final String buildNguHanh;
  final CheckStatus hoangOc;
  final CheckStatus kimLau;
  final CheckStatus thaiBach;
  final CheckStatus tamTai;
  final String canRelation;
  final bool canRelGood;
  final String chiRelation;
  final bool chiRelGood;
  final String nguHanhRelation;
  final bool isFavorable;
  final String summaryReason;
  final List<BorrowAgeSuggestion> borrowSuggestions;

  const TuoiLamNhaResult({
    required this.birthYear,
    required this.buildYear,
    required this.isMale,
    required this.ownerCanChi,
    required this.ownerTuoiMu,
    required this.ownerQuai,
    required this.ownerNapAm,
    required this.buildCanChi,
    required this.buildNapAm,
    required this.buildNguHanh,
    required this.hoangOc,
    required this.kimLau,
    required this.thaiBach,
    required this.tamTai,
    required this.canRelation,
    required this.canRelGood,
    required this.chiRelation,
    required this.chiRelGood,
    required this.nguHanhRelation,
    required this.isFavorable,
    required this.summaryReason,
    required this.borrowSuggestions,
  });
}

class HuongNhaResult {
  final int birthYear;
  final bool isMale;
  final String canChi;
  final String quai;
  final String nhom;
  final String napAm;
  final String doorAltarAdvice;
  final String waterStairsAdvice;
  final String kitchenWcAdvice;
  final List<Map<String, String>> huongTot;
  final List<Map<String, String>> huongXau;
  final Map<String, Map<String, dynamic>> directionByName;

  const HuongNhaResult({
    required this.birthYear,
    required this.isMale,
    required this.canChi,
    required this.quai,
    required this.nhom,
    required this.napAm,
    required this.doorAltarAdvice,
    required this.waterStairsAdvice,
    required this.kitchenWcAdvice,
    required this.huongTot,
    required this.huongXau,
    required this.directionByName,
  });
}

class HcgFengShuiEngine {
  // 52.2cm Thông thủy: 8 cung lớn x 5 cung nhỏ = 40 cung nhỏ (nguồn: kientruchcg.com/thuoc-lo-ban/assets/js/functions.js)
  static const List<String> cung52Lon = [
    'QUÝ NHÂN', 'HIỂM HỌA', 'THIÊN TAI', 'THIÊN TÀI',
    'NHÂN LỘC', 'CÔ ĐỘC', 'THIÊN TẶC', 'TỂ TƯỚNG',
  ];
  static const List<bool> cung52Good = [
    true, false, false, true, true, false, false, true,
  ];
  static const List<String> cung52NhoFlat = [
    'Quyền Lộc', 'Trung Tín', 'Tác Quan', 'Phát Đạt', 'Thông Minh',
    'Án Thành', 'Hỗn Nhân', 'Thất Hiếu', 'Tai Họa', 'Trường Bệnh',
    'Hoàn Tử', 'Quan Tài', 'Thân Tàn', 'Thất Tài', 'Hệ Quả',
    'Thi Thơ', 'Văn Học', 'Thanh Quý', 'Tác Lộc', 'Thiên Lộc',
    'Trí Tồn', 'Phú Quý', 'Tiến Bửu', 'Thập Thiện', 'Văn Chương',
    'Bạc Nghịch', 'Vô Vọng', 'Ly Tán', 'Tửu Thục', 'Dâm Dục',
    'Phong Bệnh', 'Chiêu Ôn', 'Ồn Tài', 'Ngục Tù', 'Quang Tài',
    'Đại Tài', 'Thi Thơ', 'Hoạch Tài', 'Hiếu Tử', 'Quý Nhân',
  ];
  static const List<String> _note522c = [
    'Gặp khoảng này gia cảnh được khả quan, làm ăn phát đạt, bạn bè trung thành, con cái thông minh hiếu thảo.',
    'Gặp khoảng hiểm họa gia chủ sẽ bị tán tài lộc, trôi dạt tha phương, cuộc sống túng thiếu, gia đạo có người đau ốm, con cái hư thân mất nết, bất trung bất hiếu.',
    'Gặp khoảng này coi chừng ốm đau nặng, chết chóc, mất của, vợ chồng sống bất hòa, con cái gặp nạn.',
    'Gặp khoảng THIÊN TÀI chủ nhà luôn may mắn về tài lộc, năng tài đắc lợi, con cái được nhờ vả, hiếu thảo, gia đạo chí thọ, an vui.',
    'Tại khoảng này chủ nhà luôn gặp sung túc, phúc lộc, nghề nghiệp luôn phát triển, năng tài đắc lợi, con cái thông minh, hiếu thảo.',
    'Khoảng này gia chủ hao người, hao của, biệt ly, con cái ngỗ nghịch, tửu sắc vô độ.',
    'Gặp khoảng THIÊN TẶC phải coi chừng bệnh đến bất ngờ, hay bị tai bay vạ gió, kiện tụng, tù ngục.',
    'Khoảng TỂ TƯỚNG tạo cho gia chủ hanh thông mọi mặt, con cái tấn tài danh, sinh con quý tử, chủ nhà luôn may mắn bất ngờ.',
  ];

  // 42.9cm Dương trạch: 8 cung lớn x 4 cung nhỏ = 32 cung nhỏ
  static const List<String> cung42Lon = [
    'Tài', 'Bệnh', 'Ly', 'Nghĩa', 'Quan', 'Kiếp', 'Hại', 'Bản',
  ];
  static const List<bool> cung42Good = [
    true, false, false, true, true, false, false, true,
  ];
  static const List<String> cung42NhoFlat = [
    'Tài Đức', 'Bảo Khố', 'Lục Hợp', 'Nghênh Phúc',
    'Thoái Tài', 'Công Sự', 'Lao Chấp', 'Cô Quả',
    'Trường Bệnh', 'Kiếp Tài', 'Quan Quỉ', 'Thất Thoát',
    'Thêm Đinh', 'Ích Lợi', 'Quí Tử', 'Đại Cát',
    'Thuận Khoa', 'Hoạch Tài', 'Tấn Đức', 'Phú Quí',
    'Tử Biệt', 'Khoái Khẩu', 'Ly Hương', 'Thất Tài',
    'Tai Chí', 'Tử Tuyệt', 'Lâm Bệnh', 'Khẩu Thiệt',
    'Tài Chí', 'Đăng Khoa', 'Tiến Bảo', 'Hưng Vượng',
  ];
  static const List<String> _note429k = [
    'Có tiền của và có đức', 'Kho vàng, của cải sung túc', 'Hòa hợp gia đạo gồm cha mẹ, vợ chồng, con cháu', 'Đón nhận phúc đến: gặp nhiều hạnh phúc, may mắn',
    'Hao tốn tiền của, làm ăn thua lỗ', 'Tranh chấp, thưa kiện ra chính quyền', 'Vướng vào vòng lao lý, tù tội', 'Chịu phận cô đơn',
    'Dây dưa nhiều chuyện', 'Bị cướp của', 'Chuyện xấu với chính quyền', 'Mất mát',
    'Thêm con trai', 'Gặp nhiều lợi ích, thuận lợi', 'Con giỏi, ngoan', 'Rất tốt, trăm sự đều hay, may mắn thuận lợi',
    'Thi cử thuận lợi', 'Được tiền của bất ngờ, không nằm trong dự tính', 'Làm ăn phát đạt, được nhiều người yêu mến, kính trọng', 'Giàu có, danh vọng',
    'Chia lìa chết chóc', 'Gia đạo ngày càng ít người, tử nhiều hơn sinh', 'Xa cách quê nhà', 'Làm ăn thất bại, của cải tiêu tan',
    'Tai họa đến', 'Rất xấu, người chết, công việc thất bại, phá sản', 'Mắc bệnh hiểm nghèo', 'Mang họa vì lời nói',
    'Tiền của đến, công việc làm ăn thuận lợi', 'Thi cử đỗ đạt, công thành danh toại', 'Của cải gia tăng không ngừng', 'Làm ăn thịnh vượng',
  ];
  static const List<String> _note429c2 = [
    'Khoảng TÀI ứng nghiệm tốt nhất với cổng lớn, nơi đón nhận của cải từ ngoài vào.',
    'Khoảng BỆNH ứng đặc biệt vào nhà vệ sinh. Cửa lọt vào chữ Bệnh sẽ thuận lợi cho bệnh tật sinh ra.',
    'Khoảng LY rất kị cho cửa trong nhà. Cửa lọt vào chữ Ly, chồng làm ăn xa nhà, con cái phá phách.',
    'Khoảng NGHĨA rất tốt cho cổng lớn và cửa nhà bếp, cửa các phòng thông nhau thì không nên.',
    'Khoảng QUAN tốt ở cửa phòng riêng vợ chồng vì sẽ sinh con quí tử nhưng rất kị ở cổng lớn vì tránh chuyện kiện tụng ra chính quyền.',
    'Khoảng KIẾP tượng trưng cho tai họa khách quan đến từ bên ngoài khiến hao tổn tiền của. Tránh ở cổng lớn, cửa hàng.',
    'Khoảng HẠI tượng trưng cho mầm xấu nhen nhúm từ bên trong, kị ở các cửa phòng trong nhà.',
    'Khoảng BẢN thích hợp cho cổng lớn.',
  ];

  // 38.8cm Âm phần: 10 cung lớn x 4 cung nhỏ = 40 cung nhỏ
  static const List<String> cung38Lon = [
    'Đinh', 'Hại', 'Vượng', 'Khổ', 'Nghĩa', 'Quan', 'Tử', 'Hưng', 'Thất', 'Tài',
  ];
  static const List<bool> cung38Good = [
    true, false, true, false, true, true, false, true, false, true,
  ];
  static const List<String> cung38NhoFlat = [
    'Phúc Tinh', 'Cấp Đệ', 'Tài Vượng', 'Đăng Khoa',
    'Khẩu Thiệt', 'Lâm Bệnh', 'Tử Tuyệt (Tử Huyệt)', 'Tai Chí',
    'Thiên Đức', 'Hỷ Sự', 'Tiến Bảo', 'Nạp Phúc',
    'Thất Thoát', 'Quan Quỉ', 'Kiếp Tài', 'Vô Tự',
    'Đại Cát', 'Tài Vượng', 'Ích Lợi', 'Thiên Khố',
    'Phú Quí', 'Tiến Bảo', 'Hoạch Tài', 'Thuận Khoa',
    'Ly Hương', 'Tử Biệt', 'Thoái Đinh', 'Thất Tài',
    'Đông Khoa', 'Quí Tử', 'Thêm Đinh', 'Hưng Vượng',
    'Cô Quả', 'Lao Chấp', 'Công Sự', 'Thoái Tài',
    'Nghênh Phúc', 'Lục Hợp', 'Tiến Bảo', 'Tài Đức',
  ];
  static const List<String> _note388k = [
    'Gia tăng phúc đức, luôn gặp may mắn, khi có tai họa có người cứu giúp', 'Thi cử đỗ đạt', 'Được nhiều tiền của', 'Thi cử đỗ đạt, học hành tốt.',
    'Mang họa vì lời nói', 'Dễ mắc bệnh tật hiểm nghèo', 'Rất xấu, người chết, tổn thất chia lìa đến nhanh chóng', 'Tai họa đến liên miên, không dứt',
    'Hưởng lộc từ trời', 'Gặp nhiều chuyện vui', 'Được của quý', 'Đón nhận phúc, gia tăng phúc lộc',
    'Mất mát, vật phẩm đồ đạc bị thất lạc, người ly biệt', 'Chuyện xấu với chính quyền', 'Bị cướp của', 'Không có con nối dõi',
    'Cát tường, cát lợi, may mắn', 'Tài lộc tăng, kinh doanh buôn bán phát đạt', 'Gặp nhiều lợi ích, thuận lợi', 'Kho trời, hưởng phúc lộc, tiền tài',
    'Giàu có, danh vọng', 'Của cải gia tăng không ngừng', 'Được của cải bất ngờ, không nằm trong dự tính', 'Thi cử thuận lợi',
    'Xa cách quê nhà', 'Chia lìa chết chóc', 'Con trai gặp nhiều bất lợi, đi xa hoặc tử biệt', 'Mất tiền của, kinh doanh sút kém',
    'Thi cử đỗ đạt, học hành tốt.', 'Con hiền ngoan, có tài đức', 'Có thêm con trai', 'Làm ăn thịnh vượng',
    'Chịu phận cô đơn', 'Chỉ sự thương vong, vướng vào vòng lao lý, tù tội', 'Tranh chấp, thưa kiện ra chính quyền', 'Hao tốn tiền của, làm ăn thua lỗ',
    'Đón nhận phúc đức', 'Hòa hợp gia đạo, mọi việc thuận lợi.', 'Của cải gia tăng không ngừng', 'Có tiền của và có đức',
  ];

  static List<LoBanReading> evaluateLoBan(double mmValue) {
    final mod522 = mmValue % 522.0;
    final big522 = ((mod522 / 522.0) * cung52Lon.length).floor().clamp(0, cung52Lon.length - 1);
    final sub522 = ((mod522 / 522.0) * cung52NhoFlat.length).floor().clamp(0, cung52NhoFlat.length - 1);

    final mod429 = mmValue % 429.0;
    final big429 = ((mod429 / 429.0) * cung42Lon.length).floor().clamp(0, cung42Lon.length - 1);
    final sub429 = ((mod429 / 429.0) * cung42NhoFlat.length).floor().clamp(0, cung42NhoFlat.length - 1);

    final mod388 = mmValue % 388.0;
    final big388 = ((mod388 / 388.0) * cung38Lon.length).floor().clamp(0, cung38Lon.length - 1);
    final sub388 = ((mod388 / 388.0) * cung38NhoFlat.length).floor().clamp(0, cung38NhoFlat.length - 1);

    return [
      LoBanReading(
        rulerTitle: 'Thước Lỗ Ban 52.2cm: Khoảng thông thủy (cửa, cửa sổ...)',
        cycleCm: 52.2,
        cungLon: cung52Lon[big522],
        cungNho: cung52NhoFlat[sub522],
        isGood: cung52Good[big522],
        description: _note522c[big522],
      ),
      LoBanReading(
        rulerTitle: 'Thước Lỗ Ban 42.9cm (Dương trạch): Khối xây dựng (bếp, bệ, bậc...)',
        cycleCm: 42.9,
        cungLon: cung42Lon[big429],
        cungNho: cung42NhoFlat[sub429],
        isGood: cung42Good[big429],
        description: _note429k[sub429],
        usageNote: _note429c2[big429],
      ),
      LoBanReading(
        rulerTitle: 'Thước Lỗ Ban 38.8cm (Âm phần): Đồ nội thất (bàn thờ, tủ...)',
        cycleCm: 38.8,
        cungLon: cung38Lon[big388],
        cungNho: cung38NhoFlat[sub388],
        isGood: cung38Good[big388],
        description: _note388k[sub388],
      ),
    ];
  }

  // Hoàng Ốc 6 cung chuẩn (Nhất Cát, Nhì Nghi, Tam Địa Sát, Tứ Tấn Tài, Ngũ Thọ Tử, Lục Hoang Ốc)
  static CheckStatus checkHoangOc(int tuoiMu) {
    final int decade = tuoiMu ~/ 10;
    final int unit = tuoiMu % 10;
    final int idx = (decade + unit - 1) % 6;
    const names = [
      'Nhất Cát',
      'Nhì Nghi',
      'Tam Địa Sát',
      'Tứ Tấn Tài',
      'Ngũ Thọ Tử',
      'Lục Hoang Ốc',
    ];
    const goods = [true, true, false, true, false, false];
    final safeIdx = idx < 0 ? (idx + 6) % 6 : idx;
    return CheckStatus(
      title: 'Hoang Ốc',
      detail: names[safeIdx],
      isGood: goods[safeIdx],
    );
  }

  // Kim Lâu theo Bát Quái 8 cung (chuẩn Kiến Trúc HCG: Khôn=Thân, Càn=Thê, Cấn=Tử, Tốn=Súc)
  static CheckStatus checkKimLau(int tuoiMu) {
    final int idx = (tuoiMu + 1) % 8;
    const cung8 = [
      'Khảm',
      'Cấn · Kim Lâu Tử',
      'Chấn',
      'Tốn · Kim Lâu Súc',
      'Ly',
      'Khôn · Kim Lâu Thân',
      'Đoài',
      'Càn · Kim Lâu Thê',
    ];
    final isBad = [1, 3, 5, 7].contains(idx);
    return CheckStatus(
      title: 'Kim Lâu',
      detail: cung8[idx],
      isGood: !isBad,
    );
  }

  // Thái Bạch (Cửu Diệu: Nam % 9 == 4, Nữ % 9 == 8)
  static CheckStatus checkThaiBach(int tuoiMu, bool isMale) {
    final int rem = (tuoiMu % 9 == 0) ? 9 : (tuoiMu % 9);
    final bool isThaiBach = isMale ? (rem == 4) : (rem == 8);
    return CheckStatus(
      title: 'Thái Bạch',
      detail: isMale ? 'Nam' : 'Nữ',
      isGood: !isThaiBach,
    );
  }

  // Tam Tai
  static CheckStatus checkTamTai(int birthYear, int buildYear) {
    final int bChi = LunarCalendarEngine.yearChiIndex(birthYear);
    final int tChi = LunarCalendarEngine.yearChiIndex(buildYear);
    bool isTamTai = false;
    if ([8, 0, 4].contains(bChi) && [2, 3, 4].contains(tChi)) isTamTai = true;
    if ([2, 6, 10].contains(bChi) && [8, 9, 10].contains(tChi)) isTamTai = true;
    if ([11, 3, 7].contains(bChi) && [5, 6, 7].contains(tChi)) isTamTai = true;
    if ([5, 9, 1].contains(bChi) && [11, 0, 1].contains(tChi)) isTamTai = true;
    return CheckStatus(
      title: 'Tam Tai',
      detail: isTamTai ? 'Phạm Tam Tai' : 'Không phạm',
      isGood: !isTamTai,
    );
  }

  static (String, bool) _canRelation(int canA, int canB) {
    if ((canA - canB).abs() == 5) return ('Hợp hóa', true);
    if ((canA - canB).abs() == 4 || (canA - canB).abs() == 6) {
      return ('Tương xung', false);
    }
    if (canA == canB) return ('Đồng Can', true);
    return ('Bình hòa', true);
  }

  static (String, bool) _chiRelation(int chiA, int chiB) {
    const lucHop = [1, 0, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2];
    if (chiA == chiB) return ('Đồng tuổi', true);
    if (lucHop[chiA] == chiB) return ('Lục hợp', true);
    if (chiA % 4 == chiB % 4) return ('Cùng nhóm Tam hợp', true);
    if ((chiA + 6) % 12 == chiB) return ('Lục xung', false);
    return ('Bình hòa', true);
  }

  static String _nguHanhFromNapAm(String napAm) {
    for (final e in ['Kim', 'Mộc', 'Thủy', 'Hỏa', 'Thổ']) {
      if (napAm.endsWith(e)) return e;
    }
    return '';
  }

  static TuoiLamNhaResult checkTuoiLamNha(int birthYear, int buildYear, bool isMale) {
    final int tuoiMu = buildYear - birthYear + 1;
    final int bCan = LunarCalendarEngine.yearCanIndex(birthYear);
    final int bChi = LunarCalendarEngine.yearChiIndex(birthYear);
    final int tCan = LunarCalendarEngine.yearCanIndex(buildYear);
    final int tChi = LunarCalendarEngine.yearChiIndex(buildYear);

    final ownerNapAm = LunarCalendarEngine.napAm(bCan, bChi);
    final buildNapAm = LunarCalendarEngine.napAm(tCan, tChi);
    final batTrach = LunarCalendarEngine.batTrach(birthYear, isMale);

    final ho = checkHoangOc(tuoiMu);
    final kl = checkKimLau(tuoiMu);
    final tb = checkThaiBach(tuoiMu, isMale);
    final tt = checkTamTai(birthYear, buildYear);

    final (canRel, canGood) = _canRelation(bCan, tCan);
    final (chiRel, chiGood) = _chiRelation(bChi, tChi);

    final List<String> badList = [];
    if (!ho.isGood) badList.add('Hoang Ốc');
    if (!kl.isGood) badList.add('Kim Lâu');
    if (!tb.isGood) badList.add('Thái Bạch');
    if (!tt.isGood) badList.add('Tam Tai');

    final bool favorable = badList.isEmpty;
    final List<BorrowAgeSuggestion> suggestions = [];

    if (!favorable) {
      // Find best borrowing ages (tuoiMu 30..75)
      final List<(int score, BorrowAgeSuggestion item)> candidates = [];
      for (int y = buildYear - 74; y <= buildYear - 29; y++) {
        final tm = buildYear - y + 1;
        if (!checkHoangOc(tm).isGood) continue;
        if (!checkKimLau(tm).isGood) continue;
        if (!checkThaiBach(tm, true).isGood) continue;
        if (!checkTamTai(y, buildYear).isGood) continue;

        final cCan = LunarCalendarEngine.yearCanIndex(y);
        final cChi = LunarCalendarEngine.yearChiIndex(y);
        final (chiOwner, ownerGood) = _chiRelation(cChi, bChi);
        final (chiBuild, buildGood) = _chiRelation(cChi, tChi);
        final (canBuild, canBuildGood) = _canRelation(cCan, tCan);

        int score = 0;
        if (ownerGood) score += 2;
        if (chiOwner.contains('Tam hợp') || chiOwner.contains('Lục hợp')) score += 3;
        if (buildGood) score += 2;
        if (canBuildGood) score += 1;

        candidates.add((
          score,
          BorrowAgeSuggestion(
            birthYear: y,
            canChi: LunarCalendarEngine.canChiYear(y),
            tuoiMu: tm,
            chiWithOwner: chiOwner,
            chiWithYear: chiBuild,
            canWithYear: canBuild,
            napAm: LunarCalendarEngine.napAm(cCan, cChi),
          ),
        ));
      }
      candidates.sort((a, b) => b.$1.compareTo(a.$1));
      suggestions.addAll(candidates.take(6).map((e) => e.$2));
    }

    return TuoiLamNhaResult(
      birthYear: birthYear,
      buildYear: buildYear,
      isMale: isMale,
      ownerCanChi: LunarCalendarEngine.canChiYear(birthYear),
      ownerTuoiMu: tuoiMu,
      ownerQuai: (batTrach['quai'] as String).split('(').first.trim(),
      ownerNapAm: ownerNapAm,
      buildCanChi: LunarCalendarEngine.canChiYear(buildYear),
      buildNapAm: buildNapAm,
      buildNguHanh: _nguHanhFromNapAm(buildNapAm),
      hoangOc: ho,
      kimLau: kl,
      thaiBach: tb,
      tamTai: tt,
      canRelation: canRel,
      canRelGood: canGood,
      chiRelation: chiRel,
      chiRelGood: chiGood,
      nguHanhRelation: '${_nguHanhFromNapAm(ownerNapAm)} ↔ ${_nguHanhFromNapAm(buildNapAm)}',
      isFavorable: favorable,
      summaryReason: favorable
          ? 'Không phạm Hoang Ốc, Kim Lâu, Thái Bạch, Tam Tai.'
          : 'Phạm: ${badList.join(', ')}.',
      borrowSuggestions: suggestions,
    );
  }

  static HuongNhaResult checkHuongNha(int birthYear, bool isMale) {
    final bt = LunarCalendarEngine.batTrach(birthYear, isMale);
    final bCan = LunarCalendarEngine.yearCanIndex(birthYear);
    final bChi = LunarCalendarEngine.yearChiIndex(birthYear);
    final napAm = LunarCalendarEngine.napAm(bCan, bChi);
    final tot = bt['huongTot'] as List<String>;
    final xau = bt['huongXau'] as List<String>;

    const totTypes = [
      ('Sinh Khí', 'Phúc lộc vẹn toàn, thu hút tài lộc và danh tiếng.'),
      ('Thiên Y', 'Gặp thiên thời, sức khỏe dồi dào, được quý nhân che chở.'),
      ('Diên Niên', 'Mọi sự ổn định, gia đạo hòa thuận, tình cảm bền vững.'),
      ('Phục Vị', 'Bình yên, vững vàng tinh thần, gặp nhiều sự giúp đỡ.'),
    ];
    const xauTypes = [
      ('Tuyệt Mệnh', 'Đại hung, dễ gặp tai họa, bệnh tật, hao tài.'),
      ('Ngũ Quỷ', 'Dễ gặp thị phi, mất việc, cãi vã, tai họa bất ngờ.'),
      ('Lục Sát', 'Gia đạo bất hòa, kiện tụng, xáo trộn tình cảm.'),
      ('Họa Hại', 'Gặp hung khí, trắc trở công việc, dễ thất thoát.'),
    ];

    final List<Map<String, String>> huongTot = List.generate(4, (i) => {
          'dir': tot[i],
          'type': totTypes[i].$1,
          'desc': totTypes[i].$2,
        });
    final List<Map<String, String>> huongXau = List.generate(4, (i) => {
          'dir': xau[i],
          'type': xauTypes[i].$1,
          'desc': xauTypes[i].$2,
        });

    final Map<String, Map<String, dynamic>> dirMap = {};
    for (final h in huongTot) {
      dirMap[h['dir']!] = {'type': h['type']!, 'desc': h['desc']!, 'isGood': true};
    }
    for (final h in huongXau) {
      dirMap[h['dir']!] = {'type': h['type']!, 'desc': h['desc']!, 'isGood': false};
    }

    return HuongNhaResult(
      birthYear: birthYear,
      isMale: isMale,
      canChi: LunarCalendarEngine.canChiYear(birthYear),
      quai: bt['quai'] as String,
      nhom: bt['nhom'] as String,
      napAm: napAm,
      doorAltarAdvice: '${tot[0]} (Sinh Khí), ${tot[3]} (Phục Vị) — ưu tiên đặt cửa chính, bàn thờ, phòng ngủ, phòng khách.',
      waterStairsAdvice: '${tot[0]} hoặc ${tot[1]} — phù hợp đặt bể cá, đường nước vào, cầu thang, phòng tắm.',
      kitchenWcAdvice: '${xau[0]}, ${xau[2]} — đặt bếp, nhà vệ sinh theo nguyên tắc “Tọa hung hướng cát” (cửa bếp quay về ${tot[0]}, ${tot[3]}).',
      huongTot: huongTot,
      huongXau: huongXau,
      directionByName: dirMap,
    );
  }
}
