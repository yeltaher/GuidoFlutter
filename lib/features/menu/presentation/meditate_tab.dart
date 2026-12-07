import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/database/settings_provider.dart';
import '../../../core/session/zen_session_dto.dart';
import '../../../core/session/experience_duration_helper.dart';
import '../../../core/services/daily_quotes_service.dart';
import '../../meditation/meditation_feature.dart';
import '../../vr_experiences/domain/vr_experience_type.dart';
import '../../vr_safety/presentation/vr_headset_tutorial_dialog.dart';
import 'widgets/coming_soon_dialog.dart';

class MeditateTab extends ConsumerStatefulWidget {
  const MeditateTab({super.key});

  @override
  ConsumerState<MeditateTab> createState() => _MeditateTabState();
}

class _MeditateTabState extends ConsumerState<MeditateTab> {
  int _selectedCategory = 0; // 0 = All, 1 = Meditations, 2 = Breathings

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final isDark = settings.isDarkTheme;
    final accentColor = AppColors.getActiveAccentColor(isDark);
    final textColor = AppColors.getTextColor(isDark);
    final subTextColor = AppColors.getSubTextColor(isDark);
    final dailyQuote = ref.watch(dailyQuoteProvider);

    return Container(
      color: Colors
          .transparent, // Rende il tab al 100% trasparente per mostrare lo sfondo globale fluttuante
      child: SafeArea(
        left: false,
        right: false,
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Serif
            Padding(
              padding: const EdgeInsets.only(
                left: 24.0,
                right: 24.0,
                top: 20.0,
                bottom: 10.0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    settings.language == 0 ? "Percorsi Zen" : "Zen Paths",
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      color: textColor,
                      letterSpacing: -0.5,
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: "Pacchetti Premium",
                    child: GestureDetector(
                      onTap: () => context.push('/premium'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.goldAccent.withValues(
                            alpha: isDark ? 0.2 : 0.12,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.goldAccent.withValues(alpha: 0.4),
                            width: 1.0,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.workspace_premium_rounded,
                              size: 16,
                              color: AppColors.goldAccent,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              settings.isUnlocked ? "PREMIUM ✓" : "PREMIUM",
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: AppColors.goldAccent,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Orizzontale Category Pill Selector (All, Meditate, Breathe)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 8.0,
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildCategoryPill("ALL", 0, isDark, accentColor),
                    const SizedBox(width: 8),
                    _buildCategoryPill(
                      settings.language == 0 ? "MEDITAZIONI" : "MEDITATIONS",
                      1,
                      isDark,
                      accentColor,
                    ),
                    const SizedBox(width: 8),
                    _buildCategoryPill(
                      settings.language == 0 ? "RESPIRAZIONI" : "BREATHINGS",
                      2,
                      isDark,
                      accentColor,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Lista scorrevole dei percorsi
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  24.0,
                  8.0,
                  24.0,
                  100.0,
                ), // Spazio extra in basso per consentire al contenuto di scorrere completamente sopra la barra fluttuante
                children: [
                  // PROMINENT CARD "IL RESPIRO DI OGGI"
                  _buildDailyQuoteCard(
                    quote: dailyQuote,
                    isIt: settings.language == 0,
                    isDark: isDark,
                    accentColor: accentColor,
                    textColor: textColor,
                    subTextColor: subTextColor,
                  ),
                  const SizedBox(height: 12),

                  // ACCESSO RAPIDO GUIDA & TUTORIAL VR
                  Semantics(
                    button: true,
                    label: settings.language == 0
                        ? "Guida & Tutorial VR"
                        : "VR Guide & Tutorial",
                    child: GestureDetector(
                      onTap: () => showVrHeadsetTutorialDialog(context),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: AppColors.japandiCardDecoration(
                          isDark,
                          borderRadius: 18.0,
                          opacity: 0.58,
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(7),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: accentColor.withValues(
                                  alpha: isDark ? 0.16 : 0.2,
                                ),
                              ),
                              child: Icon(
                                Icons.smart_display_rounded,
                                color: accentColor,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    settings.language == 0
                                        ? "Guida & Tutorial VR"
                                        : "VR Guide & Tutorial",
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                      color: textColor,
                                    ),
                                  ),
                                  Text(
                                    settings.language == 0
                                        ? "Video istruzioni (IT / EN) e 4 consigli"
                                        : "Watch VR Instructions (EN / IT) • 4 tips",
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w500,
                                      color: subTextColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            GestureDetector(
                              onTap: () => showVrHeadsetTutorialDialog(
                                context,
                                initialIsItalian: true,
                              ),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: settings.language == 0
                                      ? accentColor.withValues(alpha: 0.22)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: accentColor.withValues(alpha: 0.45),
                                  ),
                                ),
                                child: Text(
                                  'IT',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                    color: accentColor,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            GestureDetector(
                              onTap: () => showVrHeadsetTutorialDialog(
                                context,
                                initialIsItalian: false,
                              ),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: settings.language != 0
                                      ? accentColor.withValues(alpha: 0.22)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: accentColor.withValues(alpha: 0.45),
                                  ),
                                ),
                                child: Text(
                                  'EN',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                    color: accentColor,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  if (_selectedCategory == 0 || _selectedCategory == 1) ...[
                    _buildSectionHeader(
                      settings.language == 0
                          ? "Meditazioni Guidate"
                          : "Guided Meditations",
                      isDark,
                    ),
                    _buildPathCard(
                      context: context,
                      title: settings.language == 0
                          ? "Meditazione Generale (Gratis)"
                          : "General Meditation (Free)",
                      desc: settings.language == 0
                          ? "Pura consapevolezza e rilassamento panoramico nello spazio zen."
                          : "Pure awareness and panoramic relaxation in the zen space.",
                      duration: ExperienceDurationHelper.formatMinutes(
                        VrExperienceType.meditazioneGeneraleAcqua,
                        uppercase: true,
                      ),
                      isPremium: false,
                      isLocked: false,
                      pathIcon: Icons.spa_rounded,
                      pathIconColor: AppColors.sageAccent,
                      isDark: isDark,
                      accentColor: accentColor,
                      textColor: textColor,
                      subTextColor: subTextColor,
                      onTap: () {
                        launchZenSession(
                          context: context,
                          ref: ref,
                          title: settings.language == 0
                              ? "Meditazione Generale"
                              : "General Meditation",
                          voicePath: settings.language == 0
                              ? 'assets/audio/voci/it/meditazione_percorso_acqua_procedimento_it.m4a'
                              : 'assets/audio/voci/en/meditazione_generale.m4a',
                          ambientPath: 'assets/audio/ambient/musica_eterea.m4a',
                          sceneName: ZenScenes.generalMeditation,
                          durationSeconds:
                              ExperienceDurationHelper.durationSecondsFor(
                            VrExperienceType.meditazioneGeneraleAcqua,
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildPathCard(
                      context: context,
                      title: settings.language == 0
                          ? "Percorso Acqua (Mattina)"
                          : "Water Path (Morning)",
                      desc: settings.language == 0
                          ? "Una meditazione fluida per ritrovare calma e centratura nel presente."
                          : "A flowing meditation to recover calm and presence in the moment.",
                      duration: ExperienceDurationHelper.formatMinutes(
                        VrExperienceType.meditazioneMattinoAcqua,
                        uppercase: true,
                      ),
                      isPremium: false,
                      isLocked: false,
                      pathIcon: Icons.water_drop_rounded,
                      pathIconColor: const Color(0xFF38BDF8),
                      isDark: isDark,
                      accentColor: accentColor,
                      textColor: textColor,
                      subTextColor: subTextColor,
                      onTap: () {
                        launchZenSession(
                          context: context,
                          ref: ref,
                          title: settings.language == 0
                              ? "Meditazione del Mattino"
                              : "Morning Meditation",
                          voicePath:
                              'assets/audio/real/Meditazioni/Acqua/Meditazione del Mattino_Procedimento.m4a',
                          ambientPath:
                              'assets/audio/real/Meditazioni/Acqua/Musica Percorso Acqua - Meditazione MATTINO.m4a',
                          sceneName: ZenScenes.waterMeditationMorning,
                          durationSeconds:
                              ExperienceDurationHelper.durationSecondsFor(
                            VrExperienceType.meditazioneMattinoAcqua,
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildPathCard(
                      context: context,
                      title: settings.language == 0
                          ? "Percorso Acqua (Pomeriggio)"
                          : "Water Path (Afternoon)",
                      desc: settings.language == 0
                          ? "Lascia scorrere i pensieri per rigenerarti a metà giornata."
                          : "Let your thoughts flow to recharge mid-day.",
                      duration: ExperienceDurationHelper.formatMinutes(
                        VrExperienceType.meditazionePomeriggioAcqua,
                        uppercase: true,
                      ),
                      isPremium: false,
                      isLocked: false,
                      pathIcon: Icons.water_drop_rounded,
                      pathIconColor: const Color(0xFF38BDF8),
                      isDark: isDark,
                      accentColor: accentColor,
                      textColor: textColor,
                      subTextColor: subTextColor,
                      onTap: () {
                        launchZenSession(
                          context: context,
                          ref: ref,
                          title: settings.language == 0
                              ? "Percorso Acqua (Pomeriggio)"
                              : "Water Path (Afternoon)",
                          voicePath:
                              'assets/audio/real/Meditazioni/Acqua/Meditazione-del-Pomeriggio.m4a',
                          ambientPath:
                              'assets/audio/real/Meditazioni/Acqua/Musica Percorso Acqua - Meditazione POMERIGGIO.m4a',
                          sceneName: ZenScenes.waterMeditationAfternoon,
                          durationSeconds:
                              ExperienceDurationHelper.durationSecondsFor(
                            VrExperienceType.meditazionePomeriggioAcqua,
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildPathCard(
                      context: context,
                      title: settings.language == 0
                          ? "Percorso Acqua (Sera)"
                          : "Water Path (Evening)",
                      desc: settings.language == 0
                          ? "Rilassa la mente per prepararti a un riposo profondo."
                          : "Relax your mind to prepare for deep rest.",
                      duration: ExperienceDurationHelper.formatMinutes(
                        VrExperienceType.meditazioneSeraAcqua,
                        uppercase: true,
                      ),
                      isPremium: false,
                      isLocked: false,
                      pathIcon: Icons.water_drop_rounded,
                      pathIconColor: const Color(0xFF38BDF8),
                      isDark: isDark,
                      accentColor: accentColor,
                      textColor: textColor,
                      subTextColor: subTextColor,
                      onTap: () {
                        launchZenSession(
                          context: context,
                          ref: ref,
                          title: settings.language == 0
                              ? "Percorso Acqua (Sera)"
                              : "Water Path (Evening)",
                          voicePath:
                              'assets/audio/real/Meditazioni/Acqua/Meditazione-della-Sera.m4a',
                          ambientPath:
                              'assets/audio/real/Meditazioni/Acqua/Musica Percorso Acqua - Meditazione SERA.m4a',
                          sceneName: ZenScenes.waterMeditationEvening,
                          durationSeconds: 1500.0,
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildPathCard(
                      context: context,
                      title: settings.language == 0
                          ? "Percorso Aria (Meditazione)"
                          : "Air Path (Meditation)",
                      desc: settings.language == 0
                          ? "Eleva la mente con la leggerezza dell'aria e l'espansione del sé."
                          : "Elevate your mind with the lightness of air and expansion of self.",
                      duration: "15 MIN",
                      isPremium: true,
                      isLocked: false,
                      isComingSoon: true,
                      comingSoonElement:
                          settings.language == 0 ? "Aria" : "Air",
                      comingSoonMonth:
                          settings.language == 0 ? "Marzo" : "March",
                      comingSoonBadge: settings.language == 0
                          ? "PROSSIMA USCITA: MARZO"
                          : "COMING SOON: MARCH",
                      pathIcon: Icons.air_rounded,
                      pathIconColor: const Color(0xFF06B6D4),
                      isDark: isDark,
                      accentColor: accentColor,
                      textColor: textColor,
                      subTextColor: subTextColor,
                      onTap: () {},
                    ),
                    const SizedBox(height: 12),
                    _buildPathCard(
                      context: context,
                      title: settings.language == 0
                          ? "Percorso Fuoco (Meditazione)"
                          : "Fire Path (Meditation)",
                      desc: settings.language == 0
                          ? "Riaccendi la vitalità interiore e trasforma le tensioni in energia."
                          : "Rekindle inner vitality and transform tension into energy.",
                      duration: "15 MIN",
                      isPremium: true,
                      isLocked: false,
                      isComingSoon: true,
                      comingSoonElement:
                          settings.language == 0 ? "Fuoco" : "Fire",
                      comingSoonMonth:
                          settings.language == 0 ? "Maggio" : "May",
                      comingSoonBadge: settings.language == 0
                          ? "PROSSIMA USCITA: MAGGIO"
                          : "COMING SOON: MAY",
                      pathIcon: Icons.local_fire_department_rounded,
                      pathIconColor: const Color(0xFFF97316),
                      isDark: isDark,
                      accentColor: accentColor,
                      textColor: textColor,
                      subTextColor: subTextColor,
                      onTap: () {},
                    ),
                    const SizedBox(height: 12),
                    _buildPathCard(
                      context: context,
                      title: settings.language == 0
                          ? "Percorso Terra (Meditazione)"
                          : "Earth Path (Meditation)",
                      desc: settings.language == 0
                          ? "Radicamento profondo e stabilità millenaria per ritrovare il centro."
                          : "Deep grounding and ancient stability to rediscover your center.",
                      duration: "20 MIN",
                      isPremium: true,
                      isLocked: false,
                      isComingSoon: true,
                      comingSoonElement:
                          settings.language == 0 ? "Terra" : "Earth",
                      comingSoonMonth:
                          settings.language == 0 ? "Gennaio" : "January",
                      comingSoonBadge: settings.language == 0
                          ? "PROSSIMA USCITA: GENNAIO"
                          : "COMING SOON: JANUARY",
                      pathIcon: Icons.landscape_rounded,
                      pathIconColor: const Color(0xFF84CC16),
                      isDark: isDark,
                      accentColor: accentColor,
                      textColor: textColor,
                      subTextColor: subTextColor,
                      onTap: () {},
                    ),
                    const SizedBox(height: 20),
                  ],
                  if (_selectedCategory == 0 || _selectedCategory == 2) ...[
                    _buildSectionHeader(
                      settings.language == 0
                          ? "Esercizi di Respirazione"
                          : "Breathing Sessions",
                      isDark,
                    ),
                    _buildPathCard(
                      context: context,
                      title: settings.language == 0
                          ? "Respirazione Acqua (Gratis)"
                          : "Water Breath (Free)",
                      desc: settings.language == 0
                          ? "Respira con il fluire dell'acqua per calmare la mente."
                          : "Breathe with the flow of water to calm your mind.",
                      duration: ExperienceDurationHelper.formatMinutes(
                        VrExperienceType.respirazioneAcqua,
                        voiceSex: settings.voiceSex,
                        uppercase: true,
                      ),
                      isPremium: false,
                      isLocked: false,
                      pathIcon: Icons.water_drop_rounded,
                      pathIconColor: const Color(0xFF38BDF8),
                      isDark: isDark,
                      accentColor: accentColor,
                      textColor: textColor,
                      subTextColor: subTextColor,
                      onTap: () {
                        launchZenSession(
                          context: context,
                          ref: ref,
                          title: settings.language == 0
                              ? "Respirazione Acqua"
                              : "Water Breath",
                          breathingAudioPath:
                              'assets/audio/real/Respirazioni/Acqua/Respirazione acqua.m4a',
                          sceneName: ZenScenes.waterBreathing,
                          durationSeconds:
                              ExperienceDurationHelper.durationSecondsFor(
                            VrExperienceType.respirazioneAcqua,
                            voiceSex: settings.voiceSex,
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildPathCard(
                      context: context,
                      title: settings.language == 0
                          ? "Respirazione Terra (Premium)"
                          : "Earth Breath (Premium)",
                      desc: settings.language == 0
                          ? "Radicati nel presente con una respirazione profonda."
                          : "Ground yourself in the present with deep breathing.",
                      duration: ExperienceDurationHelper.formatMinutes(
                        VrExperienceType.respirazioneTerra,
                        uppercase: true,
                      ),
                      isPremium: true,
                      isLocked: !settings.isUnlocked,
                      pathIcon: Icons.landscape_rounded,
                      pathIconColor: const Color(0xFF84CC16),
                      isDark: isDark,
                      accentColor: accentColor,
                      textColor: textColor,
                      subTextColor: subTextColor,
                      onTap: () {
                        if (settings.isUnlocked) {
                          launchZenSession(
                            context: context,
                            ref: ref,
                            title: settings.language == 0
                                ? "Respirazione Terra"
                                : "Earth Breath",
                            breathingAudioPath:
                                'assets/audio/real/Respirazioni/Terra/Respirazione terra.m4a',
                            sceneName: ZenScenes.earthBreathing,
                            durationSeconds:
                                ExperienceDurationHelper.durationSecondsFor(
                              VrExperienceType.respirazioneTerra,
                            ),
                            isPremium: true,
                          );
                        } else {
                          _showPurchaseDialog(context);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildPathCard(
                      context: context,
                      title: settings.language == 0
                          ? "Respirazione Aria (Gratis)"
                          : "Air Breath (Free)",
                      desc: settings.language == 0
                          ? "Sincronizza il tuo ritmo vitale con il soffio dell'aria."
                          : "Synchronize your vital rhythm with the blowing of the air.",
                      duration: ExperienceDurationHelper.formatMinutes(
                        VrExperienceType.respirazioneAria,
                        uppercase: true,
                      ),
                      isPremium: false,
                      isLocked: false,
                      pathIcon: Icons.air_rounded,
                      pathIconColor: const Color(0xFF06B6D4),
                      isDark: isDark,
                      accentColor: accentColor,
                      textColor: textColor,
                      subTextColor: subTextColor,
                      onTap: () {
                        launchZenSession(
                          context: context,
                          ref: ref,
                          title: settings.language == 0
                              ? "Respirazione Aria"
                              : "Air Breath",
                          breathingAudioPath:
                              'assets/audio/real/Respirazioni/Aria/Respirazione aria.m4a',
                          sceneName: ZenScenes.airBreathing,
                          durationSeconds:
                              ExperienceDurationHelper.durationSecondsFor(
                            VrExperienceType.respirazioneAria,
                          ),
                          isPremium: false,
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildPathCard(
                      context: context,
                      title: settings.language == 0
                          ? "Respirazione Fuoco (Premium)"
                          : "Fire Breath (Premium)",
                      desc: settings.language == 0
                          ? "Accendi la tua energia interiore con la respirazione quadrata."
                          : "Ignite your inner energy with square breathing.",
                      duration: ExperienceDurationHelper.formatMinutes(
                        VrExperienceType.respirazioneFuoco,
                        uppercase: true,
                      ),
                      isPremium: true,
                      isLocked: !settings.isUnlocked,
                      pathIcon: Icons.local_fire_department_rounded,
                      pathIconColor: const Color(0xFFF97316),
                      isDark: isDark,
                      accentColor: accentColor,
                      textColor: textColor,
                      subTextColor: subTextColor,
                      onTap: () {
                        if (settings.isUnlocked) {
                          launchZenSession(
                            context: context,
                            ref: ref,
                            title: settings.language == 0
                                ? "Respirazione Fuoco"
                                : "Fire Breath",
                            breathingAudioPath:
                                'assets/audio/real/Respirazioni/Fuoco/percorso fuoco quadrato Esercizio fix tempo.m4a',
                            sceneName: ZenScenes.fireBreathing,
                            durationSeconds:
                                ExperienceDurationHelper.durationSecondsFor(
                              VrExperienceType.respirazioneFuoco,
                            ),
                            isPremium: true,
                          );
                        } else {
                          _showPurchaseDialog(context);
                        }
                      },
                    ),
                    const SizedBox(height: 30),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryPill(
    String label,
    int index,
    bool isDark,
    Color accentColor,
  ) {
    final isSelected = _selectedCategory == index;
    return Semantics(
      button: true,
      label: "Interactive element",
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedCategory = index;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 7.0),
          decoration: BoxDecoration(
            color: isSelected
                ? accentColor
                : (isDark
                      ? Colors.white.withValues(alpha: 0.04)
                      : Colors.black.withValues(alpha: 0.04)),
            borderRadius: BorderRadius.circular(16.0),
            border: Border.all(
              color: isSelected
                  ? accentColor
                  : (isDark ? Colors.white12 : Colors.black12),
              width: 1.0,
            ),
          ),
          child: Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: isSelected
                  ? (isDark ? Colors.black : Colors.white)
                  : AppColors.getSubTextColor(isDark),
              letterSpacing: 0.5,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0, top: 4.0),
      child: Text(
        title.toUpperCase(),
        style: GoogleFonts.plusJakartaSans(
          fontSize: 12.5,
          fontWeight: FontWeight.w800,
          color: AppColors.getSubTextColor(isDark),
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Widget _buildDailyQuoteCard({
    required DailyQuote quote,
    required bool isIt,
    required bool isDark,
    required Color accentColor,
    required Color textColor,
    required Color subTextColor,
  }) {
    return Container(
      width: double.infinity,
      decoration: AppColors.japandiCardDecoration(
        isDark,
        borderRadius: 24.0,
        opacity: 0.75,
      ),
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: accentColor.withValues(alpha: isDark ? 0.15 : 0.2),
                ),
                child: Icon(Icons.format_quote_rounded, color: accentColor, size: 16),
              ),
              const SizedBox(width: 8),
              Text(
                quote.subtitle ?? (isIt ? "IL RESPIRO DI OGGI" : "TODAY'S BREATH"),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: accentColor,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            "“${quote.text}”",
            style: GoogleFonts.playfairDisplay(
              fontSize: 16.5,
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w600,
              color: textColor,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              "— ${quote.author}",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: subTextColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPathCard({
    required BuildContext context,
    required String title,
    required String desc,
    required String duration,
    required bool isPremium,
    required bool isLocked,
    required bool isDark,
    required Color accentColor,
    required Color textColor,
    required Color subTextColor,
    required VoidCallback onTap,
    IconData? pathIcon,
    Color? pathIconColor,
    bool isComingSoon = false,
    String? comingSoonBadge,
    String? comingSoonMonth,
    String? comingSoonElement,
  }) {
    return Semantics(
      button: true,
      label: title,
      child: GestureDetector(
        onTap: () {
          if (isComingSoon) {
            final isIt = ref.read(settingsProvider).language == 0;
            showComingSoonDialog(
              context,
              element: comingSoonElement ?? title,
              month: comingSoonMonth ?? "2027",
              elementColor: pathIconColor ?? accentColor,
              isDark: isDark,
              isItalian: isIt,
            );
          } else {
            onTap();
          }
        },
        child: Container(
          width: double.infinity,
          decoration: AppColors.japandiCardDecoration(
            isDark,
            borderRadius: 24.0,
            opacity: 0.65,
          ),
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icona stilizzata posizionata SOPRA al testo
              if (pathIcon != null) ...[
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: (pathIconColor ?? accentColor).withValues(alpha: isDark ? 0.12 : 0.16),
                  ),
                  child: Icon(
                    pathIcon,
                    size: 22,
                    color: pathIconColor ?? accentColor,
                  ),
                ),
                const SizedBox(height: 12),
              ],
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        isPremium ? Icons.stars_rounded : Icons.spa_outlined,
                        size: 18,
                        color: isPremium ? AppColors.goldAccent : accentColor,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        duration,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: subTextColor,
                        ),
                      ),
                      if (isComingSoon) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: (pathIconColor ?? accentColor)
                                .withValues(alpha: isDark ? 0.20 : 0.25),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: (pathIconColor ?? accentColor)
                                  .withValues(alpha: 0.5),
                              width: 0.8,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.calendar_today_rounded,
                                size: 9,
                                color: pathIconColor ?? accentColor,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  comingSoonBadge ?? "PROSSIMA USCITA",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.w800,
                                    color: pathIconColor ?? accentColor,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ] else ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: isPremium
                                ? AppColors.goldAccent.withValues(alpha: 0.15)
                                : AppColors.successAccent.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: isPremium
                                  ? AppColors.goldAccent.withValues(alpha: 0.3)
                                  : AppColors.successAccent
                                      .withValues(alpha: 0.3),
                            ),
                          ),
                          child: Text(
                            isPremium
                                ? "PREMIUM"
                                : (ref.read(settingsProvider).language == 0
                                    ? "GRATIS"
                                    : "FREE"),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              color: isPremium
                                  ? AppColors.goldAccent
                                  : AppColors.successAccent,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (isLocked)
                    const Icon(
                      Icons.lock_outline_rounded,
                      size: 18,
                      color: AppColors.goldAccent,
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 18.0,
                  fontWeight: FontWeight.w800,
                  color: textColor,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                desc,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: subTextColor.withValues(alpha: 0.9),
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPurchaseDialog(BuildContext context) {
    context.push('/premium');
  }
}
