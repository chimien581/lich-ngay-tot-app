import 'dart:async';
import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as html_parser;
import 'package:http/http.dart' as http;
import '../core/lunar_calendar.dart';
import '../models/models.dart';

class LichNgayTotService {
  static const String baseUrl = 'https://lichngaytot.com';
  static const Map<String, String> _headers = {
    'User-Agent':
        'Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0.0.0 Mobile Safari/537.36',
    'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
    'Accept-Language': 'vi-VN,vi;q=0.9,en;q=0.8',
  };

  static final Map<String, List<ArticleItem>> _categoryCache = {};
  static final Map<String, ArticleDetail> _articleCache = {};
  static final Map<String, DailyAlmanacData> _almanacCache = {};

  static const List<CategoryChannel> allChannels = [
    CategoryChannel(id: 'tu-vi', title: 'Tử Vi', path: '/tu-vi.html', subtitle: '12 con giáp, lá số, sao hạn'),
    CategoryChannel(id: 'cung-hoang-dao', title: 'Cung Hoàng Đạo', path: '/cung-hoang-dao.html', subtitle: '12 chòm sao, tình yêu'),
    CategoryChannel(id: 'phong-thuy', title: 'Phong Thủy', path: '/phong-thuy.html', subtitle: 'Nhà ở, tài lộc, hướng nhà'),
    CategoryChannel(id: 'xem-boi', title: 'Bói Vui', path: '/xem-boi.html', subtitle: 'Cân xương, tình duyên, ngày sinh'),
    CategoryChannel(id: 'nhan-tuong', title: 'Nhân Tướng Học', path: '/nhan-tuong-hoc-c285-p0.html', subtitle: 'Tướng mặt, bàn tay, nốt ruồi'),
    CategoryChannel(id: 'tam-linh', title: 'Đạo & Đời', path: '/tam-linh-c564-p0.html', subtitle: 'Chú Đại Bi, nhân quả, lời Phật'),
    CategoryChannel(id: 'van-khan', title: 'Văn Khấn', path: '/van-khan-co-truyen.html', subtitle: 'Văn khấn cổ truyền Việt Nam'),
    CategoryChannel(id: 'giac-mo', title: 'Giải Mã Giấc Mơ', path: '/giai-ma-giac-mo-c286-p0.html', subtitle: 'Điềm báo giấc mơ'),
    CategoryChannel(id: 'than-so', title: 'Thần Số Học', path: '/than-so-hoc-c798-p0.html', subtitle: 'Con số chủ đạo & vận mệnh'),
    CategoryChannel(id: 'tarot', title: 'Bói Bài Tarot', path: '/boi-bai-tarot-c801-p0.html', subtitle: 'Thông điệp Tarot'),
    CategoryChannel(id: 'phong-tuc', title: 'Phong Tục', path: '/phong-tuc-tap-quan.html', subtitle: 'Lễ Tết, cưới hỏi, tập quán'),
    CategoryChannel(id: 'blog', title: 'Blog Cuộc Sống', path: '/blog-cuoc-song-c700-p0.html', subtitle: 'Thiền, danh ngôn, câu chuyện'),
  ];

  static String resolveUrl(String raw) {
    if (raw.isEmpty) return '';
    if (raw.startsWith('http://') || raw.startsWith('https://')) return raw;
    if (raw.startsWith('//')) return 'https:$raw';
    if (raw.startsWith('/')) return '$baseUrl$raw';
    return '$baseUrl/$raw';
  }

  static String sessionCookie = '';

  static Future<String?> _getHtml(String pathOrUrl) async {
    try {
      final url = resolveUrl(pathOrUrl);
      final reqHeaders = Map<String, String>.from(_headers);
      if (sessionCookie.isNotEmpty) {
        reqHeaders['Cookie'] = sessionCookie;
      }
      final resp = await http
          .get(Uri.parse(url), headers: reqHeaders)
          .timeout(const Duration(seconds: 12));
      if (resp.statusCode == 200) {
        return resp.body;
      }
    } catch (_) {}
    return null;
  }

  static Future<List<ArticleItem>> fetchHomepageArticles({bool forceRefresh = false}) async {
    return fetchCategoryArticles('/', categoryName: 'Nổi bật', forceRefresh: forceRefresh);
  }

