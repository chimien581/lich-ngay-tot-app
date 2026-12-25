import 'package:flutter_test/flutter_test.dart';
import 'package:lich_ngay_tot/core/hcg_feng_shui.dart';
import 'package:lich_ngay_tot/core/lunar_calendar.dart';
import 'package:lich_ngay_tot/services/app_update_service.dart';
import 'package:lich_ngay_tot/services/voice_service.dart';

void main() {
  test('24/12/2026 matches lichngaytot.com lunar & almanac values', () {
    final almanac = LunarCalendarEngine.buildDailyAlmanac(DateTime(2026, 12, 24));
    expect(almanac.lunarDate.day, 16);
    expect(almanac.lunarDate.month, 11);
    expect(almanac.lunarDate.year, 2026);
    expect(almanac.canChiYear, 'Bính Ngọ');
    expect(almanac.canChiMonth, 'Canh Tý');
    expect(almanac.canChiDay, 'Nhâm Thân');
    expect(almanac.isHoangDaoDay, true);
    expect(almanac.tietKhi, 'Đông chí');
    expect(
      almanac.hoangDaoHours.map((h) => h.canChi).toList(),
      ['Canh Tý', 'Tân Sửu', 'Giáp Thìn', 'Ất Tị', 'Đinh Mùi', 'Canh Tuất'],
    );
  });

  test('Tet Nguyen Dan 2026 lunarToSolar roundtrip', () {
    final tet2026 = LunarCalendarEngine.lunarToSolar(1, 1, 2026, false);
    expect(tet2026.year, 2026);
    expect(tet2026.month, 2);
    expect(tet2026.day, 17);
  });

  test('Sao Han, Bat Trach, and Than So Hoc produce valid outputs', () {
    final sao = LunarCalendarEngine.saoHanCuuDieu(1996, 2026, true);
    expect(sao['tuoiMu'], contains('31 tuổi'));
    expect(sao['menh'], 'Giản Hạ Thủy');

    final bt = LunarCalendarEngine.batTrach(1996, true);
    expect(bt['quai'], isNotEmpty);
    expect((bt['huongTot'] as List).length, 4);

    final num = LunarCalendarEngine.thanSoHoc('Nguyễn Văn An', DateTime(1996, 12, 24));
    expect(num['soChuDao']! > 0, true);
  });

  test('AppUpdateService version comparison works', () {
    expect(AppUpdateService.isNewerVersion('v1.0.1', '1.0.0'), true);
    expect(AppUpdateService.isNewerVersion('1.1.0', '1.0.9'), true);
    expect(AppUpdateService.isNewerVersion('v1.0.0', '1.0.0'), false);
    expect(AppUpdateService.isNewerVersion('0.9.9', '1.0.0'), false);
  });

  test('HcgFengShuiEngine matches kientruchcg.com results', () {
    final loban = HcgFengShuiEngine.evaluateLoBan(1080);
    expect(loban.length, 3);
    expect(loban[0].cungLon, 'QUÝ NHÂN');
    expect(loban[0].cungNho, 'Tác Quan');
    expect(loban[0].isGood, true);

    final favorable = HcgFengShuiEngine.checkTuoiLamNha(1990, 2026, true);
    expect(favorable.isFavorable, true);
    expect(favorable.hoangOc.detail, 'Tứ Tấn Tài');
    expect(favorable.kimLau.detail, 'Đoài');

    final unfavorable = HcgFengShuiEngine.checkTuoiLamNha(1991, 2026, true);
    expect(unfavorable.isFavorable, false);
    expect(unfavorable.hoangOc.detail, 'Tam Địa Sát');
    expect(unfavorable.kimLau.detail, 'Khôn · Kim Lâu Thân');
    expect(unfavorable.borrowSuggestions.isNotEmpty, true);

    final huongNam = HcgFengShuiEngine.checkHuongNha(1990, true);
    expect(huongNam.quai, 'Khảm (Thủy)');
    expect(huongNam.nhom, 'Đông Tứ Mệnh');

    final huongNu = HcgFengShuiEngine.checkHuongNha(1990, false);
    expect(huongNu.quai, 'Cấn (Thổ)');
    expect(huongNu.nhom, 'Tây Tứ Mệnh');
  });

  test('VietnameseTtsNormalizer handles Roman numerals, domains & abbreviations', () {
    expect(VietnameseTtsNormalizer.normalize('I. Tổng quan lichngaytot.com'),
        'một la mã. Tổng quan lịch ngày tốt chấm com');
    expect(VietnameseTtsNormalizer.normalize('II. Ngày 16 ÂL, 81 cm, 50%'),
        'hai la mã. Ngày 16 Âm lịch, 81 xăng ti mét, 50 phần trăm');
  });
}
