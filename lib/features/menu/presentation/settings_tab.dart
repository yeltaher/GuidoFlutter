import 'package:go_router/go_router.dart';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/database/settings_provider.dart';
import '../../../core/session/zen_session_dto.dart';
import '../../meditation/meditation_feature.dart';

class SettingsTab extends ConsumerStatefulWidget {
  const SettingsTab({super.key});

  @override
  ConsumerState<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends ConsumerState<SettingsTab> {
  final String _websiteUrl = "https://codepulse.it";

  Future<void> _openUrl() async {
    final url = Uri.parse(_websiteUrl);
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final settingsNotifier = ref.read(settingsProvider.notifier);

    final isDark = settings.isDarkTheme;
    final textColor = AppColors.getTextColor(isDark);
    final accentColor = AppColors.getActiveAccentColor(isDark);
    final subColor = AppColors.getSubTextColor(isDark);

    return Material(
      color: Colors.transparent,
      child: Container(
        color: Colors.transparent,
        child: Stack(
          children: [
            SafeArea(
              left: false,
              right: false,
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),

                  // Header Serif (Fisso)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Text(
                      "IMPOSTAZIONI ZEN",
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 32.0,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(
                        24.0,
                        0.0,
                        24.0,
                        110.0,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Settings Control Panel (Claymorphic)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(24),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(20),
                                decoration: AppColors.japandiCardDecoration(
                                  isDark,
                                  borderRadius: 24,
                                  opacity: 0.35,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // 1. VOLUME MUSICA (SLIDER)
                                    _buildVolumeSlider(
                                      title: "VOLUME MUSICA",
                                      value: settings.musicVolume,
                                      onChanged: (val) => settingsNotifier
                                          .changeMusicVolume(val),
                                      isDark: isDark,
                                      accentColor: accentColor,
                                      subTextColor: subColor,
                                    ),
                                    const SizedBox(height: 20),

                                    // 2. VOLUME EFFETTI (SLIDER)
                                    _buildVolumeSlider(
                                      title: "VOLUME EFFETTI",
                                      value: settings.effectsVolume,
                                      onChanged: (val) => settingsNotifier
                                          .changeEffectsVolume(val),
                                      isDark: isDark,
                                      accentColor: accentColor,
                                      subTextColor: subColor,
                                    ),
                                    const SizedBox(height: 20),

                                    // 3. VOLUME VOCE (SLIDER + MUTE)
                                    _buildVoiceVolumeSlider(
                                      title: "VOLUME VOCE GUIDA",
                                      value: settings.voiceVolume,
                                      isMuted: settings.isVoiceMuted,
                                      onChanged: (val) => settingsNotifier
                                          .changeVoiceVolume(val),
                                      onMuteToggle: () =>
                                          settingsNotifier.toggleVoiceMute(
                                            !settings.isVoiceMuted,
                                          ),
                                      isDark: isDark,
                                      accentColor: accentColor,
                                      subTextColor: subColor,
                                    ),

                                    Divider(
                                      height: 36,
                                      color: isDark
                                          ? Colors.white10
                                          : Colors.black12,
                                    ),

                                    // 4. VOCE GUIDA (GENDER TOGGLE)
                                    _buildToggleSetting(
                                      title: "GENERE VOCE GUIDA",
                                      option1: "MASCHILE",
                                      option2: "FEMMINILE",
                                      isOption1Selected: settings.voiceSex == 0,
                                      onOption1Tap: () =>
                                          settingsNotifier.changeVoiceSex(0),
                                      onOption2Tap: () =>
                                          settingsNotifier.changeVoiceSex(1),
                                      isDark: isDark,
                                    ),
                                    const SizedBox(height: 20),

                                    // 4b. LINGUA APPLICAZIONE (ITALIANO / ENGLISH)
                                    _buildToggleSetting(
                                      title: settings.language == 0
                                          ? "LINGUA APPLICAZIONE"
                                          : "APP LANGUAGE",
                                      option1: "ITALIANO",
                                      option2: "ENGLISH",
                                      isOption1Selected: settings.language == 0,
                                      onOption1Tap: () {
                                        settingsNotifier.changeLanguage(0);
                                        HapticFeedback.selectionClick();
                                      },
                                      onOption2Tap: () {
                                        settingsNotifier.changeLanguage(1);
                                        HapticFeedback.selectionClick();
                                      },
                                      isDark: isDark,
                                    ),
                                    const SizedBox(height: 20),

                                    // 5. TEMA APPLICAZIONE (THEME TOGGLE)
                                    _buildToggleSetting(
                                      title: "TEMA GIORNO / NOTTE",
                                      option1: "GIORNO",
                                      option2: "NOTTE",
                                      isOption1Selected: !settings.isDarkTheme,
                                      onOption1Tap: () => settingsNotifier
                                          .toggleDarkTheme(false),
                                      onOption2Tap: () => settingsNotifier
                                          .toggleDarkTheme(true),
                                      isDark: isDark,
                                    ),
                                    const SizedBox(height: 20),

                                    // 6. PROFILO GRAFICO 3D / VR
                                    _buildQualityPresetSetting(
                                      isDark: isDark,
                                      accentColor: accentColor,
                                      subTextColor: subColor,
                                      textColor: textColor,
                                      selectedPreset: settings.qualityPreset,
                                      isItalian: settings.language == 0,
                                      onPresetChanged: (preset) {
                                         settingsNotifier.changeQualityPreset(
                                           preset,
                                         );
                                       },
                                    ),

                                    Divider(
                                      height: 36,
                                      color: isDark
                                          ? Colors.white10
                                          : Colors.black12,
                                    ),

                                    // 7. CALIBRAZIONE GIROSCOPIO VR
                                    _buildCalibrationSetting(
                                      isDark: isDark,
                                      accentColor: accentColor,
                                      subTextColor: subColor,
                                      isCalibrated: settings.vrCalibrated,
                                      onCalibrateTap: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                const VrCalibrationScreen(
                                                  isFromSettings: true,
                                                ),
                                          ),
                                        );
                                      },
                                    ),

                                    Divider(
                                      height: 36,
                                      color: isDark
                                          ? Colors.white10
                                          : Colors.black12,
                                    ),

                                    // 7b. TUTORIAL SICUREZZA VR
                                    _buildVrSafetySetting(
                                      isDark: isDark,
                                      accentColor: accentColor,
                                      subTextColor: subColor,
                                      isItalian: settings.language == 0,
                                      onTutorialTap: () => _showVrSafetyDialog(
                                        context: context,
                                        isDark: isDark,
                                        isItalian: settings.language == 0,
                                        accentColor: accentColor,
                                        textColor: textColor,
                                      ),
                                    ),

                                    Divider(
                                      height: 36,
                                      color: isDark
                                          ? Colors.white10
                                          : Colors.black12,
                                    ),

                                    // 8. SIMULATORE PACCHETTO PREMIUM (TEST/DEV)
                                    _buildPremiumSimulatorSetting(
                                      isDark: isDark,
                                      accentColor: accentColor,
                                      subTextColor: subColor,
                                      textColor: textColor,
                                      isUnlocked: settings.isUnlocked,
                                      onToggle: (val) {
                                        settingsNotifier.togglePremiumSimulation(val);
                                        HapticFeedback.mediumImpact();
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ).animate().fadeIn(duration: 400.ms),

                          const SizedBox(height: 28),

                          // Website & exit buttons
                          _buildFooterButtons(
                            context,
                            settings.isUnlocked,
                            isDark,
                          ),
                          const SizedBox(height: 30),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Costruisce una riga per la regolazione del volume tramite Slider
  Widget _buildVolumeSlider({
    required String title,
    required int value,
    required Function(int) onChanged,
    required bool isDark,
    required Color accentColor,
    required Color subTextColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: subTextColor,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 4),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: accentColor,
            inactiveTrackColor: isDark
                ? Colors.white.withValues(alpha: 0.08)
                : Colors.black.withValues(alpha: 0.08),
            thumbColor: accentColor,
            overlayColor: accentColor.withValues(alpha: 0.12),
            valueIndicatorColor: accentColor,
            trackHeight: 4.0,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8.0),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 16.0),
          ),
          child: Slider(
            value: value.toDouble(),
            min: 0.0,
            max: 3.0,
            divisions: 3,
            onChanged: (val) => onChanged(val.round()),
          ),
        ),
      ],
    );
  }

