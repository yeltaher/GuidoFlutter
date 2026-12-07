import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/database/settings_provider.dart';
import '../../vr_experiences/vr_experiences_feature.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'session_launch_helper.dart';

import 'experience_content_helper.dart';
import '../../vr_safety/presentation/vr_headset_tutorial_dialog.dart';

class ExplanationScreen extends ConsumerStatefulWidget {
  final String title;
  final String voicePath;
  final String ambientPath;
  final String? breathingAudioPath;
  final String? sceneName;
  final double durationSeconds;

  const ExplanationScreen({
    super.key,
    required this.title,
    required this.voicePath,
    required this.ambientPath,
    this.breathingAudioPath,
    this.sceneName,
    this.durationSeconds = 300.0,
  });

  @override
  ConsumerState<ExplanationScreen> createState() => _ExplanationScreenState();
}

class _ExplanationScreenState extends ConsumerState<ExplanationScreen> {
  @override
  void initState() {
    super.initState();
    try {
      WakelockPlus.enable();
    } catch (_) {}
  }

  @override
  void dispose() {
    try {
      WakelockPlus.disable();
    } catch (_) {}
    super.dispose();
  }

  void _launchExperience({required bool isVr}) {
    ref.read(settingsProvider.notifier).toggleVrMode(isVr);

    // Forza orientamento orizzontale e fullscreen immersivo immediato
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    final vrMatch = VrExperienceType.fromSceneOrTitle(
          sceneName: widget.sceneName,
          title: widget.title,
        ) ??
        VrExperienceType.fromSessionId(widget.sceneName) ??
        VrExperienceType.fromSessionId(widget.title);

    final settings = ref.read(settingsProvider);

    final targetExperience = vrMatch ?? VrExperienceType.meditazioneGeneraleAcqua;
    context.pushReplacement(
      '/vr-experience',
      extra: {
        'experienceId': targetExperience.id,
        'isVrMode': isVr,
        'autoStart': true,
        'voiceSex': settings.voiceSex,
      },
    );
  }

