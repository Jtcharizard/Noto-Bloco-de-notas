import 'dart:convert';
import 'dart:io';

import 'package:url_launcher/url_launcher.dart';

/// Versão do app. Manter igual à do pubspec.yaml (o número antes do +).
const notoAppVersion = '4.10.13';

const notoRepo = 'Jtcharizard/Noto-Bloco-de-notas';

/// Uma versão nova publicada no GitHub.
class NotoUpdate {
  const NotoUpdate(this.version, this.url);
  final String version;
  final String url;
}

/// Abre a página da versão nova no navegador do celular.
Future<void> openNotoUpdate(NotoUpdate update) async {
  await launchUrl(
    Uri.parse(update.url),
    mode: LaunchMode.externalApplication,
  );
}

/// Compara "4.10.11" com "4.10.12": menor que 0 se [a] é mais antiga.
int compareNotoVersions(String a, String b) {
  List<int> parts(String v) => v
      .split('+')
      .first
      .split('-')
      .first
      .split('.')
      .map((p) => int.tryParse(p.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0)
      .toList();
  final pa = parts(a);
  final pb = parts(b);
  final length = pa.length > pb.length ? pa.length : pb.length;
  for (var i = 0; i < length; i++) {
    final x = i < pa.length ? pa[i] : 0;
    final y = i < pb.length ? pb[i] : 0;
    if (x != y) return x.compareTo(y);
  }
  return 0;
}

/// Olha no GitHub se saiu versão nova. Devolve null sem internet, sem
/// permissão ou quando já está na última. Não guarda nada.
Future<NotoUpdate?> fetchNotoUpdate(String currentVersion) async {
  final client = HttpClient()
    ..connectionTimeout = const Duration(seconds: 8);
  try {
    final request = await client.getUrl(
      Uri.parse('https://api.github.com/repos/$notoRepo/releases?per_page=15'),
    );
    request.headers.set(HttpHeaders.userAgentHeader, 'Noto/$currentVersion');
    request.headers.set(HttpHeaders.acceptHeader, 'application/vnd.github+json');
    final response = await request.close().timeout(
      const Duration(seconds: 12),
    );
    if (response.statusCode != 200) return null;
    final body = await response
        .transform(utf8.decoder)
        .join()
        .timeout(const Duration(seconds: 12));
    final data = jsonDecode(body);
    if (data is! List) return null;
    NotoUpdate? found;
    for (final item in data) {
      if (item is! Map) continue;
      final tag = (item['tag_name'] as String? ?? '').trim();
      final version = tag.startsWith('v') ? tag.substring(1) : tag;
      if (version.isEmpty) continue;
      if (compareNotoVersions(version, currentVersion) <= 0) continue;
      final url =
          item['html_url'] as String? ??
          'https://github.com/$notoRepo/releases';
      if (found == null ||
          compareNotoVersions(version, found.version) > 0) {
        found = NotoUpdate(version, url);
      }
    }
    return found;
  } catch (_) {
    // Offline, DNS, permissão: o app segue calado.
    return null;
  } finally {
    client.close(force: true);
  }
}
