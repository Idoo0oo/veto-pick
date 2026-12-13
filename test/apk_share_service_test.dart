import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hello_app/core/controllers/deck_controller.dart';
import 'package:hello_app/core/data/local_storage_service.dart';
import 'package:hello_app/core/services/apk_share_service.dart';
import 'package:hello_app/main.dart';

class _FakeApkShareService extends ApkShareService {
  _FakeApkShareService(this.outcome);

  final ApkShareOutcome outcome;
  ApkShareTarget? lastTarget;

  @override
  Future<ApkShareOutcome> shareApk({
    required ApkShareTarget target,
    String caption = ApkShareService.defaultCaption,
  }) async {
    lastTarget = target;
    return outcome;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ApkShareService', () {
    const channel = MethodChannel(ApkShareService.channelName);

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    test('invokes native shareApk channel for WhatsApp and anywhere targets',
        () async {
      final capturedTargets = <String>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        expect(call.method, 'shareApk');
        final args = call.arguments as Map<Object?, Object?>;
        final target = args['target'] as String;
        capturedTargets.add(target);
        return target == 'whatsapp' ? 'whatsapp' : 'chooser';
      });

      const service = ApkShareService(isAndroidOverride: true);

      final waResult = await service.shareApk(target: ApkShareTarget.whatsapp);
      final anyResult = await service.shareApk(target: ApkShareTarget.anywhere);

      expect(waResult, ApkShareOutcome.sentToWhatsApp);
      expect(anyResult, ApkShareOutcome.sentToChooser);
      expect(capturedTargets, ['whatsapp', 'anywhere']);
    });

    test('returns unsupportedPlatform on non-Android platforms', () async {
      const service = ApkShareService(isAndroidOverride: false);
      final result = await service.shareApk(target: ApkShareTarget.whatsapp);
      expect(result, ApkShareOutcome.unsupportedPlatform);
    });
  });

  testWidgets('Home Hub opens Share APK sheet and triggers WhatsApp share',
      (tester) async {
    final storage = LocalStorageService(InMemoryKeyValueStore());
    await storage.saveOnboardingDone(true);
    final controller = DeckController(storage);
    await controller.init();

    final fakeShare = _FakeApkShareService(ApkShareOutcome.sentToWhatsApp);

    await tester.pumpWidget(
      VetoPickApp(
        controller: controller,
        shareService: fakeShare,
        useGoogleFonts: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Bagikan APK VetoPick'));
    await tester.pumpAndSettle();

    expect(find.text('Kirim VetoPick ke Teman'), findsOneWidget);
    expect(find.text('Kirim Langsung ke WhatsApp'), findsOneWidget);
    expect(find.text('Kirim ke Mana Saja'), findsOneWidget);

    await tester.tap(find.text('Kirim Langsung ke WhatsApp'));
    await tester.pumpAndSettle();

    expect(fakeShare.lastTarget, ApkShareTarget.whatsapp);
  });
}
