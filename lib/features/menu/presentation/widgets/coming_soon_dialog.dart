import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';

/// Mostra un elegante dialog Japandi informativo per i percorsi in arrivo
/// illustrando mese di rilascio, meditazione generale gratuita e percorsi completi.
Future<void> showComingSoonDialog(
  BuildContext context, {
  required String element,
  required String month,
  required Color elementColor,
  required bool isDark,
  required bool isItalian,
}) {
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.6),
    barrierDismissible: true,
    builder: (context) => ComingSoonDialog(
      element: element,
      month: month,
      elementColor: elementColor,
      isDark: isDark,
      isItalian: isItalian,
    ),
  );
}

class ComingSoonDialog extends StatelessWidget {
  final String element;
  final String month;
  final Color elementColor;
  final bool isDark;
  final bool isItalian;

  const ComingSoonDialog({
    super.key,
    required this.element,
    required this.month,
    required this.elementColor,
    required this.isDark,
    required this.isItalian,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = AppColors.getTextColor(isDark);
    final subTextColor = AppColors.getSubTextColor(isDark);

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 440),
          decoration: AppColors.japandiCardDecoration(
            isDark,
            borderRadius: 28.0,
            opacity: 0.96,
          ),
          padding: const EdgeInsets.all(22.0),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
              // Badge roadmap in alto
              Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                  decoration: BoxDecoration(
                    color: elementColor.withValues(alpha: isDark ? 0.16 : 0.20),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: elementColor.withValues(alpha: 0.5),
                      width: 1.0,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.calendar_today_rounded,
                        size: 13,
                        color: elementColor,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        isItalian
                            ? "PROSSIMA USCITA: $month"
                            : "COMING SOON: $month",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: elementColor,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Titolo
              Text(
                isItalian
                    ? "Percorso $element in Arrivo"
                    : "Path of $element Coming Soon",
                textAlign: TextAlign.center,
                style: GoogleFonts.playfairDisplay(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  color: textColor,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 6),

              Text(
                isItalian
                    ? "Stiamo ultimando le registrazioni audio immersive e le scene 3D zen per offrirti un'esperienza trasformativa profonda."
                    : "We are crafting the immersive 360° audio and zen 3D environments for a transformative journey.",
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: subTextColor,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 18),

              // Contenuti previsti
              // 1. Meditazione generale gratuita
              _buildFeatureTile(
                icon: Icons.spa_rounded,
                title: isItalian
                    ? "Meditazione Generale Gratuita"
                    : "Free General Meditation",
                desc: isItalian
                    ? "Accessibile gratuitamente a tutti gli utenti per riconnettersi con l'energia dell'elemento $element."
                    : "Freely accessible to all users to connect with the core essence of $element.",
                accentColor: elementColor,
                textColor: textColor,
                subTextColor: subTextColor,
                isDark: isDark,
              ),
              const SizedBox(height: 10),

              // 2. Percorsi completi in produzione
              _buildFeatureTile(
                icon: Icons.star_rounded,
                title: isItalian
                    ? "Percorsi Completi in Produzione"
                    : "Full Guided Journeys in Production",
                desc: isItalian
                    ? "Tre meditazioni guidate (Mattino, Pomeriggio, Sera) incluse per gli iscritti al pacchetto Premium."
                    : "Three deep guided sessions (Morning, Afternoon, Evening) included with Premium access.",
                accentColor: AppColors.goldAccent,
                textColor: textColor,
                subTextColor: subTextColor,
                isDark: isDark,
              ),
              const SizedBox(height: 10),

              // 3. Respirazione VR già attiva
              _buildFeatureTile(
                icon: Icons.air_rounded,
                title: isItalian
                    ? "Respirazione VR Disponibile"
                    : "VR Breathing Available Now",
                desc: isItalian
                    ? "La sessione di respirazione guidata per $element è già attiva e praticabile subito nel menu."
                    : "The guided breathing session for $element is already active and ready to practice.",
                accentColor: AppColors.successAccent,
                textColor: textColor,
                subTextColor: subTextColor,
                isDark: isDark,
              ),
              const SizedBox(height: 20),

              // Pulsante Chiudi
              Semantics(
                button: true,
                label: isItalian ? "Torna al Giardino" : "Return to Garden",
                child: ElevatedButton(
                  onPressed: () => context.pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: elementColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                  child: Text(
                    isItalian ? "RITORNA AL GIARDINO" : "RETURN TO GARDEN",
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
      ),
    );
  }

  Widget _buildFeatureTile({
    required IconData icon,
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
            child: Icon(icon, size: 16, color: accentColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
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
