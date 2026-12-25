import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../services/voice_service.dart';

class VoiceInputButton extends StatefulWidget {
  final TextEditingController controller;
  final ValueChanged<String>? onRecognized;
  final String tooltip;

  const VoiceInputButton({
    super.key,
    required this.controller,
    this.onRecognized,
    this.tooltip = 'Nhập bằng giọng nói',
  });

  @override
  State<VoiceInputButton> createState() => _VoiceInputButtonState();
}

class _VoiceInputButtonState extends State<VoiceInputButton> {
  bool _thisListening = false;

  Future<void> _toggle() async {
    final voice = VoiceService.instance;
    if (_thisListening && voice.isListening) {
      await voice.stopListening();
      if (mounted) setState(() => _thisListening = false);
      return;
    }

    setState(() => _thisListening = true);
    await voice.toggleListening(
      onResult: (words) {
        widget.controller.text = words;
        widget.controller.selection = TextSelection.fromPosition(
          TextPosition(offset: words.length),
        );
        widget.onRecognized?.call(words);
      },
      onUnavailable: () {
        if (mounted) {
          setState(() => _thisListening = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Thiết bị chưa cấp quyền micro hoặc chưa hỗ trợ nhận diện giọng nói.'),
            ),
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: VoiceService.instance,
      builder: (ctx, _) {
        final active = _thisListening && VoiceService.instance.isListening;
        return IconButton(
          tooltip: widget.tooltip,
          onPressed: _toggle,
          icon: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: active ? AppTheme.primaryRed : AppTheme.blushPink,
              shape: BoxShape.circle,
            ),
            child: Icon(
              active ? Icons.mic : Icons.mic_none,
              size: 18,
              color: active ? Colors.white : AppTheme.primaryRed,
            ),
          ),
        );
      },
    );
  }
}
