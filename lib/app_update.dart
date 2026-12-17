import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// In-app update checker.
///
/// A GitHub Actions workflow (see .github/workflows/release.yml) builds a
/// release APK and publishes it as a GitHub Release whenever the version
/// in pubspec.yaml changes. This service compares the installed version
/// against the latest published release and exposes an update banner.
class AppUpdate extends ChangeNotifier {
  AppUpdate._();
  static final AppUpdate instance = AppUpdate._();

  static const _repo = 'Jat-dev06/health-monitor';

  String? latestVersion; // e.g. '1.1.0'
  String? downloadUrl; // direct APK link from the release assets
  String? currentVersion;
  bool get updateAvailable =>
      latestVersion != null &&
      currentVersion != null &&
      _isNewer(latestVersion!, currentVersion!);

  Future<void> check() async {
    try {
      final info = await PackageInfo.fromPlatform();
      currentVersion = info.version;
    } catch (_) {
      return; // not packaged (e.g. web) — nothing to compare
    }
    try {
      final res = await http
          .get(Uri.parse('https://api.github.com/repos/$_repo/releases/latest'))
          .timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) return;
      final json = jsonDecode(res.body) as Map<String, dynamic>;
      final tag = (json['tag_name'] as String? ?? '').replaceFirst('v', '');
      if (tag.isEmpty) return;
      String? apk;
      for (final asset in (json['assets'] as List? ?? [])) {
        final name = (asset as Map<String, dynamic>)['name'] as String? ?? '';
        if (name.endsWith('.apk')) {
          apk = (asset)['browser_download_url'] as String?;
          break;
        }
      }
      latestVersion = tag;
      downloadUrl = apk;
      notifyListeners();
    } catch (_) {
      // Offline or rate-limited: silently try again next launch.
    }
  }

  /// Semantic-ish comparison: 1.10.0 > 1.9.0.
  bool _isNewer(String a, String b) {
    final pa = a.split('.').map((p) => int.tryParse(p) ?? 0).toList();
    final pb = b.split('.').map((p) => int.tryParse(p) ?? 0).toList();
    for (var i = 0; i < 3; i++) {
      final x = i < pa.length ? pa[i] : 0;
      final y = i < pb.length ? pb[i] : 0;
      if (x != y) return x > y;
    }
    return false;
  }

  Future<void> openDownload() async {
    final url = downloadUrl;
    if (url == null) return;
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }
}
