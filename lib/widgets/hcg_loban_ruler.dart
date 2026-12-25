import 'package:flutter/material.dart';
import '../core/hcg_feng_shui.dart';
import '../core/theme.dart';
import 'voice_input_button.dart';

class HcgLoBanRulerWidget extends StatefulWidget {
  final double initialMm;

  const HcgLoBanRulerWidget({super.key, this.initialMm = 1080});

  @override
  State<HcgLoBanRulerWidget> createState() => _HcgLoBanRulerWidgetState();
}

class _HcgLoBanRulerWidgetState extends State<HcgLoBanRulerWidget> {
  late double _mmValue;
  late final TextEditingController _mmCtrl;
  static const double _pxPerMm = 5.4;

  @override
  void initState() {
    super.initState();
    _mmValue = widget.initialMm;
    _mmCtrl = TextEditingController(text: _mmValue.round().toString());
  }

  @override
  void dispose() {
    _mmCtrl.dispose();
    super.dispose();
  }

  void _setMm(double val) {
    final clamped = val.clamp(0.0, 5000.0);
    setState(() {
      _mmValue = clamped;
      _mmCtrl.text = clamped.round().toString();
    });
  }

  @override
  Widget build(BuildContext context) {
    final readings = HcgFengShuiEngine.evaluateLoBan(_mmValue);
    final cmStr = (_mmValue / 10).toStringAsFixed(1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // HCG Header
        const Text(
          'Thước lỗ ban Online',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: Color(0xFFD40001),
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Tra cứu thước lỗ ban online chuẩn Kiến Trúc HCG — kéo thước ngang hoặc nhập số đo (mm).',
          style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
        ),
        const SizedBox(height: 12),

        // Interactive 3-Ruler Container with Centered Orange Input + Vertical Hairline
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.borderGray),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              // Top Orange Input Row (#sodo)
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 10, 10, 6),
                child: Row(
                  children: [
                    VoiceInputButton(
                      controller: _mmCtrl,
                      tooltip: 'Đọc số đo mm',
                      onRecognized: (v) {
                        final digits = v.replaceAll(RegExp(r'[^0-9]'), '');
                        final parsed = double.tryParse(digits);
                        if (parsed != null) _setMm(parsed);
                      },
                    ),
                    const Spacer(),
                    Container(
                      width: 96,
                      height: 38,
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFFF59E0B), width: 1.8),
                        borderRadius: BorderRadius.circular(4),
                        color: Colors.white,
                      ),
                      alignment: Alignment.center,
                      child: TextField(
                        controller: _mmCtrl,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFFD40001),
                        ),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                        onSubmitted: (v) {
                          final parsed = double.tryParse(v.trim());
                          if (parsed != null) _setMm(parsed);
                        },
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'mm',
                      style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppTheme.textDark),
                    ),
                    const Spacer(),
                    const Row(
                      children: [
                        Icon(Icons.swipe, size: 15, color: AppTheme.goldAccent),
                        SizedBox(width: 3),
                        Text('Kéo thước', style: TextStyle(fontSize: 11, color: AppTheme.textMuted, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ],
                ),
              ),

              // 3 Stacked Synchronized Draggable Rulers with Vertical Orange Hairline
              GestureDetector(
                onHorizontalDragUpdate: (details) {
                  _setMm(_mmValue - details.delta.dx / _pxPerMm);
                },
                child: Stack(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSingleRuler(
                          title: 'Thước Lỗ Ban 52.2cm: Khoảng thông thủy (cửa, cửa sổ...)',
                          cycleMm: 522.0,
                          cungLon: HcgFengShuiEngine.cung52Lon,
                          cungGood: HcgFengShuiEngine.cung52Good,
                          cungNho: HcgFengShuiEngine.cung52NhoFlat,
                        ),
                        _buildSingleRuler(
                          title: 'Thước Lỗ Ban 42.9cm (Dương trạch): Khối xây dựng (bếp, bệ...)',
                          cycleMm: 429.0,
                          cungLon: HcgFengShuiEngine.cung42Lon,
                          cungGood: HcgFengShuiEngine.cung42Good,
                          cungNho: HcgFengShuiEngine.cung42NhoFlat,
                        ),
                        _buildSingleRuler(
                          title: 'Thước Lỗ Ban 38.8cm (Âm phần): Đồ nội thất (bàn thờ, tủ...)',
                          cycleMm: 388.0,
                          cungLon: HcgFengShuiEngine.cung38Lon,
                          cungGood: HcgFengShuiEngine.cung38Good,
                          cungNho: HcgFengShuiEngine.cung38NhoFlat,
                        ),
                      ],
                    ),
                    // Fixed Center Vertical Orange Hairline (#thanhdo)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: Center(
                          child: Container(
                            width: 1.8,
                            color: const Color(0xFFF59E0B),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Fine adjustment strip
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _stepBtn('-10mm', () => _setMm(_mmValue - 10)),
                    _stepBtn('-1mm', () => _setMm(_mmValue - 1)),
                    Text(
                      '$cmStr cm (${_mmValue.round()} mm)',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppTheme.primaryRed),
                    ),
                    _stepBtn('+1mm', () => _setMm(_mmValue + 1)),
                    _stepBtn('+10mm', () => _setMm(_mmValue + 10)),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Yellow-tinted HCG Interpretation Box (.box_huongdan)
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFBEB),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFFDE68A)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: readings.map((r) {
              final color = r.isGood ? const Color(0xFFFF0000) : const Color(0xFF1E1E1E);
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      r.rulerTitle.split(':').first,
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: AppTheme.textDark),
                    ),
                    const SizedBox(height: 3),
                    RichText(
                      text: TextSpan(
                        style: const TextStyle(fontSize: 13, color: AppTheme.textDark, height: 1.4),
                        children: [
                          TextSpan(text: 'Độ dài $cmStr cm thuộc Cung '),
                          TextSpan(
                            text: r.cungNho.toUpperCase(),
                            style: TextStyle(fontWeight: FontWeight.w800, color: color),
                          ),
                          const TextSpan(text: ' nằm trong khoảng '),
                          TextSpan(
                            text: '${r.cungLon.toUpperCase()} - ${r.isGood ? "TỐT" : "XẤU"}',
                            style: TextStyle(fontWeight: FontWeight.w800, color: color),
                          ),
                          TextSpan(text: ': ${r.description}'),
                        ],
                      ),
                    ),
                    if (r.usageNote.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        r.usageNote,
                        style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: AppTheme.textMuted),
                      ),
                    ],
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _stepBtn(String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: AppTheme.footerGray,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: AppTheme.borderGray),
        ),
        child: Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
      ),
    );
  }

  Widget _buildSingleRuler({
    required String title,
    required double cycleMm,
    required List<String> cungLon,
    required List<bool> cungGood,
    required List<String> cungNho,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 6, 10, 4),
          child: Text(
            title,
            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppTheme.textDark),
          ),
        ),
        SizedBox(
          height: 98,
          width: double.infinity,
          child: CustomPaint(
            painter: _LoBanTapePainter(
              centerMm: _mmValue,
              pxPerMm: _pxPerMm,
              cycleMm: cycleMm,
              cungLon: cungLon,
              cungGood: cungGood,
              cungNho: cungNho,
            ),
          ),
        ),
      ],
    );
  }
}