  void _onProceed() {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      barrierDismissible: true,
      builder: (context) => SessionLaunchDialog(
        title: widget.title,
        voicePath: widget.voicePath,
        ambientPath: widget.ambientPath,
        breathingAudioPath: widget.breathingAudioPath,
        sceneName: widget.sceneName,
        durationSeconds: widget.durationSeconds,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final isDark = settings.isDarkTheme;
    final isIt = settings.language == 0;

    final accentColor = AppColors.getActiveAccentColor(isDark);

    final content = ExperienceContentHelper.getContent(
      title: widget.title,
      sceneName: widget.sceneName,
      isBreathingOverride: widget.breathingAudioPath != null ? true : null,
      isItalian: isIt,
    );

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            tooltip: isIt
                ? "Guida Visore & Tutorial Video"
                : "Headset Guide & Video Tutorial",
            icon: Icon(
              Icons.smart_display_rounded,
              color: accentColor,
              size: 24,
            ),
            onPressed: () => showVrHeadsetTutorialDialog(context),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Immagine di sfondo specifica dell'esperienza dai DOCX
          Image.asset(
            content.imageAssetPath,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(
              color: const Color(0xFF0F1115),
            ),
          ),

          // 2. Overlay leggero Japandi: lascia l'immagine luminosa e ben visibile
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF0A0A0C).withValues(alpha: 0.32),
                  const Color(0xFF0A0A0C).withValues(alpha: 0.45),
                  const Color(0xFF0A0A0C).withValues(alpha: 0.65),
                ],
                stops: const [0.0, 0.45, 1.0],
              ),
            ),
          ),

          // 3. Contenuto in SafeArea
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Badge differenziato: VR solo per respirazione, Meditazione senza VR
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                      decoration: BoxDecoration(
                        color: content.isBreathing
                            ? accentColor.withValues(alpha: 0.22)
                            : Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: content.isBreathing
                              ? accentColor.withValues(alpha: 0.55)
                              : Colors.white.withValues(alpha: 0.25),
                          width: 1.0,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            content.isBreathing ? Icons.view_in_ar_rounded : Icons.self_improvement_rounded,
                            size: 15,
                            color: content.isBreathing ? accentColor : Colors.white.withValues(alpha: 0.90),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            content.isBreathing
                                ? (isIt ? "RESPIRAZIONE VR" : "VR BREATHING")
                                : (isIt ? "MEDITAZIONE" : "MEDITATION"),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.0,
                              color: content.isBreathing ? accentColor : Colors.white.withValues(alpha: 0.92),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Titolo
                  Text(
                    content.title.toUpperCase(),
                    textAlign: TextAlign.center,
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: accentColor,
                      letterSpacing: 1.4,
                      shadows: [
                        Shadow(
                          color: Colors.black.withValues(alpha: 0.6),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),

                  // Sottotitolo tecnica
                  Text(
                    content.technique,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.1,
                      color: Colors.white.withValues(alpha: 0.75),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Contenuto scrollabile con ShaderMask per sfumatura in alto/basso anti-clipping
                  Expanded(
                    child: ShaderMask(
                      shaderCallback: (Rect bounds) {
                        return const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black,
                            Colors.black,
                            Colors.transparent,
                          ],
                          stops: [0.0, 0.08, 0.92, 1.0],
                        ).createShader(bounds);
                      },
                      blendMode: BlendMode.dstIn,
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.only(top: 8.0, bottom: 10.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Descrizione introduttiva in glass card traslucida
                            ClipRRect(
                              borderRadius: BorderRadius.circular(20.0),
                              child: BackdropFilter(
                                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                                child: Container(
                                  padding: const EdgeInsets.all(18.0),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF0F131A).withValues(alpha: 0.56),
                                    borderRadius: BorderRadius.circular(20.0),
                                    border: Border.all(
                                      color: Colors.white.withValues(alpha: 0.16),
                                      width: 1.0,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.22),
                                        blurRadius: 12,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Text(
                                    content.description,
                                    textAlign: TextAlign.left,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14.5,
                                      height: 1.6,
                                      fontWeight: FontWeight.w400,
                                      color: const Color(0xFFF8FAFC),
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            // Procedimento (solo per le respirazioni)
                            if (content.procedure != null) ...[
                              const SizedBox(height: 14),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(20.0),
                                child: BackdropFilter(
                                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                                  child: Container(
                                    padding: const EdgeInsets.all(18.0),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF0F131A).withValues(alpha: 0.56),
                                      borderRadius: BorderRadius.circular(20.0),
                                      border: Border.all(
                                        color: accentColor.withValues(alpha: 0.45),
                                        width: 1.0,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(alpha: 0.22),
                                          blurRadius: 10,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.format_list_bulleted_rounded,
                                              size: 18,
                                              color: accentColor,
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              isIt ? "PROCEDIMENTO" : "INSTRUCTIONS",
                                              style: GoogleFonts.plusJakartaSans(
                                                fontSize: 12.0,
                                                fontWeight: FontWeight.w800,
                                                letterSpacing: 1.1,
                                                color: accentColor,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 10),
                                        Text(
                                          content.procedure!,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 13.5,
                                            height: 1.55,
                                            fontWeight: FontWeight.w500,
                                            color: const Color(0xFFF8FAFC),
                                          ),
                                        ),
                                        if (content.postureImageAssetPath != null) ...[
                                          const SizedBox(height: 14),
                                          Container(
                                            decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(16.0),
                                              border: Border.all(
                                                color: accentColor.withValues(alpha: 0.35),
                                                width: 1.0,
                                              ),
                                            ),
                                            child: ClipRRect(
                                              borderRadius: BorderRadius.circular(15.0),
                                              child: AspectRatio(
                                                aspectRatio: 16 / 10,
                                                child: Image.asset(
                                                  content.postureImageAssetPath!,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (context, error, stackTrace) =>
                                                      Container(
                                                    color: Colors.black26,
                                                    alignment: Alignment.center,
                                                    child: Icon(
                                                      Icons.self_improvement_rounded,
                                                      color: accentColor.withValues(alpha: 0.7),
                                                      size: 36,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Selettore Voce Guida (Femminile / Maschile)
                  Column(
                    children: [
                      Text(
                        isIt ? 'VOCE GUIDA' : 'GUIDE VOICE',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                          color: Colors.white.withValues(alpha: 0.78),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.18),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildVoiceOption(
                              label: isIt ? 'Femminile' : 'Female',
                              isSelected: settings.voiceSex == 1,
                              accentColor: accentColor,
                              textColor: Colors.white,
                              onTap: () {
                                ref.read(settingsProvider.notifier).changeVoiceSex(1);
                                HapticFeedback.selectionClick();
                              },
                            ),
                            const SizedBox(width: 4),
                            _buildVoiceOption(
                              label: isIt ? 'Maschile' : 'Male',
                              isSelected: settings.voiceSex == 0,
                              accentColor: accentColor,
                              textColor: Colors.white,
                              onTap: () {
                                ref.read(settingsProvider.notifier).changeVoiceSex(0);
                                HapticFeedback.selectionClick();
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),

                  // Card Guida Visore & Tutorial Video In-App
                  GestureDetector(
                    onTap: () => showVrHeadsetTutorialDialog(context),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F131A).withValues(alpha: 0.54),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: accentColor.withValues(alpha: 0.55),
                          width: 1.0,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(7),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: accentColor.withValues(alpha: 0.22),
                            ),
                            child: Icon(
                              Icons.play_circle_fill_rounded,
                              color: accentColor,
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isIt
                                      ? "Guida Visore & Tutorial Video"
                                      : "Watch VR Instructions (EN / IT)",
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                Text(
                                  isIt
                                      ? "Player YouTube in-app (IT / EN) e 4 consigli di sicurezza"
                                      : "In-app YouTube player & 4 safety tips",
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white.withValues(alpha: 0.75),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          _buildTutorialLangChip(
                            label: 'IT',
                            selected: isIt,
                            accentColor: accentColor,
                            onTap: () => showVrHeadsetTutorialDialog(
                              context,
                              initialIsItalian: true,
                            ),
                          ),
                          const SizedBox(width: 6),
                          _buildTutorialLangChip(
                            label: 'EN',
                            selected: !isIt,
                            accentColor: accentColor,
                            onTap: () => showVrHeadsetTutorialDialog(
                              context,
                              initialIsItalian: false,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Quick Launch: Avvio Immersivo Diretto & Avvio Visore
                  ElevatedButton.icon(
                    onPressed: () => _launchExperience(isVr: false),
                    icon: const Icon(Icons.stay_current_landscape_rounded, size: 20),
                    label: Text(
                      isIt ? 'AVVIA ESPERIENZA IMMERSIVA' : 'LAUNCH IMMERSIVE EXPERIENCE',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      elevation: 3,
                    ),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () => _launchExperience(isVr: true),
                    icon: Icon(
                      Icons.view_in_ar_rounded,
                      size: 20,
                      color: accentColor,
                    ),
                    label: Text(
                      isIt ? 'AVVIA IN VISORE VR' : 'LAUNCH IN VR HEADSET',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.0,
                        color: Colors.white,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color: accentColor.withValues(alpha: 0.75),
                        width: 1.5,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Center(
                    child: TextButton(
                      onPressed: _onProceed,
                      child: Text(
                        isIt ? 'Opzioni avanzate' : 'Advanced options',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.white.withValues(alpha: 0.55),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTutorialLangChip({
    required String label,
    required bool selected,
    required Color accentColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: selected
              ? accentColor.withValues(alpha: 0.25)
              : Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected
                ? accentColor
                : Colors.white.withValues(alpha: 0.24),
            width: 1.0,
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
            color: selected ? accentColor : Colors.white.withValues(alpha: 0.85),
          ),
        ),
      ),
    );
  }

  Widget _buildVoiceOption({
    required String label,
    required bool isSelected,
    required Color accentColor,
    required Color textColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? accentColor : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: accentColor.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? Colors.white : textColor.withValues(alpha: 0.7),
          ),
        ),
      ),
    );
  }
}
