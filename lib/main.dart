import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:material_ui/material_ui.dart';

import 'app/theme/app_theme.dart';
import 'core/controllers/deck_controller.dart';
import 'core/data/local_storage_service.dart';
import 'core/services/apk_share_service.dart';
import 'core/widgets/responsive_app_frame.dart';
import 'features/home/home_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/remote_veto/remote_join_screen.dart';
import 'features/remote_veto/remote_link_parser.dart';
import 'features/remote_veto/remote_room_repository.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  RemoteRoomRepository remoteRepository =
      const UnavailableRemoteRoomRepository();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    remoteRepository = FirestoreRemoteRoomRepository();
  } catch (error) {
    debugPrint('Firebase init skipped/failed (offline fallback active): $error');
  }

  final storage = LocalStorageService(SharedPreferencesStore());
  final controller = DeckController(storage);
  await controller.init();

  final initialRoomCode =
      kIsWeb ? RemoteLinkParser.extractRoomCodeFromUri(Uri.base) : null;

  runApp(
    VetoPickApp(
      controller: controller,
      remoteRepository: remoteRepository,
      initialRoomCode: initialRoomCode,
    ),
  );
}

class VetoPickApp extends StatefulWidget {
  const VetoPickApp({
    super.key,
    required this.controller,
    this.shareService = const ApkShareService(),
    this.remoteRepository = const UnavailableRemoteRoomRepository(),
    this.initialRoomCode,
    this.useGoogleFonts = true,
  });

  final DeckController controller;
  final ApkShareService shareService;
  final RemoteRoomRepository remoteRepository;
  final String? initialRoomCode;
  final bool useGoogleFonts;

  @override
  State<VetoPickApp> createState() => _VetoPickAppState();
}

class _VetoPickAppState extends State<VetoPickApp> {
  String? _activeDeepLinkRoomCode;

  @override
  void initState() {
    super.initState();
    _activeDeepLinkRoomCode = widget.initialRoomCode;
  }

  void _exitDeepLinkToHome() {
    widget.controller.completeOnboarding();
    setState(() => _activeDeepLinkRoomCode = null);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final deepLinkCode = _activeDeepLinkRoomCode;

        return MaterialApp(
          title: 'VetoPick',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(useGoogleFonts: widget.useGoogleFonts),
          darkTheme: AppTheme.dark(useGoogleFonts: widget.useGoogleFonts),
          themeMode: widget.controller.themeMode,
          builder: (context, child) {
            return ResponsiveAppFrame(
              child: child ?? const SizedBox.shrink(),
            );
          },
          onGenerateRoute: (settings) {
            final parsedCode =
                RemoteLinkParser.extractRoomCodeFromRoute(settings.name);
            if (parsedCode != null) {
              return MaterialPageRoute<void>(
                settings: settings,
                builder: (routeContext) => RemoteJoinScreen(
                  roomCode: parsedCode,
                  repository: widget.remoteRepository,
                  onGoHome: () {
                    widget.controller.completeOnboarding();
                    Navigator.of(routeContext).pushAndRemoveUntil(
                      MaterialPageRoute<void>(
                        builder: (_) => HomeScreen(
                          controller: widget.controller,
                          shareService: widget.shareService,
                          remoteRepository: widget.remoteRepository,
                        ),
                      ),
                      (_) => false,
                    );
                  },
                ),
              );
            }
            return null;
          },
          home: deepLinkCode != null
              ? RemoteJoinScreen(
                  roomCode: deepLinkCode,
                  repository: widget.remoteRepository,
                  onGoHome: _exitDeepLinkToHome,
                )
              : widget.controller.hasCompletedOnboarding
                  ? HomeScreen(
                      controller: widget.controller,
                      shareService: widget.shareService,
                      remoteRepository: widget.remoteRepository,
                    )
                  : OnboardingScreen(
                      onComplete: widget.controller.completeOnboarding,
                    ),
        );
      },
    );
  }
}