  /// Costruisce lo Slider specifico per la voce con l'icona mute sul lato
  Widget _buildVoiceVolumeSlider({
    required String title,
    required int value,
    required bool isMuted,
    required Function(int) onChanged,
    required VoidCallback onMuteToggle,
    required bool isDark,
    required Color accentColor,
    required Color subTextColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: subTextColor,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Semantics(
              button: true,
              label: "Interactive element",
              child: GestureDetector(
                onTap: onMuteToggle,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isMuted
                        ? AppColors.dangerAccent.withValues(alpha: 0.12)
                        : accentColor.withValues(alpha: 0.06),
                  ),
                  child: Icon(
                    isMuted
                        ? Icons.volume_off_rounded
                        : Icons.volume_up_rounded,
                    color: isMuted ? AppColors.dangerAccent : accentColor,
                    size: 20,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: isMuted
                      ? subTextColor.withValues(alpha: 0.3)
                      : accentColor,
                  inactiveTrackColor: isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : Colors.black.withValues(alpha: 0.08),
                  thumbColor: isMuted
                      ? subTextColor.withValues(alpha: 0.5)
                      : accentColor,
                  overlayColor: accentColor.withValues(alpha: 0.12),
                  valueIndicatorColor: accentColor,
                  trackHeight: 4.0,
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 8.0,
                  ),
                  overlayShape: const RoundSliderOverlayShape(
                    overlayRadius: 16.0,
                  ),
                ),
                child: Slider(
                  value: value.toDouble(),
                  min: 0.0,
                  max: 3.0,
                  divisions: 3,
                  onChanged: isMuted ? null : (val) => onChanged(val.round()),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Costruisce una riga per le impostazioni booleane
  Widget _buildToggleSetting({
    required String title,
    required String option1,
    required String option2,
    required bool isOption1Selected,
    required VoidCallback onOption1Tap,
    required VoidCallback onOption2Tap,
    required bool isDark,
  }) {
    final subTextColor = AppColors.getSubTextColor(isDark);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: subTextColor,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _buildToggleButton(
                option1,
                isOption1Selected,
                onOption1Tap,
                isDark,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildToggleButton(
                option2,
                !isOption1Selected,
                onOption2Tap,
                isDark,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildToggleButton(
    String label,
    bool isActive,
    VoidCallback onTap,
    bool isDark,
  ) {
    final accentColor = AppColors.getActiveAccentColor(isDark);
    return Semantics(
      button: true,
      label: "Interactive element",
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isActive
                ? accentColor
                : (isDark
                      ? Colors.white.withValues(alpha: 0.04)
                      : Colors.black.withValues(alpha: 0.04)),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isActive
                  ? accentColor
                  : (isDark ? Colors.white12 : Colors.black12),
              width: 1.0,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: isActive
                    ? (isDark ? Colors.black : Colors.white)
                    : AppColors.getSubTextColor(isDark),
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQualityPresetSetting({
    required bool isDark,
    required Color accentColor,
    required Color subTextColor,
    required Color textColor,
    required QualityPreset selectedPreset,
    required Function(QualityPreset) onPresetChanged,
    required bool isItalian,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              isItalian ? "PROFILO GRAFICO 3D / VR" : "3D / VR GRAPHICS PROFILE",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: subTextColor,
                letterSpacing: 1.0,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                selectedPreset == QualityPreset.highFidelity
                    ? "URP 60 FPS"
                    : "ECO BATTERY",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  color: accentColor,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildPresetCard(
                title: isItalian ? "ALTA FEDELTÀ" : "HIGH FIDELITY",
                desc: isItalian
                    ? "PBR • Ombre • 60 FPS"
                    : "PBR • Shadows • 60 FPS",
                icon: Icons.auto_awesome_rounded,
                isSelected: selectedPreset == QualityPreset.highFidelity,
                onTap: () => onPresetChanged(QualityPreset.highFidelity),
                isDark: isDark,
                accentColor: accentColor,
                textColor: textColor,
                subTextColor: subTextColor,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildPresetCard(
                title: isItalian ? "ECO SAVER" : "ECO SAVER",
                desc: isItalian ? "Batteria • Termiche" : "Battery • Thermals",
                icon: Icons.eco_rounded,
                isSelected: selectedPreset == QualityPreset.balancedEco,
                onTap: () => onPresetChanged(QualityPreset.balancedEco),
                isDark: isDark,
                accentColor: accentColor,
                textColor: textColor,
                subTextColor: subTextColor,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPresetCard({
    required String title,
    required String desc,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
    required bool isDark,
    required Color accentColor,
    required Color textColor,
    required Color subTextColor,
  }) {
    return Semantics(
      button: true,
      label: "Interactive element",
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
          decoration: BoxDecoration(
            color: isSelected
                ? accentColor.withValues(alpha: isDark ? 0.16 : 0.12)
                : (isDark
                      ? Colors.white.withValues(alpha: 0.03)
                      : Colors.black.withValues(alpha: 0.03)),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                  ? accentColor
                  : (isDark ? Colors.white12 : Colors.black12),
              width: isSelected ? 1.5 : 1.0,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(
                    icon,
                    size: 20,
                    color: isSelected ? accentColor : subTextColor,
                  ),
                  if (isSelected)
                    Icon(
                      Icons.check_circle_rounded,
                      size: 16,
                      color: accentColor,
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: isSelected ? textColor : subTextColor,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                desc,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10.0,
                  fontWeight: FontWeight.w500,
                  color: isSelected
                      ? subTextColor
                      : subTextColor.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCalibrationSetting({
    required bool isDark,
    required Color accentColor,
    required Color subTextColor,
    required bool isCalibrated,
    required VoidCallback onCalibrateTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "CALIBRAZIONE GIROSCOPIO VR",
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: subTextColor,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withValues(alpha: 0.03)
                : Colors.black.withValues(alpha: 0.03),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? Colors.white12 : Colors.black12,
              width: 1.0,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    isCalibrated
                        ? Icons.check_circle_rounded
                        : Icons.warning_rounded,
                    color: isCalibrated
                        ? AppColors.successAccent
                        : Colors.amber,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    isCalibrated ? "Calibrato ✓" : "Non calibrato ✗",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: isCalibrated
                          ? AppColors.successAccent
                          : Colors.amber,
                    ),
                  ),
                ],
              ),
              Semantics(
                button: true,
                label: "Interactive element",
                child: GestureDetector(
                  onTap: onCalibrateTap,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      "CALIBRA",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.0,
                        fontWeight: FontWeight.w800,
                        color: accentColor,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPremiumSimulatorSetting({
    required bool isDark,
    required Color accentColor,
    required Color subTextColor,
    required Color textColor,
    required bool isUnlocked,
    required ValueChanged<bool> onToggle,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: isUnlocked
            ? AppColors.goldAccent.withValues(alpha: 0.08)
            : (isDark
                ? Colors.white.withValues(alpha: 0.03)
                : Colors.black.withValues(alpha: 0.03)),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isUnlocked
              ? AppColors.goldAccent.withValues(alpha: 0.35)
              : (isDark ? Colors.white12 : Colors.black12),
          width: 1.0,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Icon(
                  Icons.auto_awesome,
                  color: isUnlocked ? AppColors.goldAccent : subTextColor,
                  size: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "SIMULATORE PACCHETTO PREMIUM",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: isUnlocked ? AppColors.goldAccent : textColor,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isUnlocked
                            ? "Tutte le esperienze sbloccate (Test Mode ATTIVO)"
                            : "Esperienze bloccate (Test Mode DISATTIVO)",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w500,
                          color: subTextColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: isUnlocked,
            activeTrackColor: AppColors.goldAccent,
            onChanged: onToggle,
          ),
        ],
      ),
    );
  }

  Widget _buildFooterButtons(
    BuildContext context,
    bool isUnlocked,
    bool isDark,
  ) {
    return Column(
      children: [
        _buildActionBtn(
          label: isUnlocked
              ? "PACCHETTI PREMIUM (ATTIVO)"
              : "PACCHETTI PREMIUM / SBLOCCA",
          onTap: () {
            context.push('/premium');
          },
          isDark: isDark,
          accentColor: AppColors.goldAccent,
          isFilled: true,
        ),
        const SizedBox(height: 12),
        _buildActionBtn(
          label: "VISITA SITO WEB",
          onTap: _openUrl,
          isDark: isDark,
          accentColor: AppColors.getSubTextColor(isDark).withValues(alpha: 0.5),
          isFilled: false,
        ),
        const SizedBox(height: 12),
        _buildActionBtn(
          label: "LOGOUT",
          onTap: () {
            if (context.mounted) {
              context.go('/login');
            }
          },
          isDark: isDark,
          accentColor: AppColors.dangerAccent,
          isFilled: false,
        ),
      ],
    );
  }

  Widget _buildActionBtn({
    required String label,
    required VoidCallback onTap,
    required bool isDark,
    required Color accentColor,
    bool isFilled = false,
  }) {
    return Semantics(
      button: true,
      label: "Interactive element",
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            color: isFilled
                ? accentColor
                : (isDark
                      ? Colors.white.withValues(alpha: 0.04)
                      : Colors.black.withValues(alpha: 0.04)),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isFilled
                  ? accentColor
                  : accentColor.withValues(alpha: 0.5),
              width: 1.0,
            ),
          ),
          child: Center(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: isFilled
                    ? (isDark ? Colors.black : Colors.white)
                    : accentColor,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVrSafetySetting({
    required bool isDark,
    required Color accentColor,
    required Color subTextColor,
    required bool isItalian,
    required VoidCallback onTutorialTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isItalian ? "TUTORIAL SICUREZZA VR" : "VR SAFETY TUTORIAL",
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: subTextColor,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withValues(alpha: 0.03)
                : Colors.black.withValues(alpha: 0.03),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? Colors.white12 : Colors.black12,
              width: 1.0,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.health_and_safety_rounded,
                    color: accentColor,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    isItalian ? "Linee guida visore" : "Headset guidelines",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                ],
              ),
              Semantics(
                button: true,
                label: "Guarda tutorial sicurezza VR",
                child: GestureDetector(
                  onTap: onTutorialTap,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: accentColor.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Text(
                      isItalian ? "Guida" : "Guide",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        color: accentColor,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showVrSafetyDialog({
    required BuildContext context,
    required bool isDark,
    required bool isItalian,
    required Color accentColor,
    required Color textColor,
  }) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? AppColors.darkCard : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            Icon(Icons.health_and_safety_rounded, color: accentColor, size: 26),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                isItalian ? "Sicurezza e Visore VR" : "VR Safety & Headset Guide",
                style: GoogleFonts.playfairDisplay(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildSafetyTip(
                icon: Icons.chair_rounded,
                title: isItalian ? "1. Posizione sicura" : "1. Safe posture",
                desc: isItalian
                    ? "Pratica sempre da seduto o sdraiato in un ambiente privo di ostacoli."
                    : "Always practice seated or lying down in an obstacle-free space.",
                isDark: isDark,
                accentColor: accentColor,
              ),
              const SizedBox(height: 12),
              _buildSafetyTip(
                icon: Icons.visibility_rounded,
                title: isItalian ? "2. Regolazione lenti" : "2. Lens alignment",
                desc: isItalian
                    ? "Regola la distanza interpupillare del visore Cardboard per evitare affaticamento visivo."
                    : "Adjust interpupillary distance for a sharp, relaxed stereoscopic view.",
                isDark: isDark,
                accentColor: accentColor,
              ),
              const SizedBox(height: 12),
              _buildSafetyTip(
                icon: Icons.pause_circle_outline_rounded,
                title: isItalian ? "3. Ascolta il tuo corpo" : "3. Listen to your body",
                desc: isItalian
                    ? "Se avverti vertigini o disorientamento, rimuovi il visore e respira a occhi aperti."
                    : "If dizziness or disorientation occurs, remove the headset immediately.",
                isDark: isDark,
                accentColor: accentColor,
              ),
              const SizedBox(height: 12),
              _buildSafetyTip(
                icon: Icons.timer_outlined,
                title: isItalian ? "4. Durata consigliata" : "4. Recommended duration",
                desc: isItalian
                    ? "Inizia con sessioni da 5-10 minuti prima di affrontare meditazioni prolungate."
                    : "Start with 5-10 minute sessions before progressing to longer journeys.",
                isDark: isDark,
                accentColor: accentColor,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              const youtubeSafetyUrl = "https://www.youtube.com/results?search_query=google+cardboard+vr+safety+guide";
              final uri = Uri.parse(youtubeSafetyUrl);
              try {
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              } catch (_) {}
            },
            child: Text(
              isItalian ? "Video Tutorial (YouTube)" : "Video Tutorial (YouTube)",
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w700,
                color: accentColor,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: accentColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: Text(
              isItalian ? "Ho capito" : "Got it",
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSafetyTip({
    required IconData icon,
    required String title,
    required String desc,
    required bool isDark,
    required Color accentColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: accentColor),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                desc,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11.5,
                  color: isDark ? Colors.white70 : Colors.black54,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
