import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';
import '../config/server_config.dart';
import '../network/api_client.dart';
import '../theme/brand_colors.dart';

/// Pictures in messages and help articles are Zammad attachments, which need the session to load.
bool isServerUrl(String source) {
  if (source.startsWith('/')) return true;
  final uri = Uri.tryParse(source);
  return uri != null && uri.host == Uri.parse(ServerConfig.url).host;
}

final _imageProvider = FutureProvider.autoDispose.family<Uint8List, String>((ref, url) async {
  ref.keepAlive();
  final response = await ref
      .read(apiClientProvider)
      .dio
      .get<List<int>>(url, options: Options(responseType: ResponseType.bytes));
  return Uint8List.fromList(response.data ?? const []);
});

/// HTML from the server (a message, a help article): pictures loaded with the session, links
/// opened outside the app unless [onLink] takes them, and videos as a button to watch them.
class SessionHtml extends StatelessWidget {
  const SessionHtml(this.html, {required this.colour, this.fontSize = 15, this.onLink, super.key});

  final String html;
  final Color colour;
  final double fontSize;

  /// Takes a link in the app; returns false to open it in the browser.
  final bool Function(String url)? onLink;

  @override
  Widget build(BuildContext context) {
    final link = colour == Colors.white ? '#ffffff' : '#${_hex(Theme.of(context).colorScheme.primary)}';

    return HtmlWidget(
      html,
      textStyle: TextStyle(fontSize: fontSize, height: 1.45, color: colour),
      onTapUrl: (url) {
        if (onLink?.call(url) ?? false) return true;
        final uri = Uri.tryParse(url);
        if (uri == null) return false;
        return launchUrl(
          uri.hasScheme ? uri : Uri.parse(ServerConfig.url).resolveUri(uri),
          mode: LaunchMode.externalApplication,
        );
      },
      customStylesBuilder: (element) => switch (element.localName) {
        'a' => {'color': link},
        'blockquote' => {'margin': '4px 0', 'padding-left': '10px', 'border-left': '2px solid #d3d9e4'},
        _ => null,
      },
      customWidgetBuilder: (element) {
        final source = element.attributes['src'];
        if (source == null) return null;
        if (element.localName == 'iframe') return _VideoLink(url: source);
        if (element.localName == 'img' && isServerUrl(source)) {
          return _SessionImage(
            url: source,
            width: htmlLength(element.attributes['width'], element.attributes['style'], 'width'),
            height: htmlLength(element.attributes['height'], element.attributes['style'], 'height'),
          );
        }
        return null;
      },
    );
  }

  static String _hex(Color colour) => colour.toARGB32().toRadixString(16).padLeft(8, '0').substring(2);
}

/// A picture's size as the editor set it: the attribute, or the style's (pixels only).
double? htmlLength(String? attribute, String? style, String property) {
  final fromAttribute = double.tryParse(attribute?.replaceAll('px', '').trim() ?? '');
  if (fromAttribute != null) return fromAttribute;
  final match = RegExp('(?:^|;)\\s*$property\\s*:\\s*([\\d.]+)px').firstMatch(style ?? '');
  return match == null ? null : double.tryParse(match.group(1)!);
}

class _SessionImage extends ConsumerWidget {
  const _SessionImage({required this.url, this.width, this.height});

  final String url;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return switch (ref.watch(_imageProvider(url))) {
      AsyncData(:final value) => ClipRRect(
        borderRadius: BorderRadius.circular(width != null && width! < 64 ? 0 : 10),
        child: Image.memory(value, width: width, height: height, fit: BoxFit.contain),
      ),
      AsyncError() => const Icon(Icons.broken_image_outlined, color: BrandColors.textDim),
      _ => Container(
        width: width,
        height: height ?? 120,
        decoration: BoxDecoration(color: BrandColors.raised, borderRadius: BorderRadius.circular(10)),
      ),
    };
  }
}

/// A video in a help article (YouTube, Vimeo), watched in its own app.
class _VideoLink extends StatelessWidget {
  const _VideoLink({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    final uri = Uri.tryParse(url.startsWith('//') ? 'https:$url' : url);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: OutlinedButton.icon(
        onPressed: uri == null ? null : () => launchUrl(uri, mode: LaunchMode.externalApplication),
        icon: const Icon(Icons.play_circle_outline),
        label: Text(AppLocalizations.of(context).watchVideo),
      ),
    );
  }
}
