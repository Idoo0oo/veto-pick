import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

enum ApkShareTarget { whatsapp, anywhere }

enum ApkShareOutcome {
  sentToWhatsApp,
  sentToChooser,
  fallbackToChooser,
  unsupportedPlatform,
  failed,
}

class ApkShareService {
  const ApkShareService({
    MethodChannel? channel,
    this.isAndroidOverride,
  }) : _channel = channel ?? const MethodChannel(channelName);

  static const String channelName = 'vetopick/apk_share';
  static const String defaultCaption =
      'Cobain VetoPick — aplikasi anti-terserah buat nentuin makan, nongkrong, atau tontonan dalam 15 detik!';

  final MethodChannel _channel;
  final bool? isAndroidOverride;

  bool get _isAndroid =>
      isAndroidOverride ??
      (!kIsWeb && defaultTargetPlatform == TargetPlatform.android);

  Future<ApkShareOutcome> shareApk({
    required ApkShareTarget target,
    String caption = defaultCaption,
  }) async {
    if (!_isAndroid) {
      return ApkShareOutcome.unsupportedPlatform;
    }

    try {
      final response = await _channel.invokeMethod<String>('shareApk', {
        'target': target.name,
        'caption': caption,
      });

      return switch (response) {
        'whatsapp' => ApkShareOutcome.sentToWhatsApp,
        'chooser' => ApkShareOutcome.sentToChooser,
        'chooser_fallback' => ApkShareOutcome.fallbackToChooser,
        _ => ApkShareOutcome.sentToChooser,
      };
    } on PlatformException {
      return ApkShareOutcome.failed;
    } on MissingPluginException {
      return ApkShareOutcome.unsupportedPlatform;
    }
  }
}