  static Future<List<ArticleItem>> fetchCategoryArticles(
    String path, {
    String categoryName = 'Tin tức',
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && _categoryCache.containsKey(path)) {
      return _categoryCache[path]!;
    }
    final html = await _getHtml(path);
    if (html == null) {
      return _categoryCache[path] ?? const [];
    }

    final doc = html_parser.parse(html);
    final List<ArticleItem> items = [];
    final Set<String> seenUrls = {};

    // Strategy 1: Parse article containers & post-thumbnail siblings
    final links = doc.querySelectorAll('a[href]');
    for (final a in links) {
      final href = a.attributes['href'] ?? '';
      if (!href.endsWith('.html') ||
          href.contains('javascript:') ||
          href.contains('/user/') ||
          href.startsWith('#')) {
        continue;
      }
      // Article URLs on lichngaytot.com typically have -{catId}-{postId}.html or descriptive slugs
      final isArticleUrl = RegExp(r'-\d+-\d+\.html$').hasMatch(href) ||
          RegExp(r'-\d+\.html$').hasMatch(href);
      if (!isArticleUrl) continue;

      final fullUrl = resolveUrl(href);
      if (seenUrls.contains(fullUrl)) continue;

      String title = a.attributes['title']?.trim() ?? '';
      if (title.isEmpty) {
        title = a.text.replaceAll(RegExp(r'\s+'), ' ').trim();
      }
      if (title.length < 18) continue;

      String imageUrl = '';
      String summary = '';

      // Look for image inside link or parent container
      final img = a.querySelector('img') ?? a.parent?.querySelector('img') ?? a.parent?.parent?.querySelector('img');
      if (img != null) {
        final src = img.attributes['data-src'] ??
            img.attributes['data-original'] ??
            img.attributes['src'] ??
            '';
        if (src.isNotEmpty && !src.contains('data:image')) {
          imageUrl = resolveUrl(src);
        }
      }

      // Look for summary/sapo in parent container
      final parent = a.parent?.parent;
      if (parent != null) {
        final sapoEl = parent.querySelector('.post-sapo, .sapo, p, .desc');
        if (sapoEl != null) {
          final s = sapoEl.text.replaceAll(RegExp(r'\s+'), ' ').trim();
          if (s != title && s.length > 20) {
            summary = s;
          }
        }
      }

      seenUrls.add(fullUrl);
      items.add(ArticleItem(
        title: title,
        url: fullUrl,
        imageUrl: imageUrl,
        summary: summary,
        category: categoryName,
      ));
      if (items.length >= 30) break;
    }

    if (items.isNotEmpty) {
      _categoryCache[path] = items;
    }
    return items;
  }

  static Future<DailyAlmanacData> fetchDailyAlmanac(DateTime date) async {
    final baseData = LunarCalendarEngine.buildDailyAlmanac(date);
    final key = '${date.day}-${date.month}-${date.year}';
    if (_almanacCache.containsKey(key)) {
      return _almanacCache[key]!;
    }

    final dd = date.day.toString().padLeft(2, '0');
    final mm = date.month.toString().padLeft(2, '0');
    final yyyy = date.year.toString();

    final now = DateTime.now();
    final isToday = date.year == now.year && date.month == now.month && date.day == now.day;
    final path = isToday ? '/xem-ngay-tot-xau.html' : '/xem-ngay-tot-xau-$dd-$mm-$yyyy';

    final html = await _getHtml(path);
    if (html == null) {
      return baseData;
    }

    try {
      final doc = html_parser.parse(html);
      String? quote;
      String? quoteAuthor;
      final quoteEl = doc.querySelector('.rows-danhngon');
      if (quoteEl != null) {
        final qText = quoteEl.text.replaceAll(RegExp(r'\s+'), ' ').trim();
        if (qText.isNotEmpty) quote = qText;
      }
      final authorEl = doc.querySelector('.rows-tacgia, .author-danhngon');
      if (authorEl != null) {
        final aText = authorEl.text.replaceAll(RegExp(r'\s+'), ' ').trim();
        if (aText.isNotEmpty) quoteAuthor = aText.replaceAll('-', '').trim();
      }

      final List<String> saoTot = [];
      final List<String> saoXau = [];
      String nhanThan = '';
      String thaiThan = '';
      String sunHaNoi = baseData.sunHaNoi;
      String sunHcm = baseData.sunHcm;

      // Scan structured almanac blocks
      final allBlocks = doc.querySelectorAll('.block-content, .box-xemngay, .xemngay-item, section, tr, p');
      for (final el in allBlocks) {
        final txt = el.text.replaceAll(RegExp(r'\s+'), ' ').trim();
        if (txt.isEmpty) continue;

        if (txt.startsWith('Sao tốt:') || txt.contains('Sao Tốt:')) {
          final cleaned = txt.replaceFirst(RegExp(r'^.*?Sao [Tt]ốt:\s*'), '');
          if (cleaned.isNotEmpty && saoTot.isEmpty) {
            saoTot.addAll(cleaned.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).take(10));
          }
        } else if (txt.startsWith('Sao xấu:') || txt.contains('Sao Xấu:')) {
          final cleaned = txt.replaceFirst(RegExp(r'^.*?Sao [Xx]ấu:\s*'), '');
          if (cleaned.isNotEmpty && saoXau.isEmpty) {
            saoXau.addAll(cleaned.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).take(10));
          }
        } else if (txt.contains('Nhân thần') && txt.length < 300 && nhanThan.isEmpty) {
          nhanThan = txt;
        } else if (txt.contains('Thai thần') && txt.length < 300 && thaiThan.isEmpty) {
          thaiThan = txt;
        } else if (txt.contains('Hà Nội') && txt.contains('Mọc') && sunHaNoi == baseData.sunHaNoi) {
          sunHaNoi = txt;
        } else if (txt.contains('Hồ Chí Minh') && txt.contains('Mọc') && sunHcm == baseData.sunHcm) {
          sunHcm = txt;
        }
      }

