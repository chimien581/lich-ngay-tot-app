import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../services/lichngaytot_service.dart';
import '../services/voice_service.dart';
import '../widgets/voice_read_button.dart';

class ArticleDetailScreen extends StatefulWidget {
  final ArticleItem article;

  const ArticleDetailScreen({super.key, required this.article});

  @override
  State<ArticleDetailScreen> createState() => _ArticleDetailScreenState();
}

class _ArticleDetailScreenState extends State<ArticleDetailScreen> {
  ArticleDetail? _detail;
  bool _loading = true;
  final Map<int, GlobalKey> _segKeys = {};
  int? _lastScrolledSeg;

  String get _speakId => 'article_${widget.article.url}';

  @override
  void initState() {
    super.initState();
    VoiceService.instance.addListener(_onVoiceTick);
    _load();
  }

  @override
  void dispose() {
    VoiceService.instance.removeListener(_onVoiceTick);
    super.dispose();
  }

  void _onVoiceTick() {
    if (!mounted) return;
    final voice = VoiceService.instance;
    if (voice.activeSpeakId == _speakId && voice.currentSegmentIndex != null) {
      final segIdx = voice.currentSegmentIndex!;
      if (segIdx != _lastScrolledSeg) {
        _lastScrolledSeg = segIdx;
        final keyCtx = _segKeys[segIdx]?.currentContext;
        if (keyCtx != null) {
          Scrollable.ensureVisible(
            keyCtx,
            duration: const Duration(milliseconds: 350),
            alignment: 0.25,
          );
        }
      }
      setState(() {});
    } else if (_lastScrolledSeg != null) {
      _lastScrolledSeg = null;
      setState(() {});
    }
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final d = await LichNgayTotService.fetchArticleDetail(widget.article.url);
    if (mounted) {
      setState(() {
        _detail = d;
        _loading = false;
      });
    }
  }

  List<String> _buildSegments() {
    final d = _detail;
    if (d == null) return const [];
    final List<String> segs = [d.title];
    if (d.sapo.isNotEmpty) segs.add(d.sapo);
    for (final b in d.blocks) {
      if (b.type != ArticleBlockType.image) {
        segs.add(b.content);
      }
    }
    return segs;
  }

  @override
  Widget build(BuildContext context) {
    final voice = VoiceService.instance;
    final activeSeg = voice.activeSpeakId == _speakId ? voice.currentSegmentIndex : null;

    int segCursor = 0;
    final int titleSeg = segCursor++;
    final int? sapoSeg = (_detail?.sapo.isNotEmpty == true) ? segCursor++ : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.article.category.isNotEmpty ? widget.article.category : 'Bài viết',
          style: const TextStyle(fontSize: 16),
        ),
        actions: [
          if (_detail != null)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Center(
                child: VoiceReadButton(
                  speakId: _speakId,
                  compact: true,
                  label: 'Nghe đọc',
                  segmentsBuilder: _buildSegments,
                ),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _load,
            tooltip: 'Tải lại',
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryRed))
          : _detail == null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.wifi_off, size: 48, color: AppTheme.textMuted),
                        const SizedBox(height: 12),
                        const Text(
                          'Không thể tải nội dung bài viết.\nVui lòng kiểm tra kết nối mạng.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppTheme.textMuted),
                        ),
                        const SizedBox(height: 14),
                        FilledButton(
                          style: FilledButton.styleFrom(backgroundColor: AppTheme.primaryRed),
                          onPressed: _load,
                          child: const Text('Thử lại'),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _highlightWrap(
                      segIdx: titleSeg,
                      activeSeg: activeSeg,
                      child: Text(
                        _detail!.title,
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textDark,
                          height: 1.3,
                        ),
                      ),
                    ),
                    if (_detail!.publishedAt.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        _detail!.publishedAt,
                        style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                      ),
                    ],
                    if (_detail!.sapo.isNotEmpty && sapoSeg != null) ...[
                      const SizedBox(height: 12),
                      _highlightWrap(
                        segIdx: sapoSeg,
                        activeSeg: activeSeg,
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.blushPink,
                            borderRadius: BorderRadius.circular(10),
                            border: const Border(
                              left: BorderSide(color: AppTheme.primaryRed, width: 3),
                            ),
                          ),
                          child: Text(
                            _detail!.sapo,
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textDark,
                              height: 1.45,
                            ),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    ..._detail!.blocks.map((b) {
                      if (b.type == ArticleBlockType.image) {
                        return _buildBlock(b, null, activeSeg);
                      }
                      final sIdx = segCursor++;
                      return _buildBlock(b, sIdx, activeSeg);
                    }),
                    const SizedBox(height: 24),
                  ],
                ),
    );
  }

  Widget _highlightWrap({
    required int segIdx,
    required int? activeSeg,
    required Widget child,
  }) {
    final key = _segKeys.putIfAbsent(segIdx, () => GlobalKey());
    final isCurrent = activeSeg == segIdx;
    return AnimatedContainer(
      key: key,
      duration: const Duration(milliseconds: 220),
      padding: isCurrent ? const EdgeInsets.symmetric(horizontal: 10, vertical: 6) : EdgeInsets.zero,
      decoration: isCurrent
          ? BoxDecoration(
              color: const Color(0xFFFFF3C4),
              borderRadius: BorderRadius.circular(8),
              border: const Border(left: BorderSide(color: AppTheme.primaryRed, width: 3.5)),
            )
          : null,
      child: child,
    );
  }

  Widget _buildBlock(ArticleBlock b, int? segIdx, int? activeSeg) {
    switch (b.type) {
      case ArticleBlockType.heading:
        return Padding(
          padding: const EdgeInsets.only(top: 14, bottom: 6),
          child: _highlightWrap(
            segIdx: segIdx!,
            activeSeg: activeSeg,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 4, right: 8),
                  width: 4,
                  height: 16,
                  decoration: BoxDecoration(
                    color: AppTheme.goldAccent,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Expanded(
                  child: Text(
                    b.content,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.primaryRed,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      case ArticleBlockType.quote:
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: _highlightWrap(
            segIdx: segIdx!,
            activeSeg: activeSeg,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.creamSurface,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                b.content,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontStyle: FontStyle.italic,
                  color: AppTheme.textDark,
                  height: 1.45,
                ),
              ),
            ),
          ),
        );
      case ArticleBlockType.image:
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.network(
              b.content,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
        );
      case ArticleBlockType.paragraph:
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _highlightWrap(
            segIdx: segIdx!,
            activeSeg: activeSeg,
            child: Text(
              b.content,
              style: const TextStyle(
                fontSize: 15,
                color: AppTheme.textDark,
                height: 1.55,
              ),
            ),
          ),
        );
    }
  }
}
