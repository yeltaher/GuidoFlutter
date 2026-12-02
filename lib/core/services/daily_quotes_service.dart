import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/settings_provider.dart';

class DailyQuote {
  final String text;
  final String textEn;
  final String author;
  final String? authorEn;
  final bool isGuidoThought;
  final String? subtitle;
  final String? subtitleEn;

  const DailyQuote({
    required this.text,
    this.textEn = '',
    required this.author,
    this.authorEn,
    this.isGuidoThought = false,
    this.subtitle,
    this.subtitleEn,
  });

  DailyQuote localized({required bool isEnglish}) {
    if (!isEnglish) return this;
    return DailyQuote(
      text: textEn.isNotEmpty ? textEn : text,
      textEn: textEn,
      author: authorEn ?? author,
      authorEn: authorEn,
      isGuidoThought: isGuidoThought,
      subtitle: subtitleEn ?? subtitle,
      subtitleEn: subtitleEn,
    );
  }
}

class DailyQuotesService {
  static const List<DailyQuote> quotes = [
    // --- 20 PENSIERI RAIDO (Consapevolezza, Respiro, Elementi Naturali, Presenza) ---
    DailyQuote(
      text: "Ogni respiro è un ritorno a casa, uno spazio calmo in cui ritrovarsi.",
      textEn: "Every breath is a return home, a calm space where you can find yourself again.",
      author: "Raido",
      isGuidoThought: true,
      subtitle: "Il Respiro di Oggi",
      subtitleEn: "Today's Breath",
    ),
    DailyQuote(
      text: "Nel silenzio tra l'inspirazione e l'espirazione abita la tua vera forza.",
      textEn: "In the silence between inhalation and exhalation dwells your true strength.",
      author: "Raido",
      isGuidoThought: true,
      subtitle: "Il Respiro di Oggi",
      subtitleEn: "Today's Breath",
    ),
    DailyQuote(
      text: "Sii come l'acqua: fluida di fronte agli ostacoli, limpida nella quiete.",
      textEn: "Be like water: fluid before obstacles, crystal clear in stillness.",
      author: "Raido",
      isGuidoThought: true,
      subtitle: "Il Respiro di Oggi",
      subtitleEn: "Today's Breath",
    ),
    DailyQuote(
      text: "Radicati nella terra del presente; le tempeste passano, le radici profonde restano.",
      textEn: "Root yourself in the earth of the present; storms pass, deep roots remain.",
      author: "Raido",
      isGuidoThought: true,
      subtitle: "Il Respiro di Oggi",
      subtitleEn: "Today's Breath",
    ),
    DailyQuote(
      text: "Lascia andare con ogni espirazione ciò che non puoi controllare. Sii leggero come l'aria.",
      textEn: "Release with every exhale what you cannot control. Be light as air.",
      author: "Raido",
      isGuidoThought: true,
      subtitle: "Il Respiro di Oggi",
      subtitleEn: "Today's Breath",
    ),
    DailyQuote(
      text: "La fiamma interiore riscalda e illumina senza bruciare: custodisci la tua energia vitale.",
      textEn: "The inner flame warms and illuminates without burning: guard your vital energy.",
      author: "Raido",
      isGuidoThought: true,
      subtitle: "Il Respiro di Oggi",
      subtitleEn: "Today's Breath",
    ),
    DailyQuote(
      text: "Non c'è fretta nel ritmo della natura. Ogni bocciolo si apre a tempo debito.",
      textEn: "There is no haste in nature's rhythm. Every bud opens in its own right time.",
      author: "Raido",
      isGuidoThought: true,
      subtitle: "Il Respiro di Oggi",
      subtitleEn: "Today's Breath",
    ),
    DailyQuote(
      text: "Fermati. Ascolta. Il respiro consapevole è il ponte che unisce corpo e mente.",
      textEn: "Pause. Listen. Mindful breathing is the bridge that unites body and mind.",
      author: "Raido",
      isGuidoThought: true,
      subtitle: "Il Respiro di Oggi",
      subtitleEn: "Today's Breath",
    ),
    DailyQuote(
      text: "Quando la mente si increspa come un lago al vento, basta attendere la quiete.",
      textEn: "When the mind ripples like a lake in the wind, simply wait for stillness to return.",
      author: "Raido",
      isGuidoThought: true,
      subtitle: "Il Respiro di Oggi",
      subtitleEn: "Today's Breath",
    ),
    DailyQuote(
      text: "Non cercare la pace fuori da te. È già qui, sotto il rumore dei pensieri.",
      textEn: "Do not seek peace outside yourself. It is already here, beneath the noise of thoughts.",
      author: "Raido",
      isGuidoThought: true,
      subtitle: "Il Respiro di Oggi",
      subtitleEn: "Today's Breath",
    ),
    DailyQuote(
      text: "Accogli questo istante esattamente com'è, senza giudizio, con infinita gentilezza.",
      textEn: "Welcome this moment exactly as it is, without judgment, with boundless kindness.",
      author: "Raido",
      isGuidoThought: true,
      subtitle: "Il Respiro di Oggi",
      subtitleEn: "Today's Breath",
    ),
    DailyQuote(
      text: "Un solo respiro profondo può cambiare la rotta dell'intera giornata.",
      textEn: "A single deep breath can change the course of your entire day.",
      author: "Raido",
      isGuidoThought: true,
      subtitle: "Il Respiro di Oggi",
      subtitleEn: "Today's Breath",
    ),
    DailyQuote(
      text: "La vera meditazione non è fuggire dal mondo, ma abitare se stessi con pienezza.",
      textEn: "True meditation is not escaping the world, but inhabiting yourself fully.",
      author: "Raido",
      isGuidoThought: true,
      subtitle: "Il Respiro di Oggi",
      subtitleEn: "Today's Breath",
    ),
    DailyQuote(
      text: "Espira le tensioni accumulate, inspira nuova luce e vitalità.",
      textEn: "Exhale accumulated tension, inhale fresh light and vitality.",
      author: "Raido",
      isGuidoThought: true,
      subtitle: "Il Respiro di Oggi",
      subtitleEn: "Today's Breath",
    ),
    DailyQuote(
      text: "La semplicità è la forma più pura di benessere interiore.",
      textEn: "Simplicity is the purest form of inner well-being.",
      author: "Raido",
      isGuidoThought: true,
      subtitle: "Il Respiro di Oggi",
      subtitleEn: "Today's Breath",
    ),
    DailyQuote(
      text: "Nel battito regolare del tuo cuore ritrovi la cadenza dell'universo intero.",
      textEn: "In the steady beat of your heart you rediscover the cadence of the entire universe.",
      author: "Raido",
      isGuidoThought: true,
      subtitle: "Il Respiro di Oggi",
      subtitleEn: "Today's Breath",
    ),
    DailyQuote(
      text: "Cammina con passo leggero sulla terra, lasciando che il respiro guidi ogni tuo gesto.",
      textEn: "Walk lightly upon the earth, letting your breath guide every gesture.",
      author: "Raido",
      isGuidoThought: true,
      subtitle: "Il Respiro di Oggi",
      subtitleEn: "Today's Breath",
    ),
    DailyQuote(
      text: "Oggi concediti il dono di non dover dimostrare nulla: esisti e basta.",
      textEn: "Today give yourself the gift of proving nothing: simply exist.",
      author: "Raido",
      isGuidoThought: true,
      subtitle: "Il Respiro di Oggi",
      subtitleEn: "Today's Breath",
    ),
    DailyQuote(
      text: "La chiarezza mentale nasce quando smetti di trattenere l'aria e accetti il flusso vitale.",
      textEn: "Mental clarity is born when you stop holding back and embrace the flow of life.",
      author: "Raido",
      isGuidoThought: true,
      subtitle: "Il Respiro di Oggi",
      subtitleEn: "Today's Breath",
    ),
    DailyQuote(
      text: "Nel tempio della consapevolezza, ogni sospiro è una preghiera di gratitudine.",
      textEn: "In the temple of awareness, every sigh is a quiet prayer of gratitude.",
      author: "Raido",
      isGuidoThought: true,
      subtitle: "Il Respiro di Oggi",
      subtitleEn: "Today's Breath",
    ),

    // --- 20 MAESTRI SPIRITUALI E FILOSOFI ---
    DailyQuote(
      text: "Il respiro è il ponte che collega la vita alla coscienza, che unisce il corpo ai pensieri.",
      textEn: "Breath is the bridge which connects life to consciousness, which unites your body to your thoughts.",
      author: "Thich Nhat Hanh",
      isGuidoThought: false,
    ),
    DailyQuote(
      text: "La felicità è quando ciò che pensi, ciò che dici e ciò che fai sono in armonia.",
      textEn: "Happiness is when what you think, what you say, and what you do are in harmony.",
      author: "Mahatma Gandhi",
      isGuidoThought: false,
    ),
    DailyQuote(
      text: "Il silenzio è il linguaggio di Dio, tutto il resto è una misera traduzione.",
      textEn: "Silence is the language of God, all else is poor translation.",
      author: "Rumi",
      isGuidoThought: false,
    ),
    DailyQuote(
      text: "Un viaggio di mille miglia comincia sempre con un singolo passo.",
      textEn: "A journey of a thousand miles always begins with a single step.",
      author: "Lao Tzu",
      isGuidoThought: false,
    ),
    DailyQuote(
      text: "La calma interiore è il segreto della vera forza.",
      textEn: "Inner calm is the secret of true strength.",
      author: "Marco Aurelio",
      authorEn: "Marcus Aurelius",
      isGuidoThought: false,
    ),
    DailyQuote(
      text: "La pace viene da dentro. Non cercarla fuori.",
      textEn: "Peace comes from within. Do not seek it without.",
      author: "Buddha",
      isGuidoThought: false,
    ),
    DailyQuote(
      text: "La vera felicità è godersi il presente senza l'ansiosa dipendenza dal futuro.",
      textEn: "True happiness is to enjoy the present, without anxious dependence upon the future.",
      author: "Seneca",
      isGuidoThought: false,
    ),
    DailyQuote(
      text: "Il momento presente è l'unica cosa che hai sempre. Fai dell'Adesso il fuoco primario della tua vita.",
      textEn: "The present moment is all you ever have. Make the Now the primary focus of your life.",
      author: "Eckhart Tolle",
      isGuidoThought: false,
    ),
    DailyQuote(
      text: "Nel cuore di ogni inverno si nasconde una primavera palpitante, e dietro la notte sorge un'alba sorridente.",
      textEn: "In the heart of every winter lies a quivering spring, and behind the veil of night waits a smiling dawn.",
      author: "Kahlil Gibran",
      isGuidoThought: false,
    ),
    DailyQuote(
      text: "Sii calmo nel corpo, controllato nella mente e rilassato nel respiro.",
      textEn: "Be calm in body, controlled in mind, and relaxed in breath.",
      author: "Paramahansa Yogananda",
      isGuidoThought: false,
    ),
    DailyQuote(
      text: "L'unico modo per dare un senso al cambiamento è tuffarsi in esso, muoversi con esso e unirsi alla danza.",
      textEn: "The only way to make sense out of change is to plunge into it, move with it, and join the dance.",
      author: "Alan Watts",
      isGuidoThought: false,
    ),
    DailyQuote(
      text: "La capacità di osservare senza giudicare è la più alta forma di intelligenza.",
      textEn: "The ability to observe without evaluating is the highest form of intelligence.",
      author: "Jiddu Krishnamurti",
      isGuidoThought: false,
    ),
    DailyQuote(
      text: "Se non riesci a trovare la verità proprio dove ti trovi, dove altro ti aspetti di trovarla?",
      textEn: "If you cannot find the truth right where you are, where else do you expect to find it?",
      author: "Dogen Zenji",
      isGuidoThought: false,
    ),
    DailyQuote(
      text: "Non sono le cose a turbare gli esseri umani, ma i giudizi che essi formulano sulle cose.",
      textEn: "Men are disturbed not by things, but by the views which they take of them.",
      author: "Epitteto",
      authorEn: "Epictetus",
      isGuidoThought: false,
    ),
    DailyQuote(
      text: "Nella mente del principiante ci sono molte possibilità, nella mente dell'esperto ce ne sono poche.",
      textEn: "In the beginner's mind there are many possibilities, but in the expert's there are few.",
      author: "Shunryu Suzuki",
      isGuidoThought: false,
    ),
    DailyQuote(
      text: "Tutto il potere è dentro di te; puoi fare qualsiasi cosa e tutto.",
      textEn: "All power is within you; you can do anything and everything.",
      author: "Swami Vivekananda",
      isGuidoThought: false,
    ),
    DailyQuote(
      text: "Il silenzio è il discorso più potente; è il linguaggio della presenza.",
      textEn: "Silence is the most powerful speech; it is the language of presence.",
      author: "Ramana Maharshi",
      isGuidoThought: false,
    ),
    DailyQuote(
      text: "La pace è una presenza profonda che trasforma tutto ciò che tocca.",
      textEn: "Peace is a deep presence that transforms everything it touches.",
      author: "Sri Aurobindo",
      isGuidoThought: false,
    ),
    DailyQuote(
      text: "Chi conosce gli altri è sapiente; chi conosce se stesso è illuminato.",
      textEn: "Knowing others is intelligence; knowing yourself is true wisdom.",
      author: "Lao Tzu",
      isGuidoThought: false,
    ),
    DailyQuote(
      text: "Non sei una goccia nell'oceano. Sei l'intero oceano in una goccia.",
      textEn: "You are not a drop in the ocean. You are the entire ocean in a drop.",
      author: "Rumi",
      isGuidoThought: false,
    ),
  ];

  static DailyQuote getDailyQuote([DateTime? date, bool isEnglish = false]) {
    final now = (date ?? DateTime.now()).toUtc();
    final startOfYear = DateTime.utc(now.year, 1, 1);
    final dayOfYear = now.difference(startOfYear).inDays;
    final quoteIndex = dayOfYear.abs() % quotes.length;
    return quotes[quoteIndex].localized(isEnglish: isEnglish);
  }
}

class DailyQuoteNotifier extends Notifier<DailyQuote> {
  @override
  DailyQuote build() {
    final language = ref.watch(settingsProvider.select((s) => s.language));
    return DailyQuotesService.getDailyQuote(null, language == 1);
  }

  void refresh() {
    final language = ref.read(settingsProvider).language;
    state = DailyQuotesService.getDailyQuote(null, language == 1);
  }

  void setForDate(DateTime date) {
    final language = ref.read(settingsProvider).language;
    state = DailyQuotesService.getDailyQuote(date, language == 1);
  }
}

final dailyQuoteProvider =
    NotifierProvider<DailyQuoteNotifier, DailyQuote>(DailyQuoteNotifier.new);
