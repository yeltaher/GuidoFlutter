import 'dart:io';
import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/database/settings_provider.dart';

/// Mostra il dialogo in stile Japandi contenente il player YouTube in-app
/// e la checklist dei 4 consigli di sicurezza per il visore VR Cardboard.
Future<void> showVrHeadsetTutorialDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.6),
    barrierDismissible: true,
    builder: (context) => const VrHeadsetTutorialDialog(),
  );
}

class VrHeadsetTutorialDialog extends ConsumerStatefulWidget {
  final String videoId;

  const VrHeadsetTutorialDialog({
    super.key,
    this.videoId = '6B6k5zFp4hE',
  });

  static Future<void> show(BuildContext context) =>
      showVrHeadsetTutorialDialog(context);

  @override
  ConsumerState<VrHeadsetTutorialDialog> createState() =>
      _VrHeadsetTutorialDialogState();
}

class _VrHeadsetTutorialDialogState
    extends ConsumerState<VrHeadsetTutorialDialog> {
  bool _isLoadingVideo = true;
  InAppWebViewController? _webViewController;

  bool get _isTestEnvironment {
    if (kIsWeb) return false;
    try {
      return Platform.environment.containsKey('FLUTTER_TEST');
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final isDark = settings.isDarkTheme;
    final isIt = settings.language == 0;
    final accentColor = AppColors.getActiveAccentColor(isDark);
    final textColor = AppColors.getTextColor(isDark);
    final subTextColor = AppColors.getSubTextColor(isDark);

    final embedUrl =
        'https://www.youtube-nocookie.com/embed/${widget.videoId}?playsinline=1&rel=0&modestbranding=1&controls=1&enablejsapi=1&origin=https://www.youtube-nocookie.com';

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 480, maxHeight: 680),
          decoration: AppColors.japandiCardDecoration(
            isDark,
            borderRadius: 28.0,
            opacity: 0.96,
          ),
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header con Titolo e Bottone Chiudi
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: accentColor.withValues(alpha: isDark ? 0.14 : 0.18),
                    ),
                    child: Icon(
                      Icons.smart_display_rounded,
                      color: accentColor,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isIt
                              ? "Tutorial Sicurezza Visore"
                              : "VR Headset Safety Tutorial",
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: textColor,
                          ),
                        ),
                        Text(
                          isIt
                              ? "Player in-app e consigli essenziali"
                              : "In-app player & essential guidelines",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w500,
                            color: subTextColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.close_rounded,
                      color: subTextColor,
                      size: 22,
                    ),
                    onPressed: () => context.pop(),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Player YouTube In-App
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: accentColor.withValues(alpha: 0.35),
                    width: 1.0,
                  ),
                  color: isDark ? Colors.black : const Color(0xFF0F172A),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Stack(
                      children: [
                        if (_isTestEnvironment)
                          Container(
                            color: Colors.black,
                            alignment: Alignment.center,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.play_circle_fill_rounded,
                                  color: accentColor,
                                  size: 46,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  isIt ? "Video Tutorial VR" : "VR Tutorial Video",
                                  style: GoogleFonts.plusJakartaSans(
                                    color: Colors.white70,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          InAppWebView(
                            initialUrlRequest: URLRequest(
                              url: WebUri(embedUrl),
                              headers: {
                                'Referer': 'https://www.youtube-nocookie.com/',
                              },
                            ),
                            initialSettings: InAppWebViewSettings(
                              allowsInlineMediaPlayback: true,
                              mediaPlaybackRequiresUserGesture: false,
                              javaScriptEnabled: true,
                              transparentBackground: true,
                              supportZoom: false,
                              useWideViewPort: true,
                              userAgent:
                                  'Mozilla/5.0 (Linux; Android 13; Mobile) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36',
                              preferredContentMode: UserPreferredContentMode.MOBILE,
                              allowsAirPlayForMediaPlayback: true,
                              allowsPictureInPictureMediaPlayback: true,
                            ),
                            onWebViewCreated: (controller) {
                              _webViewController = controller;
                            },
                            onLoadStop: (controller, url) {
                              if (mounted) {
                                setState(() {
                                  _isLoadingVideo = false;
                                });
                              }
                            },
                            onReceivedError: (controller, request, error) {
                              debugPrint('YouTube WebView error: ${error.description}');
                            },
                            shouldOverrideUrlLoading:
                                (controller, navigationAction) async {
                              final uri = navigationAction.request.url;
                              if (uri == null) return NavigationActionPolicy.ALLOW;
                              final uriStr = uri.toString().toLowerCase();
                              if (uriStr.contains('youtube.com') ||
                                  uriStr.contains('youtube-nocookie.com') ||
                                  uriStr.contains('googlevideo.com') ||
                                  uriStr.contains('google.com') ||
                                  uriStr.contains('ytimg.com')) {
                                return NavigationActionPolicy.ALLOW;
                              }
                              // Non far uscire l'utente dall'applicazione
                              return NavigationActionPolicy.CANCEL;
                            },
                          ),
                        if (_isLoadingVideo && !_isTestEnvironment)
                          Container(
                            color: Colors.black87,
                            alignment: Alignment.center,
                            child: SizedBox(
                              width: 28,
                              height: 28,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: accentColor,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Checklist dei 4 Consigli di Sicurezza
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    children: [
                      // 1. Postura Seduta
                      _buildSafetyTipCard(
                        icon: Icons.chair_rounded,
                        number: "1",
                        title: isIt ? "Postura Seduta" : "Seated Posture",
                        desc: isIt
                            ? "Siediti o sdraiati comodamente in uno spazio privo di ostacoli per evitare disorientamento o cadute."
                            : "Sit or recline comfortably in an obstacle-free space to maintain physical balance.",
                        accentColor: accentColor,
                        textColor: textColor,
                        subTextColor: subTextColor,
                        isDark: isDark,
                      ),
                      const SizedBox(height: 8),

                      // 2. Calibrazione Visore
                      _buildSafetyTipCard(
                        icon: Icons.visibility_rounded,
                        number: "2",
                        title: isIt ? "Calibrazione Visore" : "Headset Calibration",
                        desc: isIt
                            ? "Regola la distanza interpupillare delle lenti e fissa saldamente lo smartphone per una visione nitida e rilassata."
                            : "Adjust lens focus and ensure your phone is centered for a sharp, relaxed 3D view.",
                        accentColor: accentColor,
                        textColor: textColor,
                        subTextColor: subTextColor,
                        isDark: isDark,
                      ),
                      const SizedBox(height: 8),

                      // 3. Pause Regolari
                      _buildSafetyTipCard(
                        icon: Icons.timer_outlined,
                        number: "3",
                        title: isIt ? "Pause Regolari" : "Regular Breaks",
                        desc: isIt
                            ? "Inizia con sessioni da 5-10 minuti ed effettua brevi pause rigeneranti tra una meditazione e l'altra."
                            : "Start with 5-10 minute sessions and take short resting pauses between sessions.",
                        accentColor: accentColor,
                        textColor: textColor,
                        subTextColor: subTextColor,
                        isDark: isDark,
                      ),
                      const SizedBox(height: 8),

                      // 4. Gestione Sensibilità
                      _buildSafetyTipCard(
                        icon: Icons.health_and_safety_rounded,
                        number: "4",
                        title: isIt ? "Gestione Sensibilità" : "Sensitivity & Comfort",
                        desc: isIt
                            ? "Se avverti vertigini o affaticamento visivo, togli subito il visore e respira a occhi aperti finché non passa."
                            : "If dizziness or disorientation occurs, remove headset immediately and breathe with eyes open.",
                        accentColor: accentColor,
                        textColor: textColor,
                        subTextColor: subTextColor,
                        isDark: isDark,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Bottone di Chiusura Japandi
              Semantics(
                button: true,
                label: isIt ? "Ho capito, chiudi tutorial" : "Understood, close tutorial",
                child: ElevatedButton(
                  onPressed: () {
                    // Ferma la riproduzione video se attivo
                    try {
                      _webViewController?.evaluateJavascript(
                        source:
                            'document.querySelectorAll("video").forEach(v => v.pause());',
                      );
                    } catch (_) {}
                    context.pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                  child: Text(
                    isIt ? "HO CAPITO, SONO PRONTO" : "GOT IT, I'M READY",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSafetyTipCard({
    required IconData icon,
    required String number,
    required String title,
    required String desc,
    required Color accentColor,
    required Color textColor,
    required Color subTextColor,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.03)
            : Colors.black.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.06)
              : Colors.black.withValues(alpha: 0.06),
          width: 1.0,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accentColor.withValues(alpha: 0.15),
            ),
            child: Icon(
              icon,
              size: 16,
              color: accentColor,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      "$number. $title",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.check_circle_rounded,
                      size: 14,
                      color: AppColors.successAccent,
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  desc,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w500,
                    color: subTextColor,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