      final enriched = baseData.copyWith(
        quote: quote,
        quoteAuthor: quoteAuthor,
        saoTot: saoTot,
        saoXau: saoXau,
        nhanThan: nhanThan,
        thaiThan: thaiThan,
        sunHaNoi: sunHaNoi,
        sunHcm: sunHcm,
        isLiveSynced: true,
      );
      _almanacCache[key] = enriched;
      return enriched;
    } catch (_) {
      return baseData;
    }
  }

  static Future<ArticleDetail?> fetchArticleDetail(String url) async {
    if (_articleCache.containsKey(url)) {
      return _articleCache[url];
    }
    final html = await _getHtml(url);
    if (html == null) return null;

    try {
      final doc = html_parser.parse(html);
      final title = doc.querySelector('h1')?.text.replaceAll(RegExp(r'\s+'), ' ').trim() ?? '';
      final publishedAt = doc.querySelector('.article-time, .post-time-item')?.text.replaceAll(RegExp(r'\s+'), ' ').trim() ?? '';
      final sapo = doc.querySelector('.article-sapo')?.text.replaceAll(RegExp(r'\s+'), ' ').trim() ?? '';

      final entry = doc.querySelector('.entry') ?? doc.querySelector('.article');
      final List<ArticleBlock> blocks = [];

      if (entry != null) {
        // Remove ads & scripts
        for (final ad in entry.querySelectorAll('script, style, .advbox, .entry-socal, .article-share, .entry-tags, .entry-related, [class*="MiddleContent"]')) {
          ad.remove();
        }

        for (final node in entry.children) {
          _extractBlocks(node, blocks);
        }
      }

      final detail = ArticleDetail(
        title: title.isEmpty ? 'Chi tiết bài viết' : title,
        url: url,
        publishedAt: publishedAt,
        sapo: sapo,
        blocks: blocks,
      );
      _articleCache[url] = detail;
      return detail;
    } catch (_) {
      return null;
    }
  }

  static void _extractBlocks(dom.Element el, List<ArticleBlock> blocks) {
    final tag = el.localName?.toLowerCase() ?? '';
    if (tag == 'script' || tag == 'style' || tag == 'iframe') return;
    final cls = el.className.toLowerCase();
    if (cls.contains('adv') || cls.contains('share') || cls.contains('related')) return;

    if (tag == 'h2' || tag == 'h3' || tag == 'h4') {
      final t = el.text.replaceAll(RegExp(r'\s+'), ' ').trim();
      if (t.isNotEmpty) {
        blocks.add(ArticleBlock(type: ArticleBlockType.heading, content: t));
      }
      return;
    }

    if (tag == 'blockquote') {
      final t = el.text.replaceAll(RegExp(r'\s+'), ' ').trim();
      if (t.isNotEmpty) {
        blocks.add(ArticleBlock(type: ArticleBlockType.quote, content: t));
      }
      return;
    }

    if (tag == 'img') {
      final src = el.attributes['data-src'] ?? el.attributes['data-original'] ?? el.attributes['src'] ?? '';
      if (src.isNotEmpty && !src.contains('data:image')) {
        blocks.add(ArticleBlock(type: ArticleBlockType.image, content: resolveUrl(src)));
      }
      return;
    }

    if (tag == 'table') {
      for (final row in el.querySelectorAll('tr')) {
        final cells = row
            .querySelectorAll('th, td')
            .map((c) => c.text.replaceAll(RegExp(r'\s+'), ' ').trim())
            .where((c) => c.isNotEmpty)
            .toList();
        if (cells.isNotEmpty) {
          blocks.add(ArticleBlock(type: ArticleBlockType.paragraph, content: cells.join(' • ')));
        }
      }
      return;
    }

    if (tag == 'p' || tag == 'li') {
      for (final img in el.querySelectorAll('img')) {
        final src = img.attributes['data-src'] ?? img.attributes['data-original'] ?? img.attributes['src'] ?? '';
        if (src.isNotEmpty && !src.contains('data:image')) {
          blocks.add(ArticleBlock(type: ArticleBlockType.image, content: resolveUrl(src)));
        }
      }
      final t = el.text.replaceAll(RegExp(r'\s+'), ' ').trim();
      if (t.isNotEmpty && !t.startsWith('Xem thêm:')) {
        blocks.add(ArticleBlock(type: ArticleBlockType.paragraph, content: t));
      }
      return;
    }

    if (el.children.isEmpty) {
      final t = el.text.replaceAll(RegExp(r'\s+'), ' ').trim();
      if (t.length > 20) {
        blocks.add(ArticleBlock(type: ArticleBlockType.paragraph, content: t));
      }
    } else {
      for (final child in el.children) {
        _extractBlocks(child, blocks);
      }
    }
  }

  static Future<NumerologyReport?> fetchThanSoHoc({
    required String fullName,
    String nickName = '',
    required bool isMale,
    required DateTime birthDate,
    bool checkCouple = false,
    String partnerName = '',
    DateTime? partnerBirthDate,
    bool checkPhone = false,
    String phoneNumbers = '',
  }) async {
    try {
      final url = '$baseUrl/tra-cuu-than-so-hoc.html';
      final reqHeaders = Map<String, String>.from(_headers);
      reqHeaders['Content-Type'] = 'application/x-www-form-urlencoded; charset=UTF-8';
      reqHeaders['Origin'] = baseUrl;
      reqHeaders['Referer'] = url;
      if (sessionCookie.isNotEmpty) {
        reqHeaders['Cookie'] = sessionCookie;
      }

      final body = <String, String>{
        'FullName': fullName.trim(),
        'NickName': nickName.trim(),
        'Gender': isMale ? 'Nam' : 'Nữ',
        'Day': '${birthDate.day}',
        'Month': '${birthDate.month}',
        'Year': '${birthDate.year}',
        'CheckCouple': checkCouple ? 'true' : 'false',
        'CheckPhone': checkPhone ? 'true' : 'false',
      };
      if (checkCouple && partnerBirthDate != null) {
        body['PartnerName'] = partnerName.trim();
        body['PartnerDay'] = '${partnerBirthDate.day}';
        body['PartnerMonth'] = '${partnerBirthDate.month}';
        body['PartnerYear'] = '${partnerBirthDate.year}';
      }
      if (checkPhone) {
        body['PhoneNumbers'] = phoneNumbers.trim();
      }

      final resp = await http
          .post(Uri.parse(url), headers: reqHeaders, body: body)
          .timeout(const Duration(seconds: 20));

      if (resp.statusCode != 200) return null;

      final doc = html_parser.parse(resp.body);
      final box = doc.querySelector('.box-result');
      if (box == null) return null;

      for (final ad in box.querySelectorAll('script, style, .advbox, .navBox')) {
        ad.remove();
      }

      final titleName = box.querySelector('.tsh-title-result')?.text.replaceAll(RegExp(r'\s+'), ' ').trim() ?? fullName;
      final birthText = box.querySelector('.tsh-ns')?.text.replaceAll(RegExp(r'\s+'), ' ').trim() ?? '';
      final mainNum = box.querySelector('.tsh-num-result')?.text.replaceAll(RegExp(r'\s+'), ' ').trim() ?? '';

      final List<NumerologyIndex> indices = [];
      for (final item in box.querySelectorAll('.tsh-item-circle')) {
        final lbl = item.querySelector('.tsh-fs-1')?.text.replaceAll(RegExp(r'\s+'), ' ').trim() ?? '';
        final val = item.querySelector('.tsh-fs-2')?.text.replaceAll(RegExp(r'\s+'), ' ').trim() ?? '';
        if (lbl.isNotEmpty && val.isNotEmpty) {
          indices.add(NumerologyIndex(label: lbl, value: val));
        }
      }

      final List<ArticleBlock> blocks = [];
      for (final child in box.children) {
        if (child.classes.contains('bg-result1') || child.querySelector('.tsh-num-result') != null) {
          continue;
        }
        _extractBlocks(child, blocks);
      }

      if (mainNum.isEmpty && blocks.isEmpty) return null;

      return NumerologyReport(
        fullName: titleName,
        birthDateText: birthText,
        mainNumber: mainNum,
        indices: indices,
        blocks: blocks,
        isFromWeb: true,
      );
    } catch (_) {
      return null;
    }
  }
}
