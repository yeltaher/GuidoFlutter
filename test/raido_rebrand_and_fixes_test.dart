import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:guido/core/database/app_initializer_provider.dart';
import 'package:guido/core/database/settings_provider.dart';
import 'package:guido/core/session/experience_duration_helper.dart';
import 'package:guido/core/session/zen_session_dto.dart';
import 'package:guido/features/meditation/presentation/experience_content_helper.dart';
import 'package:guido/features/meditation/presentation/explanation_screen.dart';
import 'package:guido/features/menu/presentation/home_japandi_tab.dart';
import 'package:guido/features/menu/presentation/meditate_tab.dart';
import 'package:guido/features/onboarding/presentation/wolf_onboarding_view.dart';
import 'package:guido/features/vr_experiences/domain/vr_experience_type.dart';
import 'package:guido/features/vr_safety/presentation/vr_headset_tutorial_dialog.dart';
import 'package:guido/l10n/app_localizations_en.dart';
import 'package:guido/l10n/app_localizations_it.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('1. Rebrand Guido -> Raido & Rune Onboarding', () {
    test('Manifests, main.dart and localizations use Raido branding', () {
      final androidManifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
      expect(androidManifest.contains('android:label="Raido"'), isTrue);

      final infoPlist = File('ios/Runner/Info.plist').readAsStringSync();
      expect(infoPlist.contains('<string>Raido</string>'), isTrue);
      expect(infoPlist.contains('UIApplicationSceneManifest'), isTrue);

      final mainDart = File('lib/main.dart').readAsStringSync();
      expect(mainDart.contains("title: 'Raido'"), isTrue);

      final enLoc = AppLocalizationsEn();
      expect(enLoc.premiumTitle, 'Unlock Raido Premium');
      expect(enLoc.splashTitle, 'RAIDO');

      final itLoc = AppLocalizationsIt();
      expect(itLoc.premiumTitle, 'Sblocca Raido Premium');
      expect(itLoc.splashTitle, 'RAIDO');
    });

    testWidgets('WolfOnboardingView displays Raido Rune and Raido greeting without wolf painter', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPrefsInstanceProvider.overrideWith((ref) => prefs),
            sharedPrefsProvider.overrideWithValue(prefs),
          ],
          child: const MaterialApp(home: WolfOnboardingView()),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Raido'), findsOneWidget);
      expect(find.text('Ciao! Sono Raido'), findsOneWidget);
      expect(find.byType(RaidoRuneWidget), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });
  });

  group('2. AudioSession iOS & Multi-Player Mixer Fixes', () {
    test('audio_service.dart & zen_sound_mixer_view.dart remove defaultToSpeaker and share AudioSession safely', () {
      final audioService = File('lib/core/audio/audio_service.dart').readAsStringSync();
      expect(audioService.contains('defaultToSpeaker'), isFalse);
      expect(audioService.contains('AVAudioSessionCategoryOptions.mixWithOthers'), isTrue);
      expect(audioService.contains('handleAudioSessionActivation: false'), isTrue);
      expect(audioService.contains('gainTransientMayDuck'), isTrue);

      final mixer = File('lib/features/menu/presentation/zen_sound_mixer_view.dart').readAsStringSync();
      expect(mixer.contains('defaultToSpeaker'), isFalse);
      expect(mixer.contains('AVAudioSessionCategoryOptions.mixWithOthers'), isTrue);
      expect(mixer.contains('handleAudioSessionActivation: false'), isTrue);
      expect(mixer.contains('gainTransientMayDuck'), isTrue);
      expect(mixer.contains('_initFuture'), isTrue);
    });
  });

  group('3 & 4 & 7. Voice Labels, Bright Overlay, Posture Photos, Fire Cadence & Morning Bugfix', () {
    test('ExperienceContentHelper resolves Morning Water, Fire 4-4-4-4 cadence and posture images', () {
      final morningIt = ExperienceContentHelper.getContent(
        title: "Il Respiro dell'Alba",
        sceneName: ZenScenes.waterMeditation,
        isItalian: true,
      );
      expect(morningIt.title, 'Meditazione del Mattino • Acqua');

      final morningEn = ExperienceContentHelper.getContent(
        title: "Dawn Breath",
        sceneName: ZenScenes.waterMeditationMorning,
        isItalian: false,
      );
      expect(morningEn.title, 'Morning Meditation • Water');
      expect(
        morningEn.description,
        contains('Begin your day by dedicating a few minutes to self-awareness.'),
      );

      final fireIt = ExperienceContentHelper.getContent(
        title: 'Respirazione Fuoco',
        isItalian: true,
      );
      expect(fireIt.procedure, contains('4s Inspira • 4s Trattieni • 4s Espira • 4s Trattieni'));

      final fireEn = ExperienceContentHelper.getContent(
        title: 'Fire Breathing',
        isItalian: false,
      );
      expect(fireEn.procedure, contains('4s Inhale • 4s Hold • 4s Exhale • 4s Hold'));

      final waterBreath = ExperienceContentHelper.getContent(
        title: 'Respirazione Acqua',
        isItalian: true,
      );
      expect(
        waterBreath.postureImageAssetPath,
        'assets/images/experiences/postura_respirazione_acqua.jpg',
      );

      final airBreath = ExperienceContentHelper.getContent(
        title: 'Respirazione Aria',
        isItalian: true,
      );
      expect(
        airBreath.postureImageAssetPath,
        'assets/images/experiences/postura_respirazione_aria.jpg',
      );
    });

    testWidgets('ExplanationScreen shows Femminile/Maschile in IT and Female/Male in EN without Michela/Luigi', (tester) async {
      SharedPreferences.setMockInitialValues({'Lang': 0});
      final prefsIt = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPrefsInstanceProvider.overrideWith((ref) => prefsIt),
            sharedPrefsProvider.overrideWithValue(prefsIt),
          ],
          child: const MaterialApp(
            home: ExplanationScreen(
              title: 'Respirazione Acqua',
              voicePath: '',
              ambientPath: '',
              breathingAudioPath: 'dummy',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Femminile'), findsOneWidget);
      expect(find.text('Maschile'), findsOneWidget);
      expect(find.textContaining('Michela'), findsNothing);
      expect(find.textContaining('Luigi'), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();

      SharedPreferences.setMockInitialValues({'Lang': 1});
      final prefsEn = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPrefsInstanceProvider.overrideWith((ref) => prefsEn),
            sharedPrefsProvider.overrideWithValue(prefsEn),
          ],
          child: const MaterialApp(
            home: ExplanationScreen(
              title: 'Air Breathing',
              voicePath: '',
              ambientPath: '',
              breathingAudioPath: 'dummy',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Female'), findsOneWidget);
      expect(find.text('Male'), findsOneWidget);
      expect(find.textContaining('Michela'), findsNothing);
      expect(find.textContaining('Luigi'), findsNothing);
    });
  });

  group('5, 6, 8, 9. Tutorial Video ID, Free/Premium Breathing Gating, Full EN Home & Real Durations', () {
    test('VrHeadsetTutorialDialog defaults to videoId xFZ1qjz0elw', () {
      const dialog = VrHeadsetTutorialDialog();
      expect(dialog.videoId, 'xFZ1qjz0elw');
    });

    test('ExperienceDurationHelper computes accurate real rounded durations', () {
      expect(ExperienceDurationHelper.durationMinutesFor(VrExperienceType.meditazioneGeneraleAcqua), 8);
      expect(ExperienceDurationHelper.durationMinutesFor(VrExperienceType.meditazioneMattinoAcqua), 6);
      expect(ExperienceDurationHelper.durationMinutesFor(VrExperienceType.meditazionePomeriggioAcqua), 6);
      expect(ExperienceDurationHelper.durationMinutesFor(VrExperienceType.meditazioneSeraAcqua), 6);
      expect(ExperienceDurationHelper.durationMinutesFor(VrExperienceType.respirazioneAcqua, voiceSex: 1), 2);
      expect(ExperienceDurationHelper.durationMinutesFor(VrExperienceType.respirazioneAcqua, voiceSex: 0), 3);
      expect(ExperienceDurationHelper.durationMinutesFor(VrExperienceType.respirazioneAria), 2);
      expect(ExperienceDurationHelper.durationMinutesFor(VrExperienceType.respirazioneFuoco), 1);
      expect(ExperienceDurationHelper.durationMinutesFor(VrExperienceType.respirazioneTerra), 1);
    });

    testWidgets('HomeJapandiTab in English shows zero Italian strings and allows free Air Breathing', (tester) async {
      tester.view.physicalSize = const Size(900, 3200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      SharedPreferences.setMockInitialValues({
        'Lang': 1,
        'QuizRecommendedTitle': 'Percorso Acqua (Consigliato)',
      });
      final prefs = await SharedPreferences.getInstance();

      String? navigatedRoute;
      final router = GoRouter(
        initialLocation: '/home',
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const Scaffold(body: HomeJapandiTab()),
          ),
          GoRoute(
            path: '/explanation',
            builder: (context, state) {
              navigatedRoute = '/explanation';
              return const Scaffold(body: Text('Explanation Target'));
            },
          ),
          GoRoute(
            path: '/premium',
            builder: (context, state) {
              navigatedRoute = '/premium';
              return const Scaffold(body: Text('Premium Target'));
            },
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPrefsInstanceProvider.overrideWith((ref) => prefs),
            sharedPrefsProvider.overrideWithValue(prefs),
          ],
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Raido'), findsOneWidget);
      expect(find.text('OPEN AIR • 18°C'), findsOneWidget);
      expect(find.text('🎵 Zen Sounds'), findsOneWidget);
      expect(find.text('VR Guide & Tutorial'), findsOneWidget);
      expect(find.text('Water Path (Recommended)'), findsOneWidget);
      expect(find.text('6 MIN • WATER'), findsOneWidget);
      expect(find.text('BREATHWORK'), findsWidgets);
      expect(find.text('MEDITATION'), findsWidgets);
      expect(find.text('FREE'), findsWidgets);

      // Zero leftover Italian labels in English mode
      expect(find.text('ARIA LIBERA • 18°C'), findsNothing);
      expect(find.text('🎵 Suoni Zen'), findsNothing);
      expect(find.text('Percorso Acqua (Consigliato)'), findsNothing);
      expect(find.text('GRATIS'), findsNothing);
      expect(find.text('RESPIRAZIONE'), findsNothing);
      expect(find.text('MEDITAZIONE'), findsNothing);

      // Air Breathing is FREE: tapping routes to /explanation
      final airFinder = find.text('Air Breathing');
      await tester.ensureVisible(airFinder);
      await tester.pump();
      await tester.tap(airFinder);
      await tester.pumpAndSettle();
      expect(navigatedRoute, '/explanation');
    });

    testWidgets('MeditateTab renders VR Guide & Tutorial and allows free Air Breath', (tester) async {
      tester.view.physicalSize = const Size(900, 3200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      SharedPreferences.setMockInitialValues({'Lang': 0});
      final prefs = await SharedPreferences.getInstance();

      String? navigatedRoute;
      final router = GoRouter(
        initialLocation: '/meditate',
        routes: [
          GoRoute(
            path: '/meditate',
            builder: (context, state) => const Scaffold(body: MeditateTab()),
          ),
          GoRoute(
            path: '/explanation',
            builder: (context, state) {
              navigatedRoute = '/explanation';
              return const Scaffold(body: Text('Explanation Target'));
            },
          ),
          GoRoute(
            path: '/premium',
            builder: (context, state) {
              navigatedRoute = '/premium';
              return const Scaffold(body: Text('Premium Target'));
            },
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPrefsInstanceProvider.overrideWith((ref) => prefs),
            sharedPrefsProvider.overrideWithValue(prefs),
          ],
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Guida & Tutorial VR'), findsOneWidget);
      expect(find.text('8 MIN'), findsOneWidget);
      expect(find.text('6 MIN'), findsWidgets);
      expect(find.text('2 MIN'), findsWidgets);
      expect(find.text('1 MIN'), findsWidgets);

      final airBreathFinder = find.text('Respirazione Aria (Gratis)');
      await tester.ensureVisible(airBreathFinder);
      await tester.pumpAndSettle();
      await tester.tap(airBreathFinder);
      await tester.pumpAndSettle();
      expect(navigatedRoute, '/explanation');
    });
  });
}
