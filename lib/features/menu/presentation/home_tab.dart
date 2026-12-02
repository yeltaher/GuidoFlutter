import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/database/settings_provider.dart';
import '../../../core/session/zen_session_dto.dart';
import '../../../core/session/experience_duration_helper.dart';
import '../../../core/services/daily_quotes_service.dart';
import '../../meditation/meditation_feature.dart';
import '../../vr_experiences/domain/vr_experience_type.dart';
import '../../vr_safety/vr_safety_feature.dart';
import '../../premium/premium_feature.dart';

class HomeTab extends ConsumerWidget {
  final bool isActive;
  const HomeTab({super.key, this.isActive = true});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final isDark = settings.isDarkTheme;
    final isIt = settings.language == 0;
    final accentColor = AppColors.getActiveAccentColor(isDark);
    final textColor = AppColors.getTextColor(isDark);
    final subTextColor = AppColors.getSubTextColor(isDark);
    final dailyQuote = ref.watch(dailyQuoteProvider);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: AppColors.getGradientByTime(isDark),
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: SafeArea(
        left: false,
        right: false,
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),

              // 1. BRAND HEADER IN SERIF PLAYFAIR DISPLAY
              Row(
                    children: [
                      Image.asset(
                        'assets/images/logo_transparent.png',
                        height: 34,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "Raido",
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 34,
                          fontWeight: FontWeight.w700,
                          color: textColor,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  )
                  .animate(target: isActive ? 1.0 : 0.0)
                  .fadeIn(duration: 500.ms)
                  .slideY(begin: -0.05, end: 0),

              const SizedBox(height: 18),

              // 2. WELCOME HERO SECTION
              Text(
                    isIt
                        ? "Benvenuto in Raido.\nRespira e inizia il tuo viaggio."
                        : "Welcome to Raido.\nBreathe and begin your journey.",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 21,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                      height: 1.35,
                      letterSpacing: -0.4,
                    ),
                  )
                  .animate(target: isActive ? 1.0 : 0.0)
                  .fadeIn(delay: 150.ms, duration: 500.ms),

              const SizedBox(height: 8),

              Text(
                    isIt
                        ? "Focus di oggi: Presenza"
                        : "Today's Focus: Presence",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: subTextColor,
                      letterSpacing: 0.1,
                    ),
                  )
                  .animate(target: isActive ? 1.0 : 0.0)
                  .fadeIn(delay: 200.ms, duration: 500.ms),

              const SizedBox(height: 18),

              // PROMINENT CARD "IL RESPIRO DI OGGI"
              _buildDailyQuoteCard(
                quote: dailyQuote,
                isIt: isIt,
                isDark: isDark,
                accentColor: accentColor,
                textColor: textColor,
                subTextColor: subTextColor,
              )
                  .animate(target: isActive ? 1.0 : 0.0)
                  .fadeIn(delay: 250.ms, duration: 500.ms),

              const SizedBox(height: 24),

