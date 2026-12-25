import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../services/lichngaytot_service.dart';
import '../widgets/article_card.dart';
import '../widgets/voice_input_button.dart';
import 'article_detail_screen.dart';

class CategoryFeedScreen extends StatefulWidget {
  final String title;
  final String path;

  const CategoryFeedScreen({
    super.key,
    required this.title,
    required this.path,
  });

  @override
  State<CategoryFeedScreen> createState() => _CategoryFeedScreenState();
}

class _CategoryFeedScreenState extends State<CategoryFeedScreen> {
  List<ArticleItem> _articles = [];
  bool _loading = true;
  String _query = '';
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool refresh = false}) async {
    setState(() => _loading = true);
    final items = await LichNgayTotService.fetchCategoryArticles(
      widget.path,
      categoryName: widget.title,
      forceRefresh: refresh,
    );
    if (mounted) {
      setState(() {
        _articles = items;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _query.isEmpty
        ? _articles
        : _articles
            .where((a) =>
                a.title.toLowerCase().contains(_query.toLowerCase()) ||
                a.summary.toLowerCase().contains(_query.toLowerCase()))
            .toList();

    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v.trim()),
              decoration: InputDecoration(
                hintText: 'Tìm trong ${widget.title}...',
                prefixIcon: const Icon(Icons.search, color: AppTheme.textMuted),
                suffixIcon: VoiceInputButton(
                  controller: _searchCtrl,
                  onRecognized: (v) => setState(() => _query = v.trim()),
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppTheme.borderGray),
                ),
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryRed))
                : filtered.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.article_outlined, size: 46, color: AppTheme.textMuted),
                            const SizedBox(height: 10),
                            const Text('Chưa có bài viết hoặc mất kết nối mạng.'),
                            const SizedBox(height: 12),
                            FilledButton(
                              style: FilledButton.styleFrom(backgroundColor: AppTheme.primaryRed),
                              onPressed: () => _load(refresh: true),
                              child: const Text('Tải lại'),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        color: AppTheme.primaryRed,
                        onRefresh: () => _load(refresh: true),
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 10),
                          itemBuilder: (ctx, i) {
                            final item = filtered[i];
                            return ArticleCard(
                              article: item,
                              onTap: () => Navigator.push(
                                ctx,
                                MaterialPageRoute(
                                  builder: (_) => ArticleDetailScreen(article: item),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
