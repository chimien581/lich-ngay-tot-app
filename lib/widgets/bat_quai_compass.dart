import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/theme.dart';

class BatQuaiCompass extends StatefulWidget {
  final Map<String, Map<String, dynamic>> directionByName;

  const BatQuaiCompass({
    super.key,
    required this.directionByName,
  });

  @override
  State<BatQuaiCompass> createState() => _BatQuaiCompassState();
}

class _BatQuaiCompassState extends State<BatQuaiCompass> {
  double _angleDeg = 0; // 0 = Bắc

  static const List<String> _dirs = [
    'Bắc', 'Đông Bắc', 'Đông', 'Đông Nam',
    'Nam', 'Tây Nam', 'Tây', 'Tây Bắc',
  ];

  String get _currentDir {
    final normalized = (_angleDeg % 360 + 360) % 360;
    final idx = ((normalized + 22.5) ~/ 45) % 8;
    return _dirs[idx];
  }

  @override
  Widget build(BuildContext context) {
    final dir = _currentDir;
    final info = widget.directionByName[dir];
    final isGood = info?['isGood'] == true;
    final typeName = info?['type'] as String? ?? '';
    final desc = info?['desc'] as String? ?? '';

    return Column(
      children: [
        GestureDetector(
          onPanUpdate: (details) {
            final box = context.findRenderObject() as RenderBox?;
            if (box == null) return;
            final center = Offset(box.size.width / 2, 110);
            final pos = details.localPosition - center;
            final rad = math.atan2(pos.dx, -pos.dy);
            setState(() {
              _angleDeg = (rad * 180 / math.pi + 360) % 360;
            });
          },
          child: SizedBox(
            width: 220,
            height: 220,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 210,
                  height: 210,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.creamSurface,
                    border: Border.all(color: AppTheme.primaryRed, width: 2.5),
                  ),
                ),
                ...List.generate(8, (i) {
                  final deg = i * 45.0;
                  final rad = (deg - 90) * math.pi / 180;
                  final dName = _dirs[i];
                  final dGood = widget.directionByName[dName]?['isGood'] == true;
                  final dx = 76 * math.cos(rad);
                  final dy = 76 * math.sin(rad);
                  return Transform.translate(
                    offset: Offset(dx, dy),
                    child: InkWell(
                      onTap: () => setState(() => _angleDeg = deg),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                        decoration: BoxDecoration(
                          color: dName == dir
                              ? (dGood ? AppTheme.goodGreen : AppTheme.badOrange)
                              : Colors.white.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          dName,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: dName == dir
                                ? Colors.white
                                : (dGood ? AppTheme.goodGreen : AppTheme.badOrange),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
                // Rotating needle
                Transform.rotate(
                  angle: _angleDeg * math.pi / 180,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 46,
                        decoration: const BoxDecoration(
                          color: AppTheme.primaryRed,
                          borderRadius: BorderRadius.vertical(top: Radius.circular(4)),
                        ),
                      ),
                      Container(
                        width: 6,
                        height: 46,
                        decoration: const BoxDecoration(
                          color: AppTheme.textDark,
                          borderRadius: BorderRadius.vertical(bottom: Radius.circular(4)),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppTheme.primaryRed, width: 2),
                  ),
                  alignment: Alignment.center,
                  child: const Text('☯', style: TextStyle(fontSize: 18, color: AppTheme.primaryRed)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Slider(
          value: _angleDeg,
          min: 0,
          max: 359,
          activeColor: AppTheme.primaryRed,
          onChanged: (v) => setState(() => _angleDeg = v),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isGood ? AppTheme.goodBg : AppTheme.badBg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: isGood ? AppTheme.goodGreen : AppTheme.badOrange),
          ),
          child: Text(
            '${_angleDeg.round()}° — Hướng $dir: $typeName (${isGood ? "TỐT" : "XẤU"})\n$desc',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: isGood ? AppTheme.goodGreen : AppTheme.badOrange,
            ),
          ),
        ),
      ],
    );
  }
}
