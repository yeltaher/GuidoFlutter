import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:guido/core/database/settings_provider.dart';
import 'package:guido/features/vr_safety/presentation/vr_headset_tutorial_dialog.dart';
import 'package:guido/features/meditation/presentation/explanation_screen.dart';
import 'package:guido/features/meditation/presentation/experience_content_helper.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Requisito 1: YouTube Player Errore 153 e Configurazioni In-App', () {
    test('vr_headset_tutorial_dialog.dart uses https youtube-nocookie with origin and mobile userAgent', () {
      final file = File('lib/features/vr_safety/presentation/vr_headset_tutorial_dialog.dart');
      final code = file.readAsStringSync();

      expect(code.contains('https://www.youtube-nocookie.com/embed/'), isTrue,
          reason: 'Must use youtube-nocookie embed URL');
      expect(code.contains('origin=https://www.youtube-nocookie.com'), isTrue,
          reason: 'Must specify valid HTTPS origin for iframe policies');
      expect(code.contains("'Referer': 'https://www.youtube-nocookie.com/'"), isTrue,
          reason: 'Must send valid Referer header to bypass error 153');
      expect(code.contains('allowsInlineMediaPlayback: true'), isTrue);
      expect(code.contains('mediaPlaybackRequiresUserGesture: false'), isTrue);
      expect(code.contains('javaScriptEnabled: true'), isTrue);
      expect(code.contains('userAgent:'), isTrue,
          reason: 'Must supply modern mobile userAgent');
      expect(code.contains('youtube-nocookie.com'), isTrue,
          reason: 'shouldOverrideUrlLoading must permit youtube-nocookie domains');
    });

    testWidgets('VrHeadsetTutorialDialog instantiates cleanly without errors', (tester) async {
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
      expect(find.byType(VrHeadsetTutorialDialog), findsOneWidget);
      expect(find.textContaining('Tutorial Sicurezza Visore'), findsOneWidget);
    });
  });

  group('Requisito 2: Scorrimento Testo Fluido con ShaderMask Anti-Clipping', () {
    test('explanation_screen.dart wraps text SingleChildScrollView in ShaderMask with vertical fade stops', () {
      final file = File('lib/features/meditation/presentation/explanation_screen.dart');
      final code = file.readAsStringSync();

      expect(code.contains('ShaderMask('), isTrue,
          reason: 'Must use ShaderMask for gradient fade-out');
      expect(code.contains('stops: [0.0, 0.08, 0.92, 1.0]'), isTrue,
          reason: 'Must configure smooth Japanese fade stops at top and bottom');
      expect(code.contains('BlendMode.dstIn'), isTrue,
          reason: 'Must use dstIn blend mode for alpha channel mask');
      expect(code.contains('SingleChildScrollView('), isTrue);
    });

    testWidgets('ExplanationScreen renders ShaderMask and SingleChildScrollView correctly', (tester) async {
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

      // Verifica presenza dello ShaderMask
      expect(find.byType(ShaderMask), findsWidgets);
      // Verifica presenza del SingleChildScrollView
      expect(find.byType(SingleChildScrollView), findsOneWidget);
      // Verifica testi di descrizione e procedimento
      expect(find.text('PROCEDIMENTO'), findsOneWidget);
      expect(find.textContaining('Porta la mano destra verso il naso'), findsOneWidget);
    });
  });

  group('Requisito 3: Estrazione Immagini DOCX e Sfondo Oscurato per Ogni Esperienza', () {
    test('pubspec.yaml registers assets/images/experiences/', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      expect(pubspec.contains('- assets/images/experiences/'), isTrue,
          reason: 'assets/images/experiences/ must be registered in pubspec.yaml');
    });

    test('All 8 experience background images extracted from DOCX exist and have non-zero size', () {
      final expectedImages = [
        'bg_meditazione_generale_acqua.jpg',
        'bg_meditazione_mattino_acqua.jpg',
        'bg_meditazione_pomeriggio_acqua.jpg',
        'bg_meditazione_sera_acqua.jpg',
        'bg_respirazione_acqua.jpg',
        'bg_respirazione_aria.jpg',
        'bg_respirazione_terra.jpg',
        'bg_respirazione_fuoco.jpg',
      ];

      for (final img in expectedImages) {
        final f = File('assets/images/experiences/$img');
        expect(f.existsSync(), isTrue, reason: '$img must exist on disk');
        expect(f.lengthSync(), greaterThan(30000), reason: '$img must be a valid high-res image');
      }
    });

    test('ExperienceContentHelper maps each experience to its corresponding DOCX image', () {
      final respAcqua = ExperienceContentHelper.getContent(title: 'Respirazione Acqua', isItalian: true);
      expect(respAcqua.imageAssetPath, 'assets/images/experiences/bg_respirazione_acqua.jpg');

      final respAria = ExperienceContentHelper.getContent(title: 'Respirazione Aria', isItalian: true);
      expect(respAria.imageAssetPath, 'assets/images/experiences/bg_respirazione_aria.jpg');

      final respTerra = ExperienceContentHelper.getContent(title: 'Respirazione Terra', isItalian: true);
      expect(respTerra.imageAssetPath, 'assets/images/experiences/bg_respirazione_terra.jpg');

      final respFuoco = ExperienceContentHelper.getContent(title: 'Respirazione Fuoco', isItalian: true);
      expect(respFuoco.imageAssetPath, 'assets/images/experiences/bg_respirazione_fuoco.jpg');

      final medMattino = ExperienceContentHelper.getContent(title: 'Meditazione del Mattino (Acqua)', isItalian: true);
      expect(medMattino.imageAssetPath, 'assets/images/experiences/bg_meditazione_mattino_acqua.jpg');

      final medPomeriggio = ExperienceContentHelper.getContent(title: 'Meditazione del Pomeriggio (Acqua)', isItalian: true);
      expect(medPomeriggio.imageAssetPath, 'assets/images/experiences/bg_meditazione_pomeriggio_acqua.jpg');

      final medSera = ExperienceContentHelper.getContent(title: 'Meditazione della Sera (Acqua)', isItalian: true);
      expect(medSera.imageAssetPath, 'assets/images/experiences/bg_meditazione_sera_acqua.jpg');

      final medGenerale = ExperienceContentHelper.getContent(title: 'Meditazione Generale Acqua', isItalian: true);
      expect(medGenerale.imageAssetPath, 'assets/images/experiences/bg_meditazione_generale_acqua.jpg');
    });

    testWidgets('ExplanationScreen displays background Image and darkened overlay Stack', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPrefsProvider.overrideWithValue(prefs),
          ],
          child: const MaterialApp(
            home: ExplanationScreen(
              title: 'Respirazione Fuoco',
              voicePath: '',
              ambientPath: '',
              breathingAudioPath: 'dummy',
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verifica che ci sia l'immagine di background
      final imageFinder = find.byType(Image);
      expect(imageFinder, findsWidgets);

      final Image imgWidget = tester.widget(imageFinder.first);
      expect(imgWidget.image, isA<AssetImage>());
      final assetImg = imgWidget.image as AssetImage;
      expect(assetImg.assetName, 'assets/images/experiences/bg_respirazione_fuoco.jpg');

      // Verifica che la schermata contenga il titolo e il badge
      expect(find.text('RESPIRAZIONE VR'), findsOneWidget);
      expect(find.text('RESPIRAZIONE PERCORSO FUOCO'), findsOneWidget);
    });
  });
}
