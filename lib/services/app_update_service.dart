import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import '../core/theme.dart';

class AppUpdateInfo {
  final String currentVersion;
  final String latestVersion;
  final String releaseNotes;
  final String downloadUrl;
  final String releasePageUrl;
  final bool hasUpdate;

  const AppUpdateInfo({
    required this.currentVersion,
    required this.latestVersion,
    required this.releaseNotes,
    required this.downloadUrl,
    required this.releasePageUrl,
    required this.hasUpdate,
  });
}

class AppUpdateService {
  static const String currentVersion = '1.1.1';
  static const String githubOwner = 'chimien581';
  static const String githubRepo = 'lich-ngay-tot-app';

  static String get latestReleaseApi =>
      'https://api.github.com/repos/$githubOwner/$githubRepo/releases/latest';

  static bool isNewerVersion(String latest, String current) {
    final lParts = latest
        .replaceFirst(RegExp(r'^[vV]'), '')
        .split('.')
        .map((e) => int.tryParse(e.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0)
        .toList();
    final cParts = current
        .replaceFirst(RegExp(r'^[vV]'), '')
        .split('.')
        .map((e) => int.tryParse(e.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0)
        .toList();

    final maxLen = lParts.length > cParts.length ? lParts.length : cParts.length;
    for (int i = 0; i < maxLen; i++) {
      final l = i < lParts.length ? lParts[i] : 0;
      final c = i < cParts.length ? cParts[i] : 0;
      if (l > c) return true;
      if (l < c) return false;
    }
    return false;
  }

  static Future<AppUpdateInfo?> checkForUpdate() async {
    try {
      final resp = await http.get(
        Uri.parse(latestReleaseApi),
        headers: const {'Accept': 'application/vnd.github+json'},
      ).timeout(const Duration(seconds: 10));

      if (resp.statusCode != 200) return null;
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      final tagName = (data['tag_name'] as String? ?? '').trim();
      final latestClean = tagName.replaceFirst(RegExp(r'^[vV]'), '');
      final notes = (data['body'] as String? ?? '').trim();
      final htmlUrl = (data['html_url'] as String? ?? '').trim();

      String apkUrl = '';
      final assets = data['assets'] as List<dynamic>? ?? const [];
      for (final asset in assets) {
        if (asset is Map<String, dynamic>) {
          final name = (asset['name'] as String? ?? '').toLowerCase();
          final browserUrl = asset['browser_download_url'] as String? ?? '';
          if (name.endsWith('.apk') && browserUrl.isNotEmpty) {
            apkUrl = browserUrl;
            break;
          }
        }
      }

      final hasUpdate = latestClean.isNotEmpty && isNewerVersion(latestClean, currentVersion);
      return AppUpdateInfo(
        currentVersion: currentVersion,
        latestVersion: latestClean.isEmpty ? currentVersion : latestClean,
        releaseNotes: notes,
        downloadUrl: apkUrl,
        releasePageUrl: htmlUrl,
        hasUpdate: hasUpdate,
      );
    } catch (_) {
      return null;
    }
  }

  static Future<void> showUpdateDialog(BuildContext context, AppUpdateInfo info) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => _InAppUpdateDialog(info: info),
    );
  }
}

class _InAppUpdateDialog extends StatefulWidget {
  final AppUpdateInfo info;

  const _InAppUpdateDialog({required this.info});

  @override
  State<_InAppUpdateDialog> createState() => _InAppUpdateDialogState();
}

class _InAppUpdateDialogState extends State<_InAppUpdateDialog> {
  bool _downloading = false;
  bool _downloaded = false;
  double _progress = 0.0;
  int _receivedBytes = 0;
  int _totalBytes = 0;
  String? _error;
  String? _downloadedPath;
  http.Client? _client;
  bool _cancelled = false;

  @override
  void dispose() {
    _cancelled = true;
    _client?.close();
    super.dispose();
  }

