import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../app/constants/app_constants.dart';
import '../../data/models/character_model.dart';
import '../../data/models/movie_model.dart';
import '../../data/models/quote_model.dart';

/// Handles clipboard copy, native sharing, WhatsApp/Telegram deep-links,
/// and rendering shareable quote card images.
class ShareService {
  ShareService._();

  static String formatShareText({
    required QuoteModel quote,
    CharacterModel? character,
    MovieModel? movie,
    AppLanguage language = AppLanguage.english,
  }) {
    final text = quote.displayText(language);
    final attribution = character != null && movie != null
        ? '— ${character.name} (${movie.title})'
        : movie != null
        ? '— ${movie.title}'
        : '— ${AppConstants.appName} Original';
    final lesson = quote.displayLifeLesson(language);

    return '"$text"\n\n$attribution\n\nLesson: $lesson\n\nShared via ${AppConstants.appName} — ${AppConstants.tagline}';
  }

  static Future<void> copyToClipboard(
    BuildContext context, {
    required String text,
  }) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Quote copied to clipboard')),
      );
    }
  }

  static Future<void> shareNative(String text) async {
    await SharePlus.instance.share(ShareParams(text: text));
  }

  static Future<bool> shareViaWhatsApp(String text) async {
    final encoded = Uri.encodeComponent(text);
    final uri = Uri.parse('https://wa.me/?text=$encoded');
    if (await canLaunchUrl(uri)) {
      return launchUrl(uri, mode: LaunchMode.externalApplication);
    }
    await shareNative(text);
    return false;
  }

  static Future<bool> shareViaTelegram(String text) async {
    final encoded = Uri.encodeComponent(text);
    final uri = Uri.parse('https://t.me/share/url?url=https://sceneecho.app&text=$encoded');
    if (await canLaunchUrl(uri)) {
      return launchUrl(uri, mode: LaunchMode.externalApplication);
    }
    await shareNative(text);
    return false;
  }

  /// Captures a [RepaintBoundary] identified by [boundaryKey] into a PNG
  /// and opens the native share sheet.
  static Future<void> shareWidgetAsImage(
    GlobalKey boundaryKey, {
    required String shareText,
    String fileName = 'scene_echo_quote.png',
  }) async {
    final boundary =
        boundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) {
      await shareNative(shareText);
      return;
    }

    final image = await boundary.toImage(pixelRatio: 3.0);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) {
      await shareNative(shareText);
      return;
    }
    final pngBytes = byteData.buffer.asUint8List();

    if (kIsWeb) {
      final xFile = XFile.fromData(
        pngBytes,
        mimeType: 'image/png',
        name: fileName,
      );
      await SharePlus.instance.share(
        ShareParams(files: [xFile], text: shareText),
      );
      return;
    }

    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/$fileName');
    await file.writeAsBytes(pngBytes);
    await SharePlus.instance.share(
      ShareParams(files: [XFile(file.path)], text: shareText),
    );
  }
}
