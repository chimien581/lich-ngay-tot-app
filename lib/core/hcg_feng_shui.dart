import 'lunar_calendar.dart';

class LoBanReading {
  final String rulerTitle;
  final double cycleCm;
  final String cungLon;
  final String cungNho;
  final bool isGood;
  final String description;

  const LoBanReading({
    required this.rulerTitle,
    required this.cycleCm,
    required this.cungLon,
    required this.cungNho,
    required this.isGood,
    required this.description,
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
  // 52.2cm Thông thủy: 8 cung lớn x 5 cung nhỏ = 40 cung nhỏ
  static const List<String> _cung52Lon = [
    'Quý Nhân', 'Hiểm Họa', 'Thiên Tai', 'Thiên Tài',
    'Nhân Lộc', 'Cô Độc', 'Thiên Tặc', 'Tể Tướng',
  ];
  static const List<bool> _cung52Good = [
    true, false, false, true, true, false, false, true,
  ];
  static const List<List<String>> _cung52Nho = [
    ['Quyền lộc', 'Trung tín', 'Tác quan', 'Phát đạt', 'Thông minh'],
    ['Án thành', 'Hỗn nhân', 'Thất hiếu', 'Tai họa', 'Thường bệnh'],
    ['Hoàn tử', 'Quan tài', 'Thân tàn', 'Thất tài', 'Hệ quả'],
    ['Thi thơ', 'Văn học', 'Thanh quý', 'Tác lộc', 'Thiên lộc'],
    ['Trí tồn', 'Phú quý', 'Tiến bửu', 'Thập thiện', 'Văn chương'],
    ['Bạc nghịch', 'Vô vọng', 'Ly tán', 'Tửu thục', 'Dâm dục'],
    ['Phong bệnh', 'Chiêu ôn', 'Ôn tài', 'Ngục tù', 'Quang tài'],
    ['Đại tài', 'Thi thơ', 'Hoạch tài', 'Hiếu tử', 'Quý nhân'],
  ];
  static const List<String> _cung52Desc = [
    'Gia cảnh khả quan, làm ăn phát đạt, bạn bè trung thành, con cái thông minh hiếu thảo.',
    'Dễ gặp trắc trở, gia đạo bất hòa, hao tài tốn của, nên tránh kích thước này.',
    'Dễ gặp tai ương, ốm đau, hao tán tài sản, không nên dùng cho cửa thông thủy.',
    'Gặp nhiều may mắn về tài lộc, công danh, văn học, con cái đỗ đạt.',
    'Cuộc sống sung túc, phú quý, nhiều điều thiện lành và hanh thông.',
    'Dễ gặp cảnh cô đơn, hao tài, gia đạo bất an, nên tránh.',
    'Dễ gặp bệnh tật, tai họa bất ngờ, trộm cắp hoặc kiện tụng.',
    'Tốt cho công danh, đại tài, con cái hiếu thảo, gặp quý nhân phù trợ.',
  ];

  // 42.9cm Dương trạch: 8 cung lớn x 4 cung nhỏ = 32 cung nhỏ
  static const List<String> _cung42Lon = [
    'Tài', 'Bệnh', 'Ly', 'Nghĩa', 'Quan', 'Nạn', 'Hại', 'Mạng',
  ];
  static const List<bool> _cung42Good = [
    true, false, false, true, true, false, false, true,
  ];
  static const List<List<String>> _cung42Nho = [
    ['Tài đức', 'Bảo khố', 'Lục hợp', 'Nghênh phúc'],
    ['Thoái tài', 'Công sự', 'Lao chấp', 'Cô quả'],
    ['Trường khố', 'Kiếp tài', 'Quan quỷ', 'Thất thoát'],
    ['Thêm đinh', 'Ích lợi', 'Quý tử', 'Đại cát'],
    ['Thuận khoa', 'Hoành tài', 'Tiến ích', 'Phú quý'],
    ['Tử biệt', 'Thoái khẩu', 'Ly hương', 'Tài thất'],
    ['Tai chí', 'Tử tuyệt', 'Bệnh lâm', 'Khẩu thiệt'],
    ['Tài chí', 'Đăng khoa', 'Tiến bảo', 'Hưng vượng'],
  ];

  // 38.8cm Âm phần: 10 cung lớn x 4 cung nhỏ = 40 cung nhỏ
  static const List<String> _cung38Lon = [
    'Đinh', 'Hại', 'Vượng', 'Khổ', 'Nghĩa', 'Quan', 'Tử', 'Hưng', 'Thất', 'Tài',
  ];
  static const List<bool> _cung38Good = [
    true, false, true, false, true, true, false, true, false, true,
  ];
  static const List<List<String>> _cung38Nho = [
    ['Phúc tinh', 'Cấp đệ', 'Tài vượng', 'Đăng khoa'],
    ['Khẩu thiệt', 'Lâm bệnh', 'Tử tuyệt', 'Tài chí'],
    ['Thiên đức', 'Hỷ sự', 'Tiến bảo', 'Nạp phúc'],
    ['Thất thoát', 'Quan quỷ', 'Kiếp tài', 'Vô tự'],
    ['Đại cát', 'Tài vượng', 'Lợi ích', 'Thiên khố'],
    ['Phú quý', 'Tiến bảo', 'Tài lộc', 'Thuận khoa'],
    ['Ly hương', 'Tử biệt', 'Thoái đinh', 'Thất tài'],
    ['Đăng khoa', 'Quý tử', 'Thêm đinh', 'Hưng vượng'],
    ['Cô quả', 'Lao chấp', 'Công sự', 'Thoái tài'],
    ['Nghênh phúc', 'Lục hợp', 'Tiến bảo', 'Tài đức'],
  ];

  static List<LoBanReading> evaluateLoBan(double mmValue) {
    final cm = (mmValue / 10).toStringAsFixed(1);

    LoBanReading eval(
      String title,
      double cycleMm,
      List<String> lon,
      List<bool> good,
      List<List<String>> nho,
      List<String>? descs,
    ) {
      final mod = mmValue % cycleMm;
      final ratio = mod / cycleMm;
      final bigIdx = (ratio * lon.length).floor().clamp(0, lon.length - 1);
      final subCount = nho[bigIdx].length;
      final subRatio = (ratio * lon.length) - bigIdx;
      final subIdx = (subRatio * subCount).floor().clamp(0, subCount - 1);
      final isGood = good[bigIdx];
      final cungLon = lon[bigIdx];
      final cungNho = nho[bigIdx][subIdx];
      final note = descs != null
          ? descs[bigIdx]
          : (isGood
              ? 'Kích thước $cm cm thuộc cung $cungNho ($cungLon) — Cát lợi, nên sử dụng.'
              : 'Kích thước $cm cm thuộc cung $cungNho ($cungLon) — Hung, nên điều chỉnh.');

      return LoBanReading(
        rulerTitle: title,
        cycleCm: cycleMm / 10,
        cungLon: cungLon,
        cungNho: cungNho,
        isGood: isGood,
        description: note,
      );
    }

    return [
      eval('Thước 52.2cm (Thông thủy)', 522.0, _cung52Lon, _cung52Good, _cung52Nho, _cung52Desc),
      eval('Thước 42.9cm (Dương trạch)', 429.0, _cung42Lon, _cung42Good, _cung42Nho, null),
      eval('Thước 38.8cm (Âm phần)', 388.0, _cung38Lon, _cung38Good, _cung38Nho, null),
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
