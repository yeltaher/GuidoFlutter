import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/database/settings_provider.dart';

/// Schermata Onboarding di Raido con la Runa Raido (ᚱ):
/// 5 schede interattive skippabili in estetica Japandi.
class WolfOnboardingView extends ConsumerStatefulWidget {
  const WolfOnboardingView({super.key});

  static const String prefKey = 'has_seen_wolf_onboarding';

  @override
  ConsumerState<WolfOnboardingView> createState() => _WolfOnboardingViewState();
}

class _WolfOnboardingViewState extends ConsumerState<WolfOnboardingView> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;
  static const int _pageCount = 5;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _completeOnboarding() async {
    HapticFeedback.mediumImpact();
    final prefs = ref.read(sharedPrefsProvider);
    if (prefs != null) {
      await prefs.setBool(WolfOnboardingView.prefKey, true);
    }
    if (!mounted) return;
    final isOnboarded = prefs?.getBool("IsOnboarded") ?? false;
    if (isOnboarded) {
      context.go('/home');
    } else {
      context.go('/onboarding');
    }
  }

  void _nextPage() {
    if (_currentIndex < _pageCount - 1) {
      HapticFeedback.selectionClick();
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
      );
    } else {
      _completeOnboarding();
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

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // Sfondo Japandi a gradiente dinamico
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: AppColors.getGradientByTime(isDark),
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),

          // Luce soffusa ambientale
          Positioned(
            top: 60,
            left: -40,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accentColor.withValues(alpha: isDark ? 0.09 : 0.14),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
                child: const SizedBox.shrink(),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // Barra superiore con logo Runa Raido e pulsante "Salta"
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24.0,
                    vertical: 12.0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Image.asset(
                            'assets/images/logo_transparent.png',
                            height: 28,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            "Raido",
                            style: GoogleFonts.playfairDisplay(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: textColor,
                            ),
                          ),
                        ],
                      ),
                      Semantics(
                        button: true,
                        label: isIt ? "Salta introduzione" : "Skip introduction",
                        child: TextButton(
                          onPressed: _completeOnboarding,
                          style: TextButton.styleFrom(
                            foregroundColor: subTextColor,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          child: Text(
                            isIt ? "Salta" : "Skip",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: subTextColor,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // PageView con le 5 schede della Runa Raido
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    onPageChanged: (index) {
                      setState(() {
                        _currentIndex = index;
                      });
                    },
                    physics: const BouncingScrollPhysics(),
                    children: [
                      // Scheda 1: Benvenuto
                      _buildPageCard(
                        stage: RaidoRuneStage.welcome,
                        badge: isIt ? "BENVENUTO" : "WELCOME",
                        title: isIt ? "Ciao! Sono Raido" : "Hi! I am Raido",
                        subtitle: isIt
                            ? "La tua guida verso equilibrio, presenza e quiete interiore."
                            : "Your mindful companion on the journey to inner calm and balance.",
                        isDark: isDark,
                        accentColor: AppColors.goldAccent,
                        textColor: textColor,
                        subTextColor: subTextColor,
                      ),
                      // Scheda 2: Esperienze VR
                      _buildPageCard(
                        stage: RaidoRuneStage.vrHeadset,
                        badge: isIt ? "IMMERSIONE TOTALE" : "FULL IMMERSION",
                        title: isIt
                            ? "Esperienze VR negli Elementi"
                            : "VR in the Elements",
                        subtitle: isIt
                            ? "Vivi meditazioni e respirazioni tridimensionali a 360° attraverso Acqua, Fuoco, Terra e Aria."
                            : "Experience 360° immersive journeys through Water, Fire, Earth, and Air.",
                        isDark: isDark,
                        accentColor: const Color(0xFF38BDF8),
                        textColor: textColor,
                        subTextColor: subTextColor,
                      ),
                      // Scheda 3: Respirazione Consapevole
                      _buildPageCard(
                        stage: RaidoRuneStage.breathing,
                        badge: isIt ? "RITMO NATURALE" : "NATURAL RHYTHM",
                        title: isIt
                            ? "Respirazione Consapevole"
                            : "Mindful Breathing",
                        subtitle: isIt
                            ? "Lasciati guidare dal battito delle onde e dal soffio del vento per allentare lo stress in pochi minuti."
                            : "Follow the gentle flow of breath to melt stress and restore clarity in minutes.",
                        isDark: isDark,
                        accentColor: AppColors.sageAccent,
                        textColor: textColor,
                        subTextColor: subTextColor,
                      ),
                      // Scheda 4: Diario Emotivo
                      _buildPageCard(
                        stage: RaidoRuneStage.journal,
                        badge: isIt ? "CONSAPEVOLEZZA" : "AWARENESS",
                        title: isIt
                            ? "Diario Emotivo Zen"
                            : "Zen Emotional Journal",
                        subtitle: isIt
                            ? "Ascolta il tuo cuore: annota il tuo stato d'animo e custodisci le tue riflessioni giorno dopo giorno."
                            : "Listen to your heart: record your mood and reflect on your daily emotional landscape.",
                        isDark: isDark,
                        accentColor: AppColors.goldAccent,
                        textColor: textColor,
                        subTextColor: subTextColor,
                      ),
                      // Scheda 5: Pronto per iniziare?
                      _buildPageCard(
                        stage: RaidoRuneStage.ready,
                        badge: isIt ? "INIZIAMO" : "LET'S BEGIN",
                        title: isIt
                            ? "Pronto per iniziare?"
                            : "Ready to start?",
                        subtitle: isIt
                            ? "Mettiti comodo, indossa il visore o usa semplicemente lo smartphone. Il tuo viaggio comincia ora."
                            : "Make yourself comfortable, put on your headset or use your phone. Your journey begins now.",
                        isDark: isDark,
                        accentColor: AppColors.successAccent,
                        textColor: textColor,
                        subTextColor: subTextColor,
                      ),
                    ],
                  ),
                ),

                // Indicatori a puntini e Pulsante Azione
                Padding(
                  padding: const EdgeInsets.fromLTRB(24.0, 16.0, 24.0, 28.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: List.generate(_pageCount, (index) {
                          final isActive = index == _currentIndex;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            margin: const EdgeInsets.only(right: 8),
                            width: isActive ? 24 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: isActive
                                  ? accentColor
                                  : (isDark
                                      ? Colors.white.withValues(alpha: 0.2)
                                      : Colors.black.withValues(alpha: 0.15)),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          );
                        }),
                      ),

                      Semantics(
                        button: true,
                        label: _currentIndex == _pageCount - 1
                            ? (isIt ? "Inizia esperienza" : "Start experience")
                            : (isIt ? "Scheda successiva" : "Next slide"),
                        child: GestureDetector(
                          onTap: _nextPage,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 26,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: _currentIndex == _pageCount - 1
                                  ? AppColors.successAccent
                                  : accentColor,
                              borderRadius: BorderRadius.circular(26),
                              boxShadow: [
                                BoxShadow(
                                  color: (_currentIndex == _pageCount - 1
                                          ? AppColors.successAccent
                                          : accentColor)
                                      .withValues(alpha: isDark ? 0.35 : 0.25),
                                  blurRadius: 14,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _currentIndex == _pageCount - 1
                                      ? (isIt ? "Inizia" : "Start")
                                      : (isIt ? "Avanti" : "Next"),
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Icon(
                                  _currentIndex == _pageCount - 1
                                      ? Icons.check_circle_outline_rounded
                                      : Icons.arrow_forward_rounded,
                                  size: 18,
                                  color: Colors.white,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPageCard({
    required RaidoRuneStage stage,
    required String badge,
    required String title,
    required String subtitle,
    required bool isDark,
    required Color accentColor,
    required Color textColor,
    required Color subTextColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
      child: Center(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              RaidoRuneWidget(
                stage: stage,
                accentColor: accentColor,
                isDark: isDark,
              ),
              const SizedBox(height: 24),

              // Badge Categoria
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: isDark ? 0.15 : 0.12),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: accentColor.withValues(alpha: 0.3),
                    width: 1.0,
                  ),
                ),
                child: Text(
                  badge,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: accentColor,
                    letterSpacing: 1.0,
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // Titolo Card
              Text(
                title,
                textAlign: TextAlign.center,
                style: GoogleFonts.playfairDisplay(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: textColor,
                  letterSpacing: -0.4,
                ),
              ),

              const SizedBox(height: 10),

              // Sottotitolo descrittivo
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: subTextColor,
                    height: 1.45,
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

/// Fasi dell'onboarding associate alla Runa Raido (ᚱ).
enum RaidoRuneStage {
  welcome,
  vrHeadset,
  breathing,
  journal,
  ready,
}

/// Rappresentazione elegante Japandi della Runa Raido (`ᚱ`) con halo dorato
/// e animazione zen fluttuante.
class RaidoRuneWidget extends StatelessWidget {
  final RaidoRuneStage stage;
  final Color accentColor;
  final bool isDark;

  const RaidoRuneWidget({
    super.key,
    required this.stage,
    required this.accentColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final haloColor = AppColors.goldAccent;
    return SizedBox(
      width: 240,
      height: 240,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Bagliore dorato radiale zen
          Container(
            width: 230,
            height: 230,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  haloColor.withValues(alpha: isDark ? 0.24 : 0.28),
                  accentColor.withValues(alpha: isDark ? 0.10 : 0.14),
                  accentColor.withValues(alpha: 0.0),
                ],
                stops: const [0.0, 0.55, 1.0],
              ),
            ),
          )
              .animate(
                onPlay: (controller) => controller.repeat(reverse: true),
              )
              .scale(
                begin: const Offset(0.92, 0.92),
                end: const Offset(1.08, 1.08),
                duration: 3200.ms,
                curve: Curves.easeInOutSine,
              ),

          // Cerchio sacro esterno sottile
          Container(
            width: 176,
            height: 176,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: haloColor.withValues(alpha: isDark ? 0.42 : 0.50),
                width: 1.4,
              ),
              boxShadow: [
                BoxShadow(
                  color: haloColor.withValues(alpha: isDark ? 0.22 : 0.18),
                  blurRadius: 28,
                  spreadRadius: 2,
                ),
              ],
            ),
          ),

          // Anello interno con bordo dorato sottile (#D4A359) e logo ufficiale centrato
          Container(
            width: 164,
            height: 164,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isDark
                  ? const Color(0xFF101522).withValues(alpha: 0.78)
                  : Colors.white.withValues(alpha: 0.85),
              border: Border.all(
                color: const Color(0xFFD4A359).withValues(alpha: 0.72),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFD4A359).withValues(alpha: isDark ? 0.16 : 0.12),
                  blurRadius: 16,
                  spreadRadius: 1,
                ),
              ],
            ),
            padding: const EdgeInsets.all(14),
            child: ClipOval(
              child: Image.asset(
                'assets/images/logo_transparent.png',
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => Center(
                  child: Text(
                    'ᚱ',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 72,
                      fontWeight: FontWeight.w800,
                      color: haloColor,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    )
        .animate(
          onPlay: (controller) => controller.repeat(reverse: true),
        )
        .moveY(
          begin: -5,
          end: 5,
          duration: 2400.ms,
          curve: Curves.easeInOutSine,
        );
  }
}
