import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../services/voice_service.dart';

class VoiceReadButton extends StatelessWidget {
  final String speakId;
  final String Function()? textBuilder;
  final List<String> Function()? segmentsBuilder;
  final String label;
  final bool compact;

  const VoiceReadButton({
    super.key,
    required this.speakId,
    this.textBuilder,
    this.segmentsBuilder,
    this.label = 'Nghe đọc AI',
    this.compact = false,
  });

  void _trigger() {
    final voice = VoiceService.instance;
    if (segmentsBuilder != null) {
      voice.speakSegments(segmentsBuilder!(), id: speakId);
    } else if (textBuilder != null) {
      voice.speak(textBuilder!(), id: speakId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: VoiceService.instance,
      builder: (ctx, _) {
        final voice = VoiceService.instance;
        final isPlayingThis = voice.isSpeaking && voice.activeSpeakId == speakId;

        if (compact) {
          return InkWell(
            onTap: _trigger,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isPlayingThis
                      ? [AppTheme.textDark, const Color(0xFF444444)]
                      : [AppTheme.primaryRed, AppTheme.goldAccent],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isPlayingThis ? Icons.stop_rounded : Icons.volume_up_rounded,
                    size: 15,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    isPlayingThis ? 'Dừng đọc' : label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: isPlayingThis ? AppTheme.textDark : AppTheme.primaryRed,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 14),
            ),
            onPressed: _trigger,
            icon: Icon(
              isPlayingThis ? Icons.stop_circle_outlined : Icons.record_voice_over,
              size: 20,
            ),
            label: Text(
              isPlayingThis ? 'Đang đọc bằng AI — Nhấn để dừng' : label,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
            ),
          ),
        );
      },
    );
  }
}
