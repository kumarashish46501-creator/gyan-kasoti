/// Instant built-in whole-app UI translations for the Flutter app.
/// Covers Home, 15 Categories, Quiz HUD, Lifelines, Explanations, Result & Review screens!
class AppStrings {
  final String code;
  final List<String> optLetters;
  final String appTitle;
  final String appSubtitle;
  final String topBadge;
  final String highScore;
  final String coins;
  final String bestStreak;
  final String sourceLabel;
  final String offlineTitle;
  final String offlineSub;
  final String onlineTitle;
  final String onlineSub;
  final String translateBar;
  final String diffLabel;
  final String easy;
  final String medium;
  final String hard;
  final String sec;
  final String mixedTitle;
  final String play;
  final String chooseSubject;
  final String extraTime;
  final String skip;
  final String nextQ;
  final String seeResult;
  final String homeBtn;
  final String replayBtn;
  final String totalScore;
  final String correctAns;
  final String accuracy;
  final String maxStreak;
  final String coinsEarned;
  final String newHigh;
  final String showReview;
  final String hideReview;
  final String timeoutHead;
  final String wrongHead;
  final Map<String, String> catTitles;

  const AppStrings({
    required this.code,
    required this.optLetters,
    required this.appTitle,
    required this.appSubtitle,
    required this.topBadge,
    required this.highScore,
    required this.coins,
    required this.bestStreak,
    required this.sourceLabel,
    required this.offlineTitle,
    required this.offlineSub,
    required this.onlineTitle,
    required this.onlineSub,
    required this.translateBar,
    required this.diffLabel,
    required this.easy,
    required this.medium,
    required this.hard,
    required this.sec,
    required this.mixedTitle,
    required this.play,
    required this.chooseSubject,
    required this.extraTime,
    required this.skip,
    required this.nextQ,
    required this.seeResult,
    required this.homeBtn,
    required this.replayBtn,
    required this.totalScore,
    required this.correctAns,
    required this.accuracy,
    required this.maxStreak,
    required this.coinsEarned,
    required this.newHigh,
    required this.showReview,
    required this.hideReview,
    required this.timeoutHead,
    required this.wrongHead,
    required this.catTitles,
  });

  String difficultyLabel(String diffName) {
    switch (diffName) {
      case 'easy':
        return easy;
      case 'hard':
        return hard;
      default:
        return medium;
    }
  }

  String categoryTitle(String id, String fallback) => catTitles[id] ?? fallback;

  static AppStrings of(String code) => _packs[code] ?? _packs['en']!;

