import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:guido/core/database/settings_provider.dart';
import 'package:guido/features/vr_safety/presentation/vr_headset_tutorial_dialog.dart';
import 'package:guido/features/menu/presentation/widgets/coming_soon_dialog.dart';
import 'package:guido/features/meditation/presentation/explanation_screen.dart';
import 'package:guido/features/menu/presentation/settings_tab.dart';
import 'package:guido/features/menu/presentation/home_japandi_tab.dart';
import 'package:guido/features/menu/presentation/meditate_tab.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Punto 1: Tutorial Visore In-App con Player YouTube e 4 Consigli', () {
    testWidgets('VrHeadsetTutorialDialog renders in-app player and all 4 safety tips', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPrefsProvider.overrideWithValue(prefs),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: VrHeadsetTutorialDialog(),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verifica titolo e player container
      expect(find.byType(VrHeadsetTutorialDialog), findsOneWidget);
      expect(find.textContaining('Tutorial Sicurezza Visore'), findsOneWidget);
      expect(find.textContaining('Video Tutorial VR'), findsOneWidget);

      // Verifica i 4 consigli di sicurezza essenziali
      expect(find.textContaining('1. Postura Seduta'), findsOneWidget);
      expect(find.textContaining('2. Calibrazione Visore'), findsOneWidget);
      expect(find.textContaining('3. Pause Regolari'), findsOneWidget);
      expect(find.textContaining('4. Gestione Sensibilità'), findsOneWidget);

      // Verifica bottone di conferma Japandi
      expect(find.text('HO CAPITO, SONO PRONTO'), findsOneWidget);

      // Verifica selettore IT / EN dentro al dialog e switch al volo in EN
      expect(find.byKey(const Key('btn_tutorial_lang_it')), findsOneWidget);
      expect(find.byKey(const Key('btn_tutorial_lang_en')), findsOneWidget);
      await tester.tap(find.byKey(const Key('btn_tutorial_lang_en')));
      await tester.pumpAndSettle();

      expect(find.textContaining('VR Headset Safety Tutorial'), findsOneWidget);
      expect(find.textContaining('1. Seated Posture'), findsOneWidget);
      expect(find.text("GOT IT, I'M READY"), findsOneWidget);

      // Torna su IT
      await tester.tap(find.byKey(const Key('btn_tutorial_lang_it')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Tutorial Sicurezza Visore'), findsOneWidget);
    });

    test('VrHeadsetTutorialDialog exposes separate IT/EN video IDs and English caption query params', () {
      expect(VrHeadsetTutorialDialog.italianVideoId, 'xFZ1qjz0elw');
      expect(VrHeadsetTutorialDialog.englishVideoId, 'xFZ1qjz0elw');

      final enUrl = VrHeadsetTutorialDialog.buildEmbedUrl(
        videoId: VrHeadsetTutorialDialog.englishVideoId,
        isItalian: false,
      );
      expect(enUrl.contains('hl=en&cc_lang_pref=en&cc_load_policy=1'), isTrue);

      final itUrl = VrHeadsetTutorialDialog.buildEmbedUrl(
        videoId: VrHeadsetTutorialDialog.italianVideoId,
        isItalian: true,
      );
      expect(itUrl.contains('hl=it&cc_lang_pref=it'), isTrue);
    });

    testWidgets('ExplanationScreen displays tutorial action in AppBar and tutorial banner', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPrefsProvider.overrideWithValue(prefs),
          ],
          child: const MaterialApp(
            home: ExplanationScreen(
              title: 'Respirazione Acqua',
              voicePath: 'assets/audio/ambient/acqua.mp3',
              ambientPath: 'assets/audio/ambient/acqua.mp3',
              breathingAudioPath: 'assets/audio/ambient/acqua.mp3',
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verifica icona AppBar per tutorial visore
      expect(find.byIcon(Icons.smart_display_rounded), findsOneWidget);

      // Verifica card / banner "Guida Visore & Tutorial Video" sopra i tasti di avvio
      expect(find.text('Guida Visore & Tutorial Video'), findsOneWidget);
      expect(find.textContaining('Player YouTube in-app'), findsOneWidget);
    });

    testWidgets('SettingsTab displays Tutorial Sicurezza Visore setting', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPrefsProvider.overrideWithValue(prefs),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: SettingsTab(),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verifica che SettingsTab mostri la voce "Tutorial Sicurezza Visore"
      expect(find.text('TUTORIAL SICUREZZA VISORE'), findsOneWidget);
      expect(find.text('Guarda Tutorial'), findsOneWidget);
    });
  });

  group('Punto 2: Suoni del Mixer Ambientale e Registrazione Asset', () {
    test('pubspec.yaml explicitly registers assets/audio/ambient/ and assets/audio/respirazioni/', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      expect(pubspec.contains('- assets/audio/ambient/'), isTrue);
      expect(pubspec.contains('- assets/audio/respirazioni/'), isTrue);
    });

    test('Ambient audio files exist in assets directories and have non-zero size', () {
      final rain = File('assets/audio/ambient/acqua.mp3');
      final windAmbient = File('assets/audio/ambient/vento.m4a');
      final windResp = File('assets/audio/respirazioni/vento.m4a');
      final music = File('assets/audio/ambient/musica_eterea.m4a');

      expect(rain.existsSync(), isTrue, reason: 'acqua.mp3 must exist in assets/audio/ambient/');
      expect(rain.lengthSync(), greaterThan(100000));

      expect(windAmbient.existsSync(), isTrue, reason: 'vento.m4a must exist in assets/audio/ambient/');
      expect(windAmbient.lengthSync(), greaterThan(100000));

      expect(windResp.existsSync(), isTrue, reason: 'vento.m4a must exist in assets/audio/respirazioni/');
      expect(windResp.lengthSync(), greaterThan(100000));

      expect(music.existsSync(), isTrue, reason: 'musica_eterea.m4a must exist in assets/audio/ambient/');
      expect(music.lengthSync(), greaterThan(100000));
    });

    test('zen_sound_mixer_view.dart references valid registered audio asset paths', () {
      final source = File('lib/features/menu/presentation/zen_sound_mixer_view.dart').readAsStringSync();
      expect(source.contains("'assets/audio/ambient/acqua.mp3'"), isTrue);
      expect(source.contains("'assets/audio/ambient/vento.m4a'"), isTrue);
      expect(source.contains("'assets/audio/ambient/musica_eterea.m4a'"), isTrue);
    });
  });

  group('Punto 3: Teaser Roadmap Prossima Uscita', () {
    testWidgets('ComingSoonDialog renders month, free general meditation and production notice', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ComingSoonDialog(
              element: 'Terra',
              month: 'GENNAIO',
              elementColor: Color(0xFF84CC16),
              isDark: true,
              isItalian: true,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('PROSSIMA USCITA: GENNAIO'), findsOneWidget);
      expect(find.text('Percorso Terra in Arrivo'), findsOneWidget);
      expect(find.text('Meditazione Generale Gratuita'), findsOneWidget);
      expect(find.text('Percorsi Completi in Produzione'), findsOneWidget);
      expect(find.text('Respirazione VR Disponibile'), findsOneWidget);
      expect(find.text('RITORNA AL GIARDINO'), findsOneWidget);
    });

    testWidgets('HomeJapandiTab renders Prossima Uscita badges for Terra, Aria, and Fuoco', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPrefsProvider.overrideWithValue(prefs),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: HomeJapandiTab(),
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Verifica la presenza dei badge Prossima Uscita
      expect(find.text('PROSSIMA USCITA: GENNAIO'), findsWidgets); // Terra
      expect(find.text('PROSSIMA USCITA: MARZO'), findsWidgets);   // Aria
      expect(find.text('PROSSIMA USCITA: MAGGIO'), findsWidgets);  // Fuoco
    });

    testWidgets('MeditateTab renders Prossima Uscita badges for Terra, Aria, and Fuoco', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPrefsProvider.overrideWithValue(prefs),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: MeditateTab(),
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('PROSSIMA USCITA: GENNAIO'), findsWidgets);
      expect(find.text('PROSSIMA USCITA: MARZO'), findsWidgets);
      expect(find.text('PROSSIMA USCITA: MAGGIO'), findsWidgets);
    });
  });
}
