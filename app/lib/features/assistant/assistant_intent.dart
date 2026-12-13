import '../../models/job_tag.dart';

/// What somebody asking the assistant is after.
enum AssistantIntent {
  /// Work to do: "painting jobs near me", "kaam chahiye".
  jobs,

  /// Somebody to do it: "who can fix wiring?", "plumber chahiye".
  workers,

  /// Neither, or nothing the app can tell. Answered with what the assistant
  /// can do, never with a guess.
  unclear,
}

class AssistantQuery {
  const AssistantQuery({
    required this.intent,
    this.tags = const {},
    this.nearMe = false,
    this.words = const [],
    this.voiceNote = false,
    this.mine = false,
  });

  final AssistantIntent intent;
  final Set<JobTag> tags;
  final bool nearMe;

  /// Only jobs described with a voice note: "a job with a voice note",
  /// "awaz wala kaam". A filter of its own since 0.37: as search words it
  /// matched no title, and words that match nothing are dropped, so the
  /// search came back with five unrelated jobs.
  final bool voiceNote;

  /// Only jobs this person posted: "my posts", "jobs I posted". Otherwise a
  /// search for work leaves their own posts out: nobody looks for work in
  /// the jobs they are hiring for.
  final bool mine;

  /// What is left once the trades and the filler are taken out — a place
  /// name, usually. Matched loosely against titles, areas and headlines.
  final List<String> words;
}

/// Understanding a request without a language model.
///
/// The assistant works on every device, including the ones that cannot run a
/// model — most phones, today. This is how: a word list in English, Urdu and
/// Roman Urdu, because that is how the people this app is for will type. It
/// is also the fallback whenever the model fails.
///
/// Three kinds of entry, because plain prefixes are too eager — "mali" would
/// catch Malik, "rang" range, "tap" tape:
///
/// - `paint` — the start of a word: painter, painting, paints.
/// - `=tap` — exactly that word.
/// - `washing machine` — that phrase, starting at a word.
/// - a word in Urdu script — the start of a word, like `paint`: رنگ matches
///   رنگوں and رنگائی. **Not anywhere inside one**, which is how وائرنگ
///   (wiring) once came back as painting: it ends in رنگ.
class AssistantIntentReader {
  const AssistantIntentReader();

  static const _trade = <JobTag, List<String>>{
    JobTag.plumbing: [
      'plumb',
      'pipe',
      '=tap',
      '=taps',
      'leak',
      '=nal',
      'nalka',
      'sanitary',
      'پلمبر',
      'نلکا',
      'پائپ',
    ],
    JobTag.electrical: [
      'electric',
      'wiring',
      '=wire',
      '=wires',
      'socket',
      'switchboard',
      'bijli',
      'بجلی',
      'الیکٹریشن',
      'وائرنگ',
    ],
    JobTag.painting: [
      'paint',
      '=rang',
      'colour',
      'color',
      'whitewash',
      'رنگ',
      'پینٹ',
    ],
    JobTag.carpentry: [
      'carpent',
      'wood',
      'furniture',
      'cupboard',
      '=door',
      '=doors',
      'lakri',
      'tarkhan',
      'بڑھئی',
      'ترکھان',
      'فرنیچر',
    ],
    JobTag.masonry: [
      'mason',
      'brick',
      'plaster',
      'cement',
      '=tile',
      '=tiles',
      'اینٹ',
      'پلستر',
    ],
    JobTag.construction: [
      'construct',
      'build',
      'contractor',
      'renovat',
      'تعمیر',
      'ٹھیکیدار',
    ],
    JobTag.applianceRepair: [
      'appliance',
      'fridge',
      'refrigerator',
      'washing machine',
      'microwave',
      '=ac',
      'aircon',
      'air condition',
      'geyser',
      'فریج',
      'اے سی',
    ],
    JobTag.cleaning: ['clean', '=maid', 'safai', 'sweep', 'صفائی', 'ماسی'],
    JobTag.moving: [
      'moving',
      'mover',
      'shifting',
      'loader',
      '=truck',
      'samaan',
      'سامان',
      'شفٹ',
    ],
    JobTag.driving: ['driv', 'chauffeur', '=car', 'ڈرائیور', 'گاڑی'],
    JobTag.gardening: ['garden', '=mali', 'lawn', 'مالی', 'باغ'],
    JobTag.tailoring: [
      'tailor',
      'stitch',
      'sewing',
      'darzi',
      'silai',
      'درزی',
      'سلائی',
    ],
    JobTag.cooking: [
      '=cook',
      'cooking',
      '=chef',
      'khana',
      'catering',
      'bawarchi',
      'باورچی',
      'کھانا',
    ],
    JobTag.tutoring: ['tutor', 'tuition', 'teach', 'ustad', 'ٹیوشن', 'استاد'],
    JobTag.security: [
      'guard',
      'security',
      'chowkidar',
      'watchman',
      'چوکیدار',
      'گارڈ',
    ],
    JobTag.legal: ['lawyer', 'legal', 'advocate', 'wakeel', 'wakil', 'وکیل'],
    JobTag.medical: ['nurse', 'doctor', 'medical', 'caregiver', 'نرس', 'ڈاکٹر'],
    JobTag.beauty: [
      'beaut',
      'salon',
      'barber',
      'makeup',
      'mehndi',
      '=hair',
      'haircut',
      'حجام',
      'بیوٹی',
      'مہندی',
    ],
    JobTag.misc: ['helper', 'labour', 'labor', 'mazdoor', 'odd job', 'مزدور'],
  };

