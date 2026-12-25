import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../services/lichngaytot_service.dart';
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

  @override
  void initState() {
    super.initState();
    _load();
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

  @override
  Widget build(BuildContext context) {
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
                  speakId: 'article_${widget.article.url}',
                  compact: true,
                  label: 'Nghe đọc',
                  textBuilder: () {
                    final d = _detail!;
                    final body = d.blocks
                        .where((b) => b.type != ArticleBlockType.image)
                        .map((b) => b.content)
                        .join('. ');
                    return '${d.title}. ${d.sapo}. $body';
                  },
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
                    Text(
                      _detail!.title,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textDark,
                        height: 1.3,
                      ),
                    ),
                    if (_detail!.publishedAt.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        _detail!.publishedAt,
                        style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                      ),
                    ],
                    if (_detail!.sapo.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Container(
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
                    ],
                    const SizedBox(height: 14),
                    ..._detail!.blocks.map(_buildBlock),
                    const SizedBox(height: 24),
                  ],
                ),
    );
  }

  Widget _buildBlock(ArticleBlock b) {
    switch (b.type) {
      case ArticleBlockType.heading:
        return Padding(
          padding: const EdgeInsets.only(top: 14, bottom: 6),
          child: Text(
            b.content,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppTheme.primaryRed,
              height: 1.35,
            ),
          ),
        );
      case ArticleBlockType.quote:
        return Container(
          margin: const EdgeInsets.symmetric(vertical: 8),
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
          child: Text(
            b.content,
            style: const TextStyle(
              fontSize: 15,
              color: AppTheme.textDark,
              height: 1.55,
            ),
          ),
        );
    }
  }
}
