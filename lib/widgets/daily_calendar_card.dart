import 'dart:async';
import 'package:flutter/material.dart';
import '../core/lunar_calendar.dart';
import '../core/theme.dart';
import '../models/models.dart';

class DailyCalendarCard extends StatefulWidget {
  final DailyAlmanacData data;
  final ValueChanged<DateTime> onDateChanged;
  final VoidCallback? onViewDetail;

  const DailyCalendarCard({
    super.key,
    required this.data,
    required this.onDateChanged,
    this.onViewDetail,
  });

  @override
  State<DailyCalendarCard> createState() => _DailyCalendarCardState();
}

class _DailyCalendarCardState extends State<DailyCalendarCard> {
  late Timer _timer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() => _now = DateTime.now());
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.data;
    final lunar = d.lunarDate;
    final dChi = LunarCalendarEngine.dayChiIndex(lunar.julianDay);
    final emoji = LunarCalendarEngine.chiEmojis[dChi];
    final currentHourCanChi = LunarCalendarEngine.canChiHour(_now.hour, lunar.julianDay);
    final timeStr =
        '${_now.hour.toString().padLeft(2, '0')}:${_now.minute.toString().padLeft(2, '0')}:${_now.second.toString().padLeft(2, '0')}';

    final today = DateTime.now();
    final isToday = d.solarDate.year == today.year &&
        d.solarDate.month == today.month &&
        d.solarDate.day == today.day;
    final yesterday = DateTime(today.year, today.month, today.day - 1);
    final isYesterday = d.solarDate.year == yesterday.year &&
        d.solarDate.month == yesterday.month &&
        d.solarDate.day == yesterday.day;
    final tomorrow = DateTime(today.year, today.month, today.day + 1);
    final isTomorrow = d.solarDate.year == tomorrow.year &&
        d.solarDate.month == tomorrow.month &&
        d.solarDate.day == tomorrow.day;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.blushBorder),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryRed.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Top Blush Pink Solar Block
          Container(
            width: double.infinity,
            color: AppTheme.blushPink,
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
            child: Column(
              children: [
                // Month & Year Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.chevron_left, color: AppTheme.primaryRed),
                      onPressed: () => widget.onDateChanged(
                        DateTime(d.solarDate.year, d.solarDate.month - 1, d.solarDate.day),
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                    Text(
                      'THÁNG ${d.solarDate.month} NĂM ${d.solarDate.year}',
                      style: const TextStyle(
                        color: AppTheme.textDark,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        letterSpacing: 0.4,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.chevron_right, color: AppTheme.primaryRed),
                      onPressed: () => widget.onDateChanged(
                        DateTime(d.solarDate.year, d.solarDate.month + 1, d.solarDate.day),
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
                // Huge Solar Day + Prev/Next Day
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new, size: 20, color: AppTheme.textMuted),
                      onPressed: () => widget.onDateChanged(
                        d.solarDate.subtract(const Duration(days: 1)),
                      ),
                    ),
                    Column(
                      children: [
                        Text(
                          '${d.solarDate.day}',
                          style: const TextStyle(
                            fontSize: 64,
                            height: 1.0,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.primaryRed,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          d.weekdayName.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textDark,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.arrow_forward_ios, size: 20, color: AppTheme.textMuted),
                      onPressed: () => widget.onDateChanged(
                        d.solarDate.add(const Duration(days: 1)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // Daily Quote
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Column(
                    children: [
                      Text(
                        '“${d.quote}”',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontStyle: FontStyle.italic,
                          color: AppTheme.darkRed,
                          height: 1.35,
                        ),
                      ),
                      if (d.quoteAuthor.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          '- ${d.quoteAuthor} -',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppTheme.textMuted,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Lower Cream Lunar & Auspicious Panel
          Container(
            width: double.infinity,
            color: AppTheme.creamSurface,
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left Sub-Column: Lunar Day, Can Chi, Live Clock, Tiet Khi
                Expanded(
                  flex: 10,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(emoji, style: const TextStyle(fontSize: 24)),
                          const SizedBox(width: 8),
                          Text(
                            '${lunar.day}',
                            style: const TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.primaryRed,
                              height: 1,
                            ),
                          ),
                          if (lunar.isLeapMonth)
                            const Padding(
                              padding: EdgeInsets.only(left: 4),
                              child: Text(
                                '(Nhuận)',
                                style: TextStyle(fontSize: 11, color: AppTheme.primaryRed),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: d.isHoangDaoDay ? AppTheme.goodBg : AppTheme.badBg,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: d.isHoangDaoDay
                                ? AppTheme.goodGreen.withValues(alpha: 0.35)
                                : AppTheme.badOrange.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Text(
                          d.isHoangDaoDay ? 'Ngày Hoàng đạo' : 'Ngày Hắc đạo',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: d.isHoangDaoDay ? AppTheme.goodGreen : AppTheme.badOrange,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      _infoLine('Năm', d.canChiYear),
                      _infoLine('Tháng', d.canChiMonth),
                      _infoLine('Ngày', d.canChiDay),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.access_time, size: 13, color: AppTheme.primaryRed),
                          const SizedBox(width: 4),
                          Text(
                            timeStr,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.primaryRed,
                            ),
                          ),
                        ],
                      ),
                      _infoLine('Giờ', currentHourCanChi),
                      _infoLine('Tiết khí', d.tietKhi),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                // Right Sub-Column: Lunar Month + 6 Giờ Hoàng Đạo
                Expanded(
                  flex: 11,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        LunarCalendarEngine.lunarMonthNames[lunar.month].toUpperCase(),
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textDark,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Giờ Hoàng Đạo:',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      ...d.hoangDaoHours.map(
                        (h) => Padding(
                          padding: const EdgeInsets.only(bottom: 2),
                          child: Text(
                            '• ${h.canChi} (${h.timeRange})',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textDark,
                              height: 1.25,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Bottom Action Strip: Hôm qua | Hôm nay | Ngày mai
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              children: [
                _dayPill(
                  'Hôm qua',
                  isYesterday,
                  () => widget.onDateChanged(yesterday),
                ),
                const SizedBox(width: 6),
                _dayPill(
                  'Hôm nay',
                  isToday,
                  () => widget.onDateChanged(DateTime(today.year, today.month, today.day)),
                ),
                const SizedBox(width: 6),
                _dayPill(
                  'Ngày mai',
                  isTomorrow,
                  () => widget.onDateChanged(tomorrow),
                ),
                if (widget.onViewDetail != null) ...[
                  const Spacer(),
                  TextButton.icon(
                    onPressed: widget.onViewDetail,
                    icon: const Icon(Icons.auto_awesome, size: 15),
                    label: const Text('Chi tiết'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppTheme.primaryRed,
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      textStyle: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoLine(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(fontSize: 12.5, color: AppTheme.textDark),
          children: [
            TextSpan(text: '$label ', style: const TextStyle(color: AppTheme.textMuted)),
            TextSpan(text: value, style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }

  Widget _dayPill(String label, bool active, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: active ? AppTheme.primaryRed : AppTheme.footerGray,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: active ? Colors.white : AppTheme.textDark,
          ),
        ),
      ),
    );
  }
}
