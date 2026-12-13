import 'package:material_ui/material_ui.dart';

import 'app/theme/app_theme.dart';
import 'core/controllers/deck_controller.dart';
import 'core/data/local_storage_service.dart';
import 'core/services/apk_share_service.dart';
import 'features/home/home_screen.dart';
import 'features/onboarding/onboarding_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = LocalStorageService(SharedPreferencesStore());
  final controller = DeckController(storage);
  await controller.init();
  runApp(VetoPickApp(controller: controller));
}

class VetoPickApp extends StatelessWidget {
  const VetoPickApp({
    super.key,
    required this.controller,
    this.shareService = const ApkShareService(),
    this.useGoogleFonts = true,
  });

  final DeckController controller;
  final ApkShareService shareService;
  final bool useGoogleFonts;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'VetoPick',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(useGoogleFonts: useGoogleFonts),
          darkTheme: AppTheme.dark(useGoogleFonts: useGoogleFonts),
          themeMode: controller.themeMode,
          home: controller.hasCompletedOnboarding
              ? HomeScreen(
                  controller: controller,
                  shareService: shareService,
                )
              : OnboardingScreen(
                  onComplete: controller.completeOnboarding,
                ),
        );
      },
    );
  }
}