  /// A person — "who", "plumber", "kaun". Any of these and the request is
  /// for somebody to do the work.
  static const _person = [
    'who',
    'someone',
    'somebody',
    'anyone',
    'contact',
    'worker',
    'recommend',
    'hire',
    'person',
    'expert',
    'specialist',
    'professional',
    'plumber',
    'electrician',
    'painter',
    'carpenter',
    '=mason',
    'mistri',
    'cleaner',
    'driver',
    'gardener',
    'tailor',
    '=cook',
    'tutor',
    'teacher',
    'lawyer',
    'nurse',
    'barber',
    'karigar',
    '=kaun',
    '=kon',
    '=koi',
    'کون',
    'کوئی',
    'کاریگر',
    'مستری',
  ];

  /// Words in [_person] that ask for somebody without saying it is for
  /// work: "who won the match?" uses them as much as "who can paint?".
  static const _asking = {
    'who',
    'someone',
    'somebody',
    'anyone',
    '=kaun',
    '=kon',
    '=koi',
    'کون',
    'کوئی',
  };

  /// Work to do.
  static const _work = [
    '=job',
    '=jobs',
    '=work',
    'gig',
    'opening',
    'vacanc',
    '=kaam',
    '=kam',
    'naukri',
    'earn',
    'کام',
    'نوکری',
  ];

  static const _near = [
    'near',
    'close by',
    'around me',
    '=paas',
    'qareeb',
    'قریب',
    'پاس',
  ];

  /// A voice note: the one way of describing a job the search can ask for
  /// by name.
  static const _voice = [
    'voice',
    'recording',
    'audio',
    '=awaz',
    '=aawaz',
    'آواز',
    'وائس',
  ];

  /// This person's own posts. "My jobs" counts only for a hirer: a worker
  /// saying it means work, not the jobs they posted.
  static const _mine = [
    'my post',
    'i posted',
    'mere post',
    'meri post',
    'میری پوسٹ',
    'میرے پوسٹ',
  ];

  static const _filler = {
    'my',
    'mine',
    'post',
    'posts',
    'posted',
    'note',
    'notes',
    'mere',
    'meri',
    'the',
    'for',
    'and',
    'any',
    'some',
    'can',
    'could',
    'please',
    'show',
    'tell',
    'find',
    'about',
    'with',
    'there',
    'what',
    'which',
    'good',
    'best',
    'need',
    'want',
    'looking',
    'get',
    'fix',
    'does',
    'chahiye',
    'hai',
    'hain',
    'mein',
    'liye',
    'kar',
    'karne',
    'wala',
    'wali',
    'today',
    'now',
    'here',
    'are',
    'you',
    'have',
    'who',
    'whom',
    'someone',
    'somebody',
  };

  static final _token = RegExp(r'[\p{L}\p{M}\p{N}]+', unicode: true);
  static final _nonAscii = RegExp(r'[^\x00-\x7F]');

