class UserProfile {
  final String name;
  final DateTime? birthDate;
  final bool isMale;

  const UserProfile({
    this.name = '',
    this.birthDate,
    this.isMale = true,
  });

  bool get isConfigured => birthDate != null;

  UserProfile copyWith({
    String? name,
    DateTime? birthDate,
    bool? isMale,
  }) {
    return UserProfile(
      name: name ?? this.name,
      birthDate: birthDate ?? this.birthDate,
      isMale: isMale ?? this.isMale,
    );
  }
}

class LunarDate {
  final int day;
  final int month;
  final int year;
  final bool isLeapMonth;
  final int julianDay;

  const LunarDate({
    required this.day,
    required this.month,
    required this.year,
    required this.isLeapMonth,
    required this.julianDay,
  });
}

class HourSlot {
  final String canChi;
  final String timeRange;
  final String starName;
  final bool isHoangDao;

  const HourSlot({
    required this.canChi,
    required this.timeRange,
    required this.starName,
    required this.isHoangDao,
  });
}

class TrucInfo {
  final String name;
  final String rating;
  final String nenLam;
  final String kiengCu;

  const TrucInfo({
    required this.name,
    required this.rating,
    required this.nenLam,
    required this.kiengCu,
  });
}

class NhiThapBatTuInfo {
  final String name;
  final String nguHanh;
  final String animal;
  final bool isGood;
  final String nenLam;
  final String kiengCu;
  final String poem;

  const NhiThapBatTuInfo({
    required this.name,
    required this.nguHanh,
    required this.animal,
    required this.isGood,
    required this.nenLam,
    required this.kiengCu,
    this.poem = '',
  });
}

class LyThuanPhongSlot {
  final String timeRange;
  final String name;
  final bool isGood;
  final String description;

  const LyThuanPhongSlot({
    required this.timeRange,
    required this.name,
    required this.isGood,
    required this.description,
  });
}

class DailyAlmanacData {
  final DateTime solarDate;
  final LunarDate lunarDate;
  final String weekdayName;
  final String canChiYear;
  final String canChiMonth;
  final String canChiDay;
  final String dayZodiacAnimal;
  final bool isHoangDaoDay;
  final String hoangDaoStarName;
  final String tietKhi;
  final String napAm;
  final String nguHanhDetail;
  final String tuoiXungKhac;
  final String lucHopTamHop;
  final String hyThan;
  final String taiThan;
  final String hacThan;
  final TrucInfo truc;
  final NhiThapBatTuInfo saoNhiThapBatTu;
  final List<HourSlot> hoangDaoHours;
  final List<HourSlot> hacDaoHours;
  final List<LyThuanPhongSlot> lyThuanPhongSlots;
  final String khongMinhDay;
  final String quote;
  final String quoteAuthor;

  // Live-enriched fields from lichngaytot.com (when online)
  final List<String> saoTot;
  final List<String> saoXau;
  final String nhanThan;
  final String thaiThan;
  final String sunHaNoi;
  final String sunHcm;
  final bool isLiveSynced;

  const DailyAlmanacData({
    required this.solarDate,
    required this.lunarDate,
    required this.weekdayName,
    required this.canChiYear,
    required this.canChiMonth,
    required this.canChiDay,
    required this.dayZodiacAnimal,
    required this.isHoangDaoDay,
    required this.hoangDaoStarName,
    required this.tietKhi,
    required this.napAm,
    required this.nguHanhDetail,
    required this.tuoiXungKhac,
    required this.lucHopTamHop,
    required this.hyThan,
    required this.taiThan,
    required this.hacThan,
    required this.truc,
    required this.saoNhiThapBatTu,
    required this.hoangDaoHours,
    required this.hacDaoHours,
    required this.lyThuanPhongSlots,
    required this.khongMinhDay,
    required this.quote,
    required this.quoteAuthor,
    this.saoTot = const [],
    this.saoXau = const [],
    this.nhanThan = '',
    this.thaiThan = '',
    this.sunHaNoi = 'Mọc: 06:30 | Lặn: 17:26',
    this.sunHcm = 'Mọc: 06:06 | Lặn: 17:38',
    this.isLiveSynced = false,
  });

  DailyAlmanacData copyWith({
    String? quote,
    String? quoteAuthor,
    List<String>? saoTot,
    List<String>? saoXau,
    String? nhanThan,
    String? thaiThan,
    String? sunHaNoi,
    String? sunHcm,
    String? tietKhi,
    bool? isLiveSynced,
  }) {
    return DailyAlmanacData(
      solarDate: solarDate,
      lunarDate: lunarDate,
      weekdayName: weekdayName,
      canChiYear: canChiYear,
      canChiMonth: canChiMonth,
      canChiDay: canChiDay,
      dayZodiacAnimal: dayZodiacAnimal,
      isHoangDaoDay: isHoangDaoDay,
      hoangDaoStarName: hoangDaoStarName,
      tietKhi: tietKhi ?? this.tietKhi,
      napAm: napAm,
      nguHanhDetail: nguHanhDetail,
      tuoiXungKhac: tuoiXungKhac,
      lucHopTamHop: lucHopTamHop,
      hyThan: hyThan,
      taiThan: taiThan,
      hacThan: hacThan,
      truc: truc,
      saoNhiThapBatTu: saoNhiThapBatTu,
      hoangDaoHours: hoangDaoHours,
      hacDaoHours: hacDaoHours,
      lyThuanPhongSlots: lyThuanPhongSlots,
      khongMinhDay: khongMinhDay,
      quote: quote ?? this.quote,
      quoteAuthor: quoteAuthor ?? this.quoteAuthor,
      saoTot: saoTot ?? this.saoTot,
      saoXau: saoXau ?? this.saoXau,
      nhanThan: nhanThan ?? this.nhanThan,
      thaiThan: thaiThan ?? this.thaiThan,
      sunHaNoi: sunHaNoi ?? this.sunHaNoi,
      sunHcm: sunHcm ?? this.sunHcm,
      isLiveSynced: isLiveSynced ?? this.isLiveSynced,
    );
  }
}

class ArticleItem {
  final String title;
  final String url;
  final String imageUrl;
  final String summary;
  final String category;

  const ArticleItem({
    required this.title,
    required this.url,
    required this.imageUrl,
    required this.summary,
    required this.category,
  });
}

class ArticleDetail {
  final String title;
  final String url;
  final String publishedAt;
  final String sapo;
  final List<ArticleBlock> blocks;

  const ArticleDetail({
    required this.title,
    required this.url,
    required this.publishedAt,
    required this.sapo,
    required this.blocks,
  });
}

enum ArticleBlockType { heading, paragraph, image, quote }

class ArticleBlock {
  final ArticleBlockType type;
  final String content;

  const ArticleBlock({
    required this.type,
    required this.content,
  });
}

class CategoryChannel {
  final String id;
  final String title;
  final String path;
  final String subtitle;

  const CategoryChannel({
    required this.id,
    required this.title,
    required this.path,
    required this.subtitle,
  });
}

class NumerologyIndex {
  final String label;
  final String value;

  const NumerologyIndex({required this.label, required this.value});
}

class NumerologyReport {
  final String fullName;
  final String birthDateText;
  final String mainNumber;
  final List<NumerologyIndex> indices;
  final List<ArticleBlock> blocks;
  final bool isFromWeb;

  const NumerologyReport({
    required this.fullName,
    required this.birthDateText,
    required this.mainNumber,
    required this.indices,
    required this.blocks,
    required this.isFromWeb,
  });
}
