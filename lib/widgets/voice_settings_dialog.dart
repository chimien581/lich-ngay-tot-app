import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../services/voice_service.dart';

Future<void> showVoiceSettingsDialog(BuildContext context) async {
  final voice = VoiceService.instance;
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => AnimatedBuilder(
      animation: voice,
      builder: (ctx, _) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: AppTheme.borderGray, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Tinh chỉnh giọng đọc AI',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppTheme.primaryRed),
            ),
            const SizedBox(height: 14),
            const Text('Vùng miền:', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Tự động'),
                  selected: voice.region == 'auto',
                  selectedColor: AppTheme.blushPink,
                  onSelected: (_) => voice.updateSettings(region: 'auto'),
                ),
                ChoiceChip(
                  label: const Text('Miền Bắc'),
                  selected: voice.region == 'bac',
                  selectedColor: AppTheme.blushPink,
                  onSelected: (_) => voice.updateSettings(region: 'bac'),
                ),
                ChoiceChip(
                  label: const Text('Miền Nam'),
                  selected: voice.region == 'nam',
                  selectedColor: AppTheme.blushPink,
                  onSelected: (_) => voice.updateSettings(region: 'nam'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text('Giọng đọc:', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Giọng Nữ'),
                  selected: voice.gender == 'female',
                  selectedColor: AppTheme.blushPink,
                  onSelected: (_) => voice.updateSettings(gender: 'female'),
                ),
                ChoiceChip(
                  label: const Text('Giọng Nam'),
                  selected: voice.gender == 'male',
                  selectedColor: AppTheme.blushPink,
                  onSelected: (_) => voice.updateSettings(gender: 'male'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Tốc độ đọc: ${(voice.speechRate * 2).toStringAsFixed(1)}x',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
            ),
            Slider(
              value: voice.speechRate,
              min: 0.30,
              max: 0.75,
              divisions: 9,
              activeColor: AppTheme.primaryRed,
              onChanged: (v) => voice.updateSettings(rate: v),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.play_arrow, color: AppTheme.primaryRed),
                    label: const Text('Nghe thử', style: TextStyle(color: AppTheme.primaryRed, fontWeight: FontWeight.w700)),
                    onPressed: () => voice.speak(
                      'Xin chào, đây là giọng đọc AI của Lịch Ngày Tốt chấm com. Phần I, tổng quan tử vi năm 2026.',
                      id: 'voice_test',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: AppTheme.primaryRed),
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Xong', style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
