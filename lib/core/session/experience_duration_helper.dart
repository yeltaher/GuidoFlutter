import '../../features/vr_experiences/domain/vr_experience_type.dart';

/// Central source of truth for real durations (in seconds and rounded minutes)
/// of all Raido meditation and breathing experiences.
class ExperienceDurationHelper {
  const ExperienceDurationHelper._();

  /// Returns real audio duration in seconds for [type] and [voiceSex]
  /// (`0` = Male, `1` = Female).
  static double durationSecondsFor(
    VrExperienceType type, {
    int voiceSex = 1,
  }) {
    switch (type) {
      case VrExperienceType.meditazioneGeneraleAcqua:
        return 457.0; // 7m 37s -> 8 min
      case VrExperienceType.meditazioneMattinoAcqua:
        return 384.0; // 6m 24s -> 6 min
      case VrExperienceType.meditazionePomeriggioAcqua:
        return 360.0; // 6m 00s -> 6 min
      case VrExperienceType.meditazioneSeraAcqua:
        return 332.0; // 5m 32s -> 6 min
      case VrExperienceType.respirazioneAcqua:
        return voiceSex == 0 ? 180.0 : 120.0; // 3 min (M) / 2 min (F)
      case VrExperienceType.respirazioneAria:
        return 130.0; // ~130s -> 2 min
      case VrExperienceType.respirazioneFuoco:
        return 80.0; // ~80s -> 1 min
      case VrExperienceType.respirazioneTerra:
        return 77.0; // ~76-77s -> 1 min
    }
  }

  /// Returns rounded duration in minutes: `(seconds / 60).round()`.
  static int durationMinutesFor(
    VrExperienceType type, {
    int voiceSex = 1,
  }) {
    return (durationSecondsFor(type, voiceSex: voiceSex) / 60.0)
        .round()
        .clamp(1, 60);
  }

  /// Formats the rounded duration label (e.g., `"8 min"` or `"8 MIN"`).
  static String formatMinutes(
    VrExperienceType type, {
    int voiceSex = 1,
    bool uppercase = false,
  }) {
    final mins = durationMinutesFor(type, voiceSex: voiceSex);
    return uppercase ? '$mins MIN' : '$mins min';
  }
}