  static const Map<String, AppStrings> _packs = {
    'gu': AppStrings(
      code: 'gu',
      optLetters: ['અ', 'બ', 'ક', 'ડ'],
      appTitle: 'જ્ઞાન કસોટી',
      appSubtitle: 'રમો, શીખો અને બનો ચેમ્પિયન!',
      topBadge: 'ભારત GK ગેમ',
      highScore: 'શ્રેષ્ઠ સ્કોર',
      coins: 'સિક્કા',
      bestStreak: 'બેસ્ટ સ્ટ્રીક',
      sourceLabel: 'પ્રશ્નોનો સ્ત્રોત:',
      offlineTitle: '📚 ઓફલાઈન ગુજરાતી',
      offlineSub: '220+ • ગણિત અનલિમિટેડ',
      onlineTitle: '🌐 ઓનલાઈન લાઈવ',
      onlineSub: '1 લાખ+ Live • 5 APIs',
      translateBar: '🌐 અનુવાદ ભાષા (22 ભારતીય ભાષાઓ):',
      diffLabel: 'કઠિનતા સ્તર (ટાઇમર):',
      easy: 'સરળ',
      medium: 'મધ્યમ',
      hard: 'કઠિન',
      sec: 'સેકન્ડ',
      mixedTitle: 'મિક્સ ચેલેન્જ',
      play: 'રમો',
      chooseSubject: 'તમારો મનપસંદ વિષય પસંદ કરો',
      extraTime: '+15 સેકન્ડ',
      skip: 'સ્કિપ',
      nextQ: 'આગળનો પ્રશ્ન',
      seeResult: 'પરિણામ જુઓ',
      homeBtn: 'હોમ સ્ક્રીન',
      replayBtn: 'ફરીથી રમો',
      totalScore: 'તમારો કુલ સ્કોર',
      correctAns: 'સાચા જવાબ',
      accuracy: 'ચોકસાઈ',
      maxStreak: 'મહત્તમ સ્ટ્રીક',
      coinsEarned: 'મેળવેલ સિક્કા',
      newHigh: 'નવો હાઈ સ્કોર!',
      showReview: 'બધા જવાબો અને સમજૂતી જુઓ',
      hideReview: 'જવાબો છુપાવો',
      timeoutHead: 'સમય પૂરો થઈ ગયો!',
      wrongHead: 'અરે! ખોટો જવાબ પડ્યો',
      catTitles: {},
    ),
    'en': AppStrings(
      code: 'en',
      optLetters: ['A', 'B', 'C', 'D'],
      appTitle: 'Gyan Kasoti',
      appSubtitle: 'Play, Learn & Become a Champion!',
      topBadge: 'India GK Game',
      highScore: 'Best Score',
      coins: 'Coins',
      bestStreak: 'Best Streak',
      sourceLabel: 'Question Source:',
      offlineTitle: '📚 Offline Curated',
      offlineSub: '220+ • Unlimited Math',
      onlineTitle: '🌐 Online Live',
      onlineSub: '100K+ Live • 5 APIs',
      translateBar: '🌐 Language (22 Indian Languages):',
      diffLabel: 'Difficulty (Timer):',
      easy: 'Easy',
      medium: 'Medium',
      hard: 'Hard',
      sec: 'sec',
      mixedTitle: 'Mix Challenge',
      play: 'PLAY',
      chooseSubject: 'Choose Your Favorite Subject',
      extraTime: '+15 Sec',
      skip: 'Skip',
      nextQ: 'Next Question',
      seeResult: 'See Results',
      homeBtn: 'Home',
      replayBtn: 'Play Again',
      totalScore: 'Your Total Score',
      correctAns: 'Correct',
      accuracy: 'Accuracy',
      maxStreak: 'Max Streak',
      coinsEarned: 'Coins Earned',
      newHigh: 'New High Score!',
      showReview: 'View All Answers & Explanations',
      hideReview: 'Hide Answers',
      timeoutHead: "Time's Up!",
      wrongHead: 'Oops! Wrong Answer',
      catTitles: {
        'gujarat': 'Gujarat Darshan',
        'india_world': 'India & World',
        'science': 'Science & Space',
        'sports_art': 'Sports & Arts',
        'math_logic': 'Math & Logic',
        'history': 'History',
        'computer_tech': 'Computers & Tech',
        'movies_tv': 'Movies & TV',
        'music': 'Music',
        'books_lit': 'Books & Literature',
        'nature_animals': 'Animals & Nature',
        'food_health': 'Food & Health',
        'mythology': 'Mythology',
        'vehicles_inv': 'Vehicles & Inventions',
        'gk_politics': 'General Knowledge',
      },
    ),
    'hi': AppStrings(
      code: 'hi',
      optLetters: ['अ', 'ब', 'क', 'ड'],
      appTitle: 'ज्ञान कसौटी',
      appSubtitle: 'खेलो, सीखो और बनो चैंपियन!',
      topBadge: 'भारत GK गेम',
      highScore: 'सर्वश्रेष्ठ स्कोर',
      coins: 'सिक्के',
      bestStreak: 'बेस्ट स्ट्रीक',
      sourceLabel: 'प्रश्नों का स्रोत:',
      offlineTitle: '📚 ऑफ़लाइन संग्रह',
      offlineSub: '220+ • गणित अनलिमिटेड',
      onlineTitle: '🌐 ऑनलाइन लाइव',
      onlineSub: '1 लाख+ Live • 5 APIs',
      translateBar: '🌐 भाषा (22 भारतीय भाषाएँ):',
      diffLabel: 'कठिनाई स्तर (टाइमर):',
      easy: 'सरल',
      medium: 'मध्यम',
      hard: 'कठिन',
      sec: 'सेकंड',
      mixedTitle: 'मिक्स चैलेंज',
      play: 'खेलें',
      chooseSubject: 'अपना पसंदीदा विषय चुनें',
      extraTime: '+15 सेकंड',
      skip: 'स्किप',
      nextQ: 'अगला प्रश्न',
      seeResult: 'परिणाम देखें',
      homeBtn: 'होम स्क्रीन',
      replayBtn: 'फिर से खेलें',
      totalScore: 'आपका कुल स्कोर',
      correctAns: 'सही जवाब',
      accuracy: 'सटीकता',
      maxStreak: 'अधिकतम स्ट्रीक',
      coinsEarned: 'अर्जित सिक्के',
      newHigh: 'नया हाई स्कोर!',
      showReview: 'सभी उत्तर और व्याख्या देखें',
      hideReview: 'उत्तर छिपाएँ',
      timeoutHead: 'समय समाप्त हो गया!',
      wrongHead: 'अरे! गलत जवाब',
      catTitles: {
        'gujarat': 'गुजरात दर्शन',
        'india_world': 'भारत और विश्व',
        'science': 'विज्ञान - अंतरिक्ष',
        'sports_art': 'खेल और कला',
        'math_logic': 'गणित और तर्क',
        'history': 'इतिहास',
        'computer_tech': 'कंप्यूटर और टेक',
        'movies_tv': 'फ़िल्म - मनोरंजन',
        'music': 'संगीत',
        'books_lit': 'साहित्य - पुस्तकें',
        'nature_animals': 'पशु - प्रकृति',
        'food_health': 'भोजन - स्वास्थ्य',
        'mythology': 'पुराण - संस्कृति',
        'vehicles_inv': 'वाहन और आविष्कार',
        'gk_politics': 'सामान्य ज्ञान',
      },
    ),
    'mr': AppStrings(
      code: 'mr',
      optLetters: ['अ', 'ब', 'क', 'ड'],
      appTitle: 'ज्ञान कसोटी',
      appSubtitle: 'खेळा, शिका आणि चॅम्पियन बना!',
      topBadge: 'भारत GK गेम',
      highScore: 'सर्वोत्तम गुण',
      coins: 'नाणी',
      bestStreak: 'बेस्ट स्ट्रीक',
      sourceLabel: 'प्रश्नांचा स्रोत:',
      offlineTitle: '📚 ऑफलाइन संग्रह',
      offlineSub: '220+ • गणित अमर्याद',
      onlineTitle: '🌐 ऑनलाइन लाइव्ह',
      onlineSub: '1 लाख+ Live • 5 APIs',
      translateBar: '🌐 भाषा (22 भारतीय भाषा):',
      diffLabel: 'काठिण्य पातळी:',
      easy: 'सोपे',
      medium: 'मध्यम',
      hard: 'कठीण',
      sec: 'सेकंद',
      mixedTitle: 'मिक्स चॅलेंज',
      play: 'खेळा',
      chooseSubject: 'आवडता विषय निवडा',
      extraTime: '+15 सेकंद',
      skip: 'स्किप',
      nextQ: 'पुढील प्रश्न',
      seeResult: 'निकाल पहा',
      homeBtn: 'होम स्क्रीन',
      replayBtn: 'पुन्हा खेळा',
      totalScore: 'एकूण गुण',
      correctAns: 'बरोबर उत्तरे',
      accuracy: 'अचूकता',
      maxStreak: 'कमाल स्ट्रीक',
      coinsEarned: 'नाणी',
      newHigh: 'नवीन हाय स्कोर!',
      showReview: 'सर्व उत्तरे पहा',
      hideReview: 'उत्तरे लपवा',
      timeoutHead: 'वेळ संपली!',
      wrongHead: 'चुकीचे उत्तर',
      catTitles: {
        'gujarat': 'गुजरात दर्शन',
        'india_world': 'भारत आणि जग',
        'science': 'विज्ञान - अंतराळ',
        'sports_art': 'क्रीडा आणि कला',
        'math_logic': 'गणित आणि तर्क',
        'history': 'इतिहास',
        'computer_tech': 'संगणक आणि टेक',
        'movies_tv': 'चित्रपट - मनोरंजन',
        'music': 'संगीत',
        'books_lit': 'साहित्य - पुस्तके',
        'nature_animals': 'प्राणी - निसर्ग',
        'food_health': 'अन्न - आरोग्य',
        'mythology': 'पुराण - संस्कृती',
        'vehicles_inv': 'वाहने आणि शोध',
        'gk_politics': 'सामान्य ज्ञान',
      },
    ),
  };
}
