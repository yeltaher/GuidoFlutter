import 'package:equatable/equatable.dart';

class ExperienceContent extends Equatable {
  final String title;
  final String technique;
  final String description;
  final String? procedure;
  final bool isBreathing;
  final String imageAssetPath;
  final String? postureImageAssetPath;

  const ExperienceContent({
    required this.title,
    required this.technique,
    required this.description,
    this.procedure,
    required this.isBreathing,
    this.imageAssetPath = 'assets/images/experiences/bg_meditazione_generale_acqua.jpg',
    this.postureImageAssetPath,
  });

  @override
  List<Object?> get props => [
        title,
        technique,
        description,
        procedure,
        isBreathing,
        imageAssetPath,
        postureImageAssetPath,
      ];
}

class ExperienceContentHelper {
  static ExperienceContent getContent({
    required String title,
    String? sceneName,
    bool? isBreathingOverride,
    required bool isItalian,
  }) {
    final t = title.toLowerCase();
    final s = (sceneName ?? '').toLowerCase();

    final bool isBreathing = isBreathingOverride ??
        (t.contains('respirazione') ||
            t.contains('breathing') ||
            s.contains('respirazione') ||
            s.contains('breathing'));

    if (isBreathing) {
      // RESPIRAZIONE ACQUA
      if (t.contains('acqua') || t.contains('water') || s.contains('acqua') || s.contains('water')) {
        return ExperienceContent(
          title: isItalian ? "Respirazione Percorso Acqua" : "Water Path Breathing",
          technique: isItalian
              ? "RESPIRAZIONE PROFONDA NARICI ALTERNATE"
              : "DEEP BREATHING – ALTERNATE NOSTRIL TECHNIQUE",
          description: isItalian
              ? "Questo tipo di respirazione deriva da una tecnica yogica che permette di avvertire effetti calmanti sulla mente e riequilibrare l’energia del corpo.\n\nÈ utile per controllare il flusso del respiro e del prana (energia vitale) attraverso le narici, con l’intenzione di espandere la nostra forza vitale."
              : "This type of breathing comes from a yogic practice that helps calm the mind and rebalance the body’s energy.\n\nIt is useful for controlling the flow of breath and prana (vital energy) through the nostrils, with the intention of expanding our life force.",
          procedure: isItalian
              ? "Porta la mano destra verso il naso, permettendo al pollice di chiudere la narice destra, mentre con l’anulare e il mignolo puoi chiudere la narice sinistra, alternando l’apertura e la chiusura della narice che ti verrà indicata durante l’esperienza.\n\nL’indice e il medio rimangono ripiegati o si può appoggiare la punta del dito indice e del medio verso la fronte, al centro delle sopracciglia.\n\nPer rispettare il procedimento originale, piega il gomito del braccio destro portando la mano al naso, mentre la mano sinistra posa sul ginocchio corrispondente con il palmo verso l'alto. Mantieni la schiena dritta."
              : "Bring your right hand toward your nose, allowing the thumb to gently close your right nostril, while the ring finger and little finger close the left nostril, alternating as guided during the experience.\n\nThe index and middle fingers can remain folded, or you may rest their tips on your forehead between your eyebrows.\n\nTo follow the traditional technique, bend your right elbow bringing your hand to the nose, while your left hand rests on your knee, palm facing upward. Keep your spine comfortably straight.",
          isBreathing: true,
          imageAssetPath: 'assets/images/experiences/bg_respirazione_acqua.jpg',
          postureImageAssetPath: 'assets/images/experiences/postura_respirazione_acqua.jpg',
        );
      }

      // RESPIRAZIONE ARIA
      if (t.contains('aria') || t.contains('air') || s.contains('aria') || s.contains('air')) {
        return ExperienceContent(
          title: isItalian ? "Respirazione Percorso Aria" : "Air Path Breathing",
          technique: isItalian
              ? "RESPIRAZIONE DIAFRAMMATICA"
              : "DIAPHRAGMATIC BREATHING",
          description: isItalian
              ? "La respirazione diaframmatica è utile per scaricare la tensione dal collo e dalle spalle, aiuta ad assumere una postura corretta, ad abbassare il livello di stress e a diminuire gli stati di ansia.\n\nAllenarsi con questo tipo di respirazione può aiutare anche ad avere la voce più nitida quando si parla."
              : "Diaphragmatic breathing is useful for releasing tension from the neck and shoulders. It helps promote proper posture, reduce stress levels, and ease states of anxiety.\n\nPracticing this type of breathing can also support a clearer, more resonant voice when speaking.",
          procedure: isItalian
              ? "Puoi iniziare a sperimentare mettendoti sdraiato in posizione supina, per capire meglio come funziona il diaframma; con la pratica potrai farlo anche da seduto o in piedi.\n\nPrima di entrare nell’esperienza, posa una mano sulla pancia e una sul petto. L’obiettivo è fare alzare la mano appoggiata sulla pancia mentre quella sul petto rimane ferma.\n\nInizia gradualmente espirando con la bocca, fino a sentirti più sicuro nell’usare solo le narici. Nei momenti di forte stress puoi soffiare fuori l'aria sussurrando il suono 'Ah'."
              : "You can begin to explore this type of breathing by lying down on your back, which allows you to better understand how the diaphragm works.\n\nBefore entering the experience, place one hand on your belly and the other on your chest. The goal is to raise the hand on your belly while the hand on your chest remains still.\n\nBegin gently, exhaling through your mouth until you feel comfortable using only your nostrils. In times of stress, exhale with a soft 'Ah' whisper to release pressure.",
          isBreathing: true,
          imageAssetPath: 'assets/images/experiences/bg_respirazione_aria.jpg',
          postureImageAssetPath: 'assets/images/experiences/postura_respirazione_aria.jpg',
        );
      }

      // RESPIRAZIONE TERRA
      if (t.contains('terra') || t.contains('earth') || s.contains('terra') || s.contains('earth')) {
        return ExperienceContent(
          title: isItalian ? "Respirazione Percorso Terra" : "Earth Path Breathing",
          technique: isItalian
              ? "RESPIRAZIONE 4 – 6 - 8"
              : "4–6–8 BREATHING",
          description: isItalian
              ? "Questo tipo di respirazione profonda permette di raggiungere uno stato di pace e di grande relax. Il metodo è stato ideato dal medico americano Andrew Weil, basandosi sulla pratica indiana Pranayama, 'controllo ritmico del respiro'.\n\nConsigliata sia per facilitare il sonno che per momenti di stress e ansia."
              : "This type of deep breathing helps you reach a state of peace and deep relaxation. Developed by Dr. Andrew Weil based on Pranayama ('rhythmic breath control').\n\nRecommended both to promote sleep and to relieve stress and anxiety.",
          procedure: isItalian
              ? "1. Lascia uscire tutta l’aria dai polmoni.\n2. Inspira lentamente con il naso contando fino a 4 (puoi mettere l'indice sotto il naso come a sentire il profumo di un fiore).\n3. Trattieni il respiro per 6 secondi.\n4. Espira lasciando uscire il fiato dalla bocca per 8 secondi.\n\nRipeti per 3 cicli o finché percepisci un rilassamento profondo."
              : "1. Let all the air out of your lungs.\n2. Inhale slowly through your nose for 4 seconds.\n3. Hold your breath for 6 seconds.\n4. Exhale gently through your mouth for 8 seconds.\n\nRepeat for 3 cycles or until you feel deep calm.",
          isBreathing: true,
          imageAssetPath: 'assets/images/experiences/bg_respirazione_terra.jpg',
        );
      }

      // RESPIRAZIONE FUOCO
      if (t.contains('fuoco') || t.contains('fire') || s.contains('fuoco') || s.contains('fire')) {
        return ExperienceContent(
          title: isItalian ? "Respirazione Percorso Fuoco" : "Fire Path Breathing",
          technique: isItalian
              ? "RESPIRAZIONE QUADRATA • 4s Inspira • 4s Trattieni • 4s Espira • 4s Trattieni"
              : "BOX BREATHING • 4s Inhale • 4s Hold • 4s Exhale • 4s Hold",
          description: isItalian
              ? "Il nome originario è Sama Vritti Pranayama ('stesso flusso'). Questa respirazione quadrata segue la cadenza 4s Inspira • 4s Trattieni • 4s Espira • 4s Trattieni, alleggerendo il flusso dei pensieri e favorendo concentrazione e lucidità mentale.\n\nHa un'azione calmante sul sistema nervoso, regolarizza il battito cardiaco e la pressione arteriosa."
              : "Originally Sama Vritti Pranayama ('equal flow'). This box breathing follows the exact cadence 4s Inhale • 4s Hold • 4s Exhale • 4s Hold, calming the mind and enhancing mental clarity.\n\nIt soothes the nervous system, helps balance heart rate, and supports you in stressful moments.",
          procedure: isItalian
              ? "Segui la cadenza 4s Inspira • 4s Trattieni • 4s Espira • 4s Trattieni (respirazione diaframmatica di pancia):\n\n1. 4s Inspira lentamente dal naso.\n2. 4s Trattieni il respiro a polmoni pieni.\n3. 4s Espira dolcemente.\n4. 4s Trattieni a polmoni vuoti.\n\nPratica da seduto, in piedi o coricato seguendo il battito armonico del fuoco."
              : "Follow the cadence 4s Inhale • 4s Hold • 4s Exhale • 4s Hold using diaphragmatic belly breathing:\n\n1. 4s Inhale slowly through your nose.\n2. 4s Hold your breath.\n3. 4s Exhale gently.\n4. 4s Hold with empty lungs.\n\nFollow the steady rhythm of the emerald flame.",
          isBreathing: true,
          imageAssetPath: 'assets/images/experiences/bg_respirazione_fuoco.jpg',
        );
      }
    }

    // MEDITAZIONI (Senza procedura, solo testo introduttivo evocativo)
    // Meditazione Mattino (riconosce anche ZenScenes.waterMeditation = 'Meditazione acqua matt')
    if (t.contains('matt') ||
        t.contains('morn') ||
        t.contains('alba') ||
        t.contains('dawn') ||
        s.contains('matt') ||
        s.contains('morn')) {
      return ExperienceContent(
        title: isItalian ? "Meditazione del Mattino • Acqua" : "Morning Meditation • Water",
        technique: isItalian ? "RISVEGLIO E PRESENZA" : "AWAKENING & PRESENCE",
        description: isItalian
            ? "Inizia la tua giornata dedicando qualche minuto alla consapevolezza di te.\n\nPrendi contatto con la tua integrità e con la gioia di vivere nella presenza. La meditazione proposta, dedicata all’elemento acqua, ti aiuterà ad affrontare la giornata sentendoti più connesso con la vita, con la tua forza e luce interiori."
            : "Begin your day by dedicating a few minutes to self-awareness. Connect with your integrity and with the joy of living in the present moment. This meditation, dedicated to the element of water, will help you face the day feeling more connected to life, to your inner strength, and to your inner light.",
        procedure: null,
        isBreathing: false,
        imageAssetPath: 'assets/images/experiences/bg_meditazione_mattino_acqua.jpg',
      );
    }

    // Meditazione Pomeriggio
    if (t.contains('pomeriggio') ||
        t.contains('afternoon') ||
        s.contains('pomeriggio') ||
        s.contains('afternoon') ||
        s.endsWith('pom')) {
      return ExperienceContent(
        title: isItalian ? "Meditazione del Pomeriggio • Acqua" : "Afternoon Meditation • Water",
        technique: isItalian ? "CENTRATURA E RITROVO" : "CENTERING & RENEWAL",
        description: isItalian
            ? "La meditazione proposta è consigliata nei momenti in cui c’è la necessità di staccare la mente per dedicarsi qualche attimo di relax.\n\nDurante questa esperienza avrai modo di riprendere contatto con l’energia della natura per ritrovare il tuo centro e l’energia per vivere al meglio la tua giornata."
            : "Recommended whenever you need a mindful break from daily tasks.\n\nReconnect with the serene energy of nature to recover your calm center and renew energy for the rest of your day.",
        procedure: null,
        isBreathing: false,
        imageAssetPath: 'assets/images/experiences/bg_meditazione_pomeriggio_acqua.jpg',
      );
    }

    // Meditazione Sera
    if (t.contains('sera') || t.contains('evening') || t.contains('night') || s.contains('sera') || s.contains('evening')) {
      return ExperienceContent(
        title: isItalian ? "Meditazione della Sera • Acqua" : "Evening Meditation • Water",
        technique: isItalian ? "RILASSAMENTO E SONNO" : "DEEP RELAXATION & SLEEP",
        description: isItalian
            ? "Un momento prezioso da dedicare a se stessi per lasciare andare le tensioni della giornata; una coccola rigenerante che permette di focalizzare la nostra energia su ciò che è stato nutriente e sano.\n\nIdeale per facilitare il sonno e il rilassamento, donando un senso profondo di leggerezza e serenità."
            : "A precious time to release daily tensions and focus on nourishing thoughts.\n\nIdeal to promote restful sleep and serene tranquility, wrapping you in deep warmth.",
        procedure: null,
        isBreathing: false,
        imageAssetPath: 'assets/images/experiences/bg_meditazione_sera_acqua.jpg',
      );
    }

    // Meditazione Generale Acqua (Default)
    return ExperienceContent(
      title: isItalian ? "Meditazione Generale • Acqua" : "General Meditation • Water",
      technique: isItalian ? "CALMA E CHIAREZZA" : "CALM & CLARITY",
      description: isItalian
          ? "La meditazione proposta è suggerita per alleggerire gli stati di ansia e di stress causati dalla frenesia della vita.\n\nSpesso ci si dimentica che, solo nella calma e nella capacità di placare la mente dai pensieri, ogni soluzione possa arrivare con semplicità e chiarezza.\n\nPuoi affrontare questo viaggio in posizione seduta, da sdraiato o in piedi, a seconda di quello che senti più comodo per te."
          : "Suggested to ease anxiety and daily stress.\n\nIn stillness and quiet thoughts, clarity and solutions arise naturally.\n\nYou may experience this journey sitting, lying down, or standing in whatever posture feels most comfortable.",
      procedure: null,
      isBreathing: false,
      imageAssetPath: 'assets/images/experiences/bg_meditazione_generale_acqua.jpg',
    );
  }
}