class _LoBanTapePainter extends CustomPainter {
  final double centerMm;
  final double pxPerMm;
  final double cycleMm;
  final List<String> cungLon;
  final List<bool> cungGood;
  final List<String> cungNho;

  _LoBanTapePainter({
    required this.centerMm,
    required this.pxPerMm,
    required this.cycleMm,
    required this.cungLon,
    required this.cungGood,
    required this.cungNho,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final leftMm = centerMm - centerX / pxPerMm;
    final rightMm = centerMm + centerX / pxPerMm;

    final tickPaint = Paint()
      ..color = const Color(0xFF555555)
      ..strokeWidth = 1.0;

    final borderPaint = Paint()
      ..color = const Color(0xFFAAAAAA)
      ..strokeWidth = 0.8;

    // 1. Draw mm / cm ruler ticks (top 26px)
    const double rulerTopH = 26;
    canvas.drawLine(const Offset(0, 0), Offset(size.width, 0), tickPaint);

    final int startMm = leftMm.floor().clamp(0, 100000);
    final int endMm = rightMm.ceil().clamp(0, 100000);

    for (int mm = startMm; mm <= endMm; mm++) {
      final x = centerX + (mm - centerMm) * pxPerMm;
      final bool isCm = mm % 10 == 0;
      final bool isHalfCm = mm % 5 == 0;
      final double tickH = isCm ? 11 : (isHalfCm ? 7 : 4);
      canvas.drawLine(Offset(x, 0), Offset(x, tickH), tickPaint);

      if (isCm) {
        final cmLabel = mm == 0 ? 'cm' : '${mm ~/ 10} cm';
        final tp = TextPainter(
          text: TextSpan(
            text: cmLabel,
            style: const TextStyle(fontSize: 9, color: Color(0xFF333333), fontWeight: FontWeight.w600),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(x - tp.width / 2, 12));
      }
    }

    // 2. Draw Cung Lớn (row 1: 26..56) and Cung Nhỏ (row 2: 56..92) + bottom red/black bar (92..97)
    final double subWidthMm = cycleMm / cungNho.length;
    final double bigWidthMm = cycleMm / cungLon.length;

    final int firstBig = (leftMm / bigWidthMm).floor().clamp(0, 10000);
    final int lastBig = (rightMm / bigWidthMm).ceil().clamp(0, 10000);

    for (int b = firstBig; b <= lastBig; b++) {
      final int bigIdx = b % cungLon.length;
      final bool isGood = cungGood[bigIdx];
      final Color txtColor = isGood ? const Color(0xFFFF0000) : const Color(0xFF111111);

      final x1 = centerX + (b * bigWidthMm - centerMm) * pxPerMm;
      final x2 = centerX + ((b + 1) * bigWidthMm - centerMm) * pxPerMm;

      // Top & vertical borders
      canvas.drawRect(Rect.fromLTRB(x1, rulerTopH, x2, 56), borderPaint..style = PaintingStyle.stroke);

      // Bottom thick color bar
      final barPaint = Paint()..color = txtColor;
      canvas.drawRect(Rect.fromLTRB(x1, 92, x2, 97), barPaint);

      // Cung Lớn label
      final tpBig = TextPainter(
        text: TextSpan(
          text: cungLon[bigIdx],
          style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: txtColor),
        ),
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
        maxLines: 1,
      )..layout(maxWidth: (x2 - x1 - 6).clamp(1, 500));
      if (x2 - x1 > tpBig.width + 4) {
        tpBig.paint(canvas, Offset((x1 + x2) / 2 - tpBig.width / 2, rulerTopH + 8));
      }
    }

    final int firstSub = (leftMm / subWidthMm).floor().clamp(0, 100000);
    final int lastSub = (rightMm / subWidthMm).ceil().clamp(0, 100000);

    for (int s = firstSub; s <= lastSub; s++) {
      final int subIdx = s % cungNho.length;
      final int subsPerBig = cungNho.length ~/ cungLon.length;
      final int bigIdx = (subIdx ~/ subsPerBig) % cungLon.length;
      final bool isGood = cungGood[bigIdx];
      final Color txtColor = isGood ? const Color(0xFFFF0000) : const Color(0xFF111111);

      final x1 = centerX + (s * subWidthMm - centerMm) * pxPerMm;
      final x2 = centerX + ((s + 1) * subWidthMm - centerMm) * pxPerMm;

      canvas.drawRect(Rect.fromLTRB(x1, 56, x2, 92), borderPaint..style = PaintingStyle.stroke);

      final tpSub = TextPainter(
        text: TextSpan(
          text: cungNho[subIdx],
          style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: txtColor, height: 1.15),
        ),
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
        maxLines: 2,
      )..layout(maxWidth: (x2 - x1 - 4).clamp(1, 300));
      tpSub.paint(
        canvas,
        Offset(
          (x1 + x2) / 2 - tpSub.width / 2,
          56 + (36 - tpSub.height) / 2,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LoBanTapePainter oldDelegate) {
    return oldDelegate.centerMm != centerMm;
  }
}
