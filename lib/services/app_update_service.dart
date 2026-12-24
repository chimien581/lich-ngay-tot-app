import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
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
  static const String currentVersion = '1.0.1';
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

      String apkUrl = htmlUrl;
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
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.system_update, color: AppTheme.primaryRed),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Có bản cập nhật mới v${info.latestVersion}',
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
              Text(
                'Phiên bản hiện tại: v${info.currentVersion}\nPhiên bản mới: v${info.latestVersion}',
                style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
              ),
              if (info.releaseNotes.isNotEmpty) ...[
                const SizedBox(height: 10),
                const Text(
                  'Nội dung cập nhật:',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.primaryRed),
                ),
                const SizedBox(height: 4),
                Text(
                  info.releaseNotes,
                  style: const TextStyle(fontSize: 13, height: 1.4, color: AppTheme.textDark),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Để sau'),
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.primaryRed),
            icon: const Icon(Icons.download, size: 18),
            label: const Text('Tải APK mới'),
            onPressed: () async {
              final uri = Uri.parse(info.downloadUrl);
              await launchUrl(uri, mode: LaunchMode.externalApplication);
              if (ctx.mounted) Navigator.pop(ctx);
            },
          ),
        ],
      ),
    );
  }
}