              // I 4 PERCORSI NATURALI
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      settings.language == 0
                          ? "I 4 Percorsi Naturali"
                          : "4 Natural Paths",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        color: textColor,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: settings.language == 0
                        ? "Sicurezza VR"
                        : "VR Safety",
                    icon: Icon(
                      Icons.health_and_safety_outlined,
                      color: accentColor,
                      size: 22,
                    ),
                    onPressed: () => showVrSafetyDialog(context),
                  ),
                ],
              )
                  .animate(target: isActive ? 1.0 : 0.0)
                  .fadeIn(delay: 300.ms, duration: 500.ms),

              const SizedBox(height: 12),

              _buildNaturalPathsGrid(
                context: context,
                ref: ref,
                settings: settings,
                isDark: isDark,
                textColor: textColor,
                subTextColor: subTextColor,
              )
                  .animate(target: isActive ? 1.0 : 0.0)
                  .fadeIn(delay: 350.ms, duration: 500.ms),

              const SizedBox(height: 26),

              // 3. FEATURED MEDITATION TITLE
              Text(
                    isIt ? "Meditazioni consigliate" : "Recommended Meditations",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: textColor,
                      letterSpacing: 0.1,
                    ),
                  )
                  .animate(target: isActive ? 1.0 : 0.0)
                  .fadeIn(delay: 350.ms, duration: 500.ms),

              const SizedBox(height: 12),

              // 4. LARGE FEATURED CARD WITH SAGE HAND-DRAWN CONTOUR WAVES
              Semantics(
                    button: true,
                    label: "Interactive element",
                    child: GestureDetector(
                      onTap: () {
                        launchZenSession(
                          context: context,
                          ref: ref,
                          title: isIt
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
                      child: Container(
                        width: double.infinity,
                        constraints: const BoxConstraints(minHeight: 146),
                        decoration: AppColors.japandiCardDecoration(
                          isDark,
                          borderRadius: 24.0,
                          opacity: 0.65,
                        ),
                        child: Stack(
                          children: [
                            // Onde vettoriali disegnate a mano libera (Contour Waves) sulla destra della card
                            Positioned(
                              right: 0,
                              top: 0,
                              bottom: 0,
                              width: 170,
                              child: ClipRRect(
                                borderRadius: const BorderRadius.only(
                                    topRight: Radius.circular(24.0),
                                    bottomRight: Radius.circular(24.0),
                                ),
                                child: CustomPaint(
                                  painter: SageWavePainter(isDark: isDark),
                                ),
                              ),
                            ),

                            // Testo della card
                            Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        isIt
                                            ? "Meditazione del Mattino"
                                            : "Morning Meditation",
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w800,
                                          color: textColor,
                                        ),
                                      ),
                                      const SizedBox(height: 1),
                                      Text(
                                        ExperienceDurationHelper.formatMinutes(
                                          VrExperienceType
                                              .meditazioneMattinoAcqua,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: subTextColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        isIt
                                            ? "Inizia la giornata con calma"
                                            : "Start your day calmly",
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 19,
                                          fontWeight: FontWeight.w700,
                                          color: textColor,
                                          letterSpacing: -0.4,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        isIt ? "Sabbia" : "Sand",
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: subTextColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                  .animate(target: isActive ? 1.0 : 0.0)
                  .fadeIn(delay: 450.ms, duration: 600.ms)
                  .scale(
                    begin: const Offset(0.97, 0.97),
                    end: const Offset(1, 1),
                    curve: Curves.easeOutCubic,
                  ),

              const SizedBox(height: 26),

              // 5. GRID DISCOVER & MINDFULNESS ROW (2 COLUMN LAYOUT)
              Row(
                children: [
                  Expanded(
                    child: _buildGridCard(
                      context: context,
                      title: isIt ? "Scopri" : "Discover",
                      activity: "Focus",
                      time: ExperienceDurationHelper.formatMinutes(
                        VrExperienceType.meditazioneGeneraleAcqua,
                      ),
                      desc: isIt
                          ? "Inizia il tuo cammino montano"
                          : "Begin your mountain path",
                      icon: Icons.landscape_outlined,
                      isDark: isDark,
                      accentColor: accentColor,
                      textColor: textColor,
                      subTextColor: subTextColor,
                      onTap: () {
                        launchZenSession(
                          context: context,
                          ref: ref,
                          title: isIt
                              ? "Meditazione Generale"
                              : "General Meditation",
                          voicePath: isIt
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
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildGridCard(
                      context: context,
                      title: isIt ? "Consapevolezza" : "Mindfulness",
                      activity: isIt ? "Riposo" : "Rest",
                      time: ExperienceDurationHelper.formatMinutes(
                        VrExperienceType.meditazionePomeriggioAcqua,
                      ),
                      desc: isIt
                          ? "Respira nel momento presente"
                          : "Breathe in the present moment",
                      icon: Icons.nature_people_outlined,
                      isDark: isDark,
                      accentColor: accentColor,
                      textColor: textColor,
                      subTextColor: subTextColor,
                      onTap: () {
                        launchZenSession(
                          context: context,
                          ref: ref,
                          title: isIt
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
                  ),
                ],
              ).animate(target: isActive ? 1.0 : 0.0).fadeIn(delay: 550.ms, duration: 600.ms),

              const SizedBox(height: 28),

              // 6. QUICK LIST SELECTIONS
              _buildListRow(
                "Calm Mind",
                ExperienceDurationHelper.formatMinutes(
                  VrExperienceType.meditazioneGeneraleAcqua,
                ),
                isDark,
                textColor,
                subTextColor,
              ),
              _buildListRow(
                "Stress Release",
                ExperienceDurationHelper.formatMinutes(
                  VrExperienceType.meditazionePomeriggioAcqua,
                ),
                isDark,
                textColor,
                subTextColor,
              ),
              _buildListRow(
                "Deep Sleep",
                ExperienceDurationHelper.formatMinutes(
                  VrExperienceType.meditazioneSeraAcqua,
                ),
                isDark,
                textColor,
                subTextColor,
              ),
              _buildListRow(
                "Present Awareness",
                ExperienceDurationHelper.formatMinutes(
                  VrExperienceType.meditazioneMattinoAcqua,
                ),
                isDark,
                textColor,
                subTextColor,
              ),

              const SizedBox(height: 28),

              // 7. BEGIN YOUR SESSION PILL BUTTON WITH OUTLINE PLAY ICON
              Semantics(
                    button: true,
                    label: "Interactive element",
                    child: GestureDetector(
                      onTap: () {
                        launchZenSession(
                          context: context,
                          ref: ref,
                          title: settings.language == 0
                              ? "Present Awareness"
                              : "Present Awareness",
                          voicePath:
                              'assets/audio/real/Meditazioni/Acqua/Meditazione-della-Sera.m4a',
                          ambientPath:
                              'assets/audio/real/Meditazioni/Acqua/Musica Percorso Acqua - Meditazione SERA.m4a',
                          sceneName: ZenScenes.generalMeditation,
                          durationSeconds: 900.0,
                        );
                      },
                      child: Container(
                        width: double.infinity,
                        height: 64,
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF282E37).withValues(alpha: 0.85)
                              : const Color(0xFFF0EBE0).withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(32),
                          border: Border.all(
                            color: isDark
                                ? accentColor.withValues(alpha: 0.08)
                                : accentColor.withValues(alpha: 0.12),
                            width: 1.0,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(
                                alpha: isDark ? 0.15 : 0.02,
                              ),
                              blurRadius: 16,
                              spreadRadius: -2,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const SizedBox(
                                width: 24,
                              ), // Spacer per centrare il testo
                              Expanded(
                                child: Text(
                                  isIt ? "Inizia Sessione" : "Begin Session",
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 16.5,
                                    fontWeight: FontWeight.w700,
                                    color: textColor,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                              ),
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: textColor.withValues(alpha: 0.9),
                                    width: 1.5,
                                  ),
                                ),
                                child: Icon(
                                  Icons.play_arrow_outlined,
                                  size: 20,
                                  color: textColor.withValues(alpha: 0.95),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  )
                  .animate(target: isActive ? 1.0 : 0.0)
                  .fadeIn(delay: 750.ms, duration: 600.ms),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  /// Disegna una scheda Discover/Mindfulness a doppia riga
  Widget _buildGridCard({
    required BuildContext context,
    required String title,
    required String activity,
    required String time,
    required String desc,
    required IconData icon,
    required bool isDark,
    required Color accentColor,
    required Color textColor,
    required Color subTextColor,
    required VoidCallback onTap,
  }) {
    return Semantics(
      button: true,
      label: "Interactive element",
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 140),
          decoration: AppColors.japandiCardDecoration(
            isDark,
            borderRadius: 24.0,
            opacity: 0.65,
          ),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: subTextColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    icon,
                    size: 22,
                    color: accentColor.withValues(alpha: 0.7),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Expanded(
                        child: Text(
                          activity,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: textColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        time,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: subTextColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    desc,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: subTextColor.withValues(alpha: 0.85),
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Riga delle meditazioni veloci sotto la griglia
  Widget _buildListRow(
    String name,
    String time,
    bool isDark,
    Color textColor,
    Color subTextColor,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                time,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: subTextColor.withValues(alpha: 0.9),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            height: 1.0,
            color: isDark
                ? Colors.white.withValues(alpha: 0.04)
                : Colors.black.withValues(alpha: 0.04),
          ),
        ],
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
              Expanded(
                child: Text(
                  quote.subtitle ?? (isIt ? "IL RESPIRO DI OGGI" : "TODAY'S BREATH"),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: accentColor,
                    letterSpacing: 1.2,
                  ),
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
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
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

  Widget _buildNaturalPathsGrid({
    required BuildContext context,
    required WidgetRef ref,
    required dynamic settings,
    required bool isDark,
    required Color textColor,
    required Color subTextColor,
  }) {
    final isIt = settings.language == 0;
    final bool isUnlocked = settings.isUnlocked;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildPathOverviewCard(
                title: isIt ? "Percorso Acqua" : "Water Path",
                subtitle: isIt ? "Calma & Fluidità" : "Calm & Flow",
                icon: Icons.water_drop_rounded,
                iconColor: const Color(0xFF38BDF8),
                badgeText: isIt ? "Respiro FREE" : "Breath FREE",
                isDark: isDark,
                textColor: textColor,
                subTextColor: subTextColor,
                onTap: () {
                  launchZenSession(
                    context: context,
                    ref: ref,
                    title: isIt ? "Respirazione Acqua" : "Water Breath",
                    breathingAudioPath:
                        'assets/audio/real/Respirazioni/Acqua/Respirazione acqua.m4a',
                    sceneName: ZenScenes.waterBreathing,
                    durationSeconds: ExperienceDurationHelper.durationSecondsFor(
                      VrExperienceType.respirazioneAcqua,
                      voiceSex: settings.voiceSex as int,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildPathOverviewCard(
                title: isIt ? "Percorso Fuoco" : "Fire Path",
                subtitle: isIt ? "Energia & Vitalità" : "Energy & Vitality",
                icon: Icons.local_fire_department_rounded,
                iconColor: const Color(0xFFF97316),
                badgeText: "PREMIUM",
                isDark: isDark,
                textColor: textColor,
                subTextColor: subTextColor,
                onTap: () {
                  if (isUnlocked) {
                    launchZenSession(
                      context: context,
                      ref: ref,
                      title: isIt ? "Respirazione Fuoco" : "Fire Breath",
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
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const PremiumPaywallView(),
                      ),
                    );
                  }
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildPathOverviewCard(
                title: isIt ? "Percorso Terra" : "Earth Path",
                subtitle: isIt ? "Radicamento & Stabilità" : "Grounding & Stability",
                icon: Icons.landscape_rounded,
                iconColor: const Color(0xFF84CC16),
                badgeText: "PREMIUM",
                isDark: isDark,
                textColor: textColor,
                subTextColor: subTextColor,
                onTap: () {
                  if (isUnlocked) {
                    launchZenSession(
                      context: context,
                      ref: ref,
                      title: isIt ? "Respirazione Terra" : "Earth Breath",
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
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const PremiumPaywallView(),
                      ),
                    );
                  }
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildPathOverviewCard(
                title: isIt ? "Percorso Aria" : "Air Path",
                subtitle: isIt ? "Leggerezza & Espansione" : "Lightness & Expansion",
                icon: Icons.air_rounded,
                iconColor: const Color(0xFF06B6D4),
                badgeText: isIt ? "Respiro FREE" : "Breath FREE",
                isDark: isDark,
                textColor: textColor,
                subTextColor: subTextColor,
                onTap: () {
                  launchZenSession(
                    context: context,
                    ref: ref,
                    title: isIt ? "Respirazione Aria" : "Air Breath",
                    breathingAudioPath:
                        'assets/audio/real/Respirazioni/Aria/Respirazione aria.m4a',
                    sceneName: ZenScenes.airBreathing,
                    durationSeconds: ExperienceDurationHelper.durationSecondsFor(
                      VrExperienceType.respirazioneAria,
                    ),
                    isPremium: false,
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPathOverviewCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required String badgeText,
    required bool isDark,
    required Color textColor,
    required Color subTextColor,
    required VoidCallback onTap,
  }) {
    final isFree = badgeText.contains("FREE");
    return Semantics(
      button: true,
      label: title,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: AppColors.japandiCardDecoration(
            isDark,
            borderRadius: 22.0,
            opacity: 0.65,
          ),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Stylized icon above the text
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: iconColor.withValues(alpha: isDark ? 0.12 : 0.16),
                ),
                child: Icon(icon, color: iconColor, size: 24),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: textColor,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color: subTextColor,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: isFree
                      ? AppColors.successAccent.withValues(alpha: 0.14)
                      : AppColors.goldAccent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  badgeText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    color: isFree ? AppColors.successAccent : AppColors.goldAccent,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// CustomPainter per disegnare le onde di contorno salvia a mano libera, come da mockup
class SageWavePainter extends CustomPainter {
  final bool isDark;

  SageWavePainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final waveColor = isDark
        ? AppColors.goldAccent.withValues(alpha: 0.18)
        : AppColors.sageAccent.withValues(alpha: 0.24);

    final paint = Paint()
      ..color = waveColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..strokeCap = StrokeCap.round;

    final path1 = Path();
    path1.moveTo(0, size.height * 0.15);
    path1.cubicTo(
      size.width * 0.25,
      size.height * 0.05,
      size.width * 0.6,
      size.height * 0.45,
      size.width * 1.0,
      size.height * 0.42,
    );
    canvas.drawPath(path1, paint);

    final path2 = Path();
    path2.moveTo(0, size.height * 0.23);
    path2.cubicTo(
      size.width * 0.25,
      size.height * 0.13,
      size.width * 0.65,
      size.height * 0.53,
      size.width * 1.0,
      size.height * 0.5,
    );
    canvas.drawPath(path2, paint);

    final path3 = Path();
    path3.moveTo(0, size.height * 0.31);
    path3.cubicTo(
      size.width * 0.25,
      size.height * 0.21,
      size.width * 0.7,
      size.height * 0.61,
      size.width * 1.0,
      size.height * 0.58,
    );
    canvas.drawPath(path3, paint);

    final path4 = Path();
    path4.moveTo(0, size.height * 0.39);
    path4.cubicTo(
      size.width * 0.25,
      size.height * 0.29,
      size.width * 0.75,
      size.height * 0.69,
      size.width * 1.0,
      size.height * 0.66,
    );
    canvas.drawPath(path4, paint);

    final path5 = Path();
    path5.moveTo(0, size.height * 0.47);
    path5.cubicTo(
      size.width * 0.25,
      size.height * 0.37,
      size.width * 0.8,
      size.height * 0.77,
      size.width * 1.0,
      size.height * 0.74,
    );
    canvas.drawPath(path5, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