  Future<void> _startInAppDownload() async {
    if (widget.info.downloadUrl.isEmpty) {
      setState(() => _error = 'Không tìm thấy file cài đặt APK trong bản phát hành.');
      return;
    }

    setState(() {
      _downloading = true;
      _downloaded = false;
      _progress = 0.0;
      _receivedBytes = 0;
      _totalBytes = 0;
      _error = null;
      _cancelled = false;
    });

    try {
      final client = http.Client();
      _client = client;
      final req = http.Request('GET', Uri.parse(widget.info.downloadUrl));
      final resp = await client.send(req).timeout(const Duration(seconds: 30));

      if (resp.statusCode != 200) {
        throw Exception('HTTP ${resp.statusCode}');
      }

      final total = resp.contentLength ?? 0;
      final dir = await getTemporaryDirectory();
      final filePath = '${dir.path}/lich-ngay-tot-v${widget.info.latestVersion}.apk';
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
      }

      final sink = file.openWrite();
      int received = 0;

      await for (final chunk in resp.stream) {
        if (_cancelled) {
          await sink.close();
          if (await file.exists()) await file.delete();
          return;
        }
        sink.add(chunk);
        received += chunk.length;
        if (mounted) {
          setState(() {
            _receivedBytes = received;
            _totalBytes = total;
            _progress = total > 0 ? (received / total).clamp(0.0, 1.0) : 0.0;
          });
        }
      }

      await sink.flush();
      await sink.close();
      client.close();

      if (!mounted || _cancelled) return;
      setState(() {
        _downloading = false;
        _downloaded = true;
        _downloadedPath = filePath;
        _progress = 1.0;
      });

      await _installApk(filePath);
    } catch (e) {
      if (!mounted || _cancelled) return;
      setState(() {
        _downloading = false;
        _error = 'Tải bản cập nhật thất bại. Vui lòng kiểm tra kết nối mạng và thử lại.';
      });
    }
  }

  Future<void> _installApk(String path) async {
    final result = await OpenFilex.open(
      path,
      type: 'application/vnd.android.package-archive',
    );
    if (result.type != ResultType.done && mounted) {
      setState(() {
        _error = 'Đã tải xong bản mới. Nhấn "Cài đặt ngay" và cấp quyền cài đặt ứng dụng nếu được hỏi.';
      });
    }
  }

  String _formatMb(int bytes) => (bytes / (1024 * 1024)).toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final info = widget.info;
    return AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.system_update, color: AppTheme.primaryRed),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Cập nhật phiên bản v${info.latestVersion}',
              style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.blushPink,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Phiên bản hiện tại: v${info.currentVersion} → Mới: v${info.latestVersion}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primaryRed,
                ),
              ),
            ),
            if (info.releaseNotes.isNotEmpty) ...[
              const SizedBox(height: 10),
              const Text(
                'Nội dung cập nhật:',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                info.releaseNotes,
                style: const TextStyle(fontSize: 12.5, height: 1.4, color: AppTheme.textDark),
              ),
            ],
            if (_downloading) ...[
              const SizedBox(height: 14),
              LinearProgressIndicator(
                value: _totalBytes > 0 ? _progress : null,
                color: AppTheme.primaryRed,
                backgroundColor: AppTheme.blushPink,
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
              const SizedBox(height: 6),
              Text(
                _totalBytes > 0
                    ? 'Đang tải trong ứng dụng: ${(_progress * 100).round()}% (${_formatMb(_receivedBytes)} / ${_formatMb(_totalBytes)} MB)'
                    : 'Đang tải trong ứng dụng: ${_formatMb(_receivedBytes)} MB...',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.textMuted),
              ),
            ],
            if (_downloaded) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.goodBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.check_circle, color: AppTheme.goodGreen, size: 18),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Tải hoàn tất! Đang mở trình cài đặt...',
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppTheme.goodGreen),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(
                _error!,
                style: const TextStyle(fontSize: 12.5, color: AppTheme.badOrange, fontWeight: FontWeight.w600),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            _cancelled = true;
            _client?.close();
            Navigator.pop(context);
          },
          child: Text(_downloading ? 'Hủy tải' : 'Để sau'),
        ),
        if (_downloaded && _downloadedPath != null)
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.goodGreen),
            icon: const Icon(Icons.install_mobile, size: 18),
            label: const Text('Cài đặt ngay'),
            onPressed: () => _installApk(_downloadedPath!),
          )
        else if (!_downloading)
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.primaryRed),
            icon: const Icon(Icons.system_update_alt, size: 18),
            label: const Text('Cập nhật ngay'),
            onPressed: _startInAppDownload,
          ),
      ],
    );
  }
}