  static List<String> _tokens(String text) =>
      _token.allMatches(text.toLowerCase()).map((m) => m.group(0)!).toList();

  static bool _matches(String term, String token) => term.startsWith('=')
      ? token == term.substring(1)
      : token.startsWith(term);

  static bool _claimed(String token, List<String> terms) => terms.any(
    (term) =>
        !_nonAscii.hasMatch(term) &&
        !term.contains(' ') &&
        _matches(term, token),
  );

  static List<String> _narrowing(List<String> tokens) => [
    for (final token in tokens)
      if (token.length > 2 &&
          !_nonAscii.hasMatch(token) &&
          !_filler.contains(token) &&
          !_claimed(token, _work) &&
          !_claimed(token, _near) &&
          !_claimed(token, _voice) &&
          !_claimed(token, _person) &&
          !_trade.values.any((terms) => _claimed(token, terms)))
        token,
  ];

  /// The words in [text] worth narrowing a search by: what is left once the
  /// trades, the people, the filler and anything in Urdu script are taken
  /// out — a place, usually.
  ///
  /// Also how a model's own search words are read, so that a model searching
  /// electrical work "for wiring" gets electrical work, not only the jobs
  /// whose titles happen to say wiring.
  List<String> narrowingWords(String text) => _narrowing(_tokens(text));

  static bool _has(List<String> tokens, String flat, String term) {
    if (term.contains(' ')) return flat.contains(' $term');
    if (_nonAscii.hasMatch(term)) {
      return tokens.any((token) => token.startsWith(term));
    }
    return tokens.any((token) => _matches(term, token));
  }

  /// Whether [text] names something this app is for: a trade, work, a
  /// worker, somewhere near, a voice note or this person's own posts — not
  /// only a question word like "who".
  ///
  /// What overrules the trade classifier when it reads a request as
  /// off-topic; see [AssistantEngine.answer].
  bool namesWork(String text, {required bool isWorker}) {
    final tokens = _tokens(text);
    final flat = ' ${tokens.join(' ')} ';
    bool has(String term) => _has(tokens, flat, term);
    final query = read(text, isWorker: isWorker);
    return query.tags.isNotEmpty ||
        query.nearMe ||
        query.voiceNote ||
        query.mine ||
        _work.any(has) ||
        _person.where((term) => !_asking.contains(term)).any(has);
  }

  AssistantQuery read(String text, {required bool isWorker}) {
    final tokens = _tokens(text);
    final flat = ' ${tokens.join(' ')} ';

    bool has(String term) => _has(tokens, flat, term);

    final tags = {
      for (final entry in _trade.entries)
        if (entry.value.any(has)) entry.key,
    };
    final person = _person.any(has);
    final work = _work.any(has);
    final nearMe = _near.any(has);
    final voiceNote = _voice.any(has);
    // "My job posts", "my posted jobs", "posted by me": the words, not the
    // phrase, so a word between them does not hide the request.
    final mine =
        _mine.any(has) ||
        (has('=my') && has('post')) ||
        (has('=posted') && has('=me')) ||
        (!isWorker && has('my job'));

    final AssistantIntent intent;
    if (mine) {
      intent = AssistantIntent.jobs;
    } else if (person && !work) {
      intent = AssistantIntent.workers;
    } else if (work && !person) {
      intent = AssistantIntent.jobs;
    } else if (voiceNote && !person) {
      // Only a job carries a voice note.
      intent = AssistantIntent.jobs;
    } else if (tags.isNotEmpty || person || work) {
      // A trade with no other clue, or both clues at once: go by what this
      // person uses the app for. A worker typing "painting" wants painting
      // work; a hirer typing it wants a painter.
      intent = isWorker ? AssistantIntent.jobs : AssistantIntent.workers;
    } else {
      intent = AssistantIntent.unclear;
    }

    final words = intent == AssistantIntent.unclear
        ? const <String>[]
        : _narrowing(tokens);

    return AssistantQuery(
      intent: intent,
      tags: tags,
      nearMe: nearMe,
      words: words,
      voiceNote: voiceNote,
      mine: mine,
    );
  }
}
