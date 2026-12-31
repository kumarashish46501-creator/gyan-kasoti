import 'package:flutter/material.dart';

class QuizLanguage {
  final String code;
  final String nativeName;
  final String englishName;

  const QuizLanguage({
    required this.code,
    required this.nativeName,
    required this.englishName,
  });

  /// All 22 Scheduled Indian Languages + English.
  static const List<QuizLanguage> all = [
    QuizLanguage(code: 'gu', nativeName: 'ગુજરાતી', englishName: 'Gujarati'),
    QuizLanguage(code: 'en', nativeName: 'English', englishName: 'English'),
    QuizLanguage(code: 'hi', nativeName: 'हिन्दी', englishName: 'Hindi'),
    QuizLanguage(code: 'mr', nativeName: 'मराठी', englishName: 'Marathi'),
    QuizLanguage(code: 'ta', nativeName: 'தமிழ்', englishName: 'Tamil'),
    QuizLanguage(code: 'te', nativeName: 'తెలుగు', englishName: 'Telugu'),
    QuizLanguage(code: 'kn', nativeName: 'ಕನ್ನಡ', englishName: 'Kannada'),
    QuizLanguage(code: 'ml', nativeName: 'മലയാളം', englishName: 'Malayalam'),
    QuizLanguage(code: 'bn', nativeName: 'বাংলা', englishName: 'Bengali'),
    QuizLanguage(code: 'pa', nativeName: 'ਪੰਜਾਬੀ', englishName: 'Punjabi'),
    QuizLanguage(code: 'or', nativeName: 'ଓଡ଼ିଆ', englishName: 'Odia'),
    QuizLanguage(code: 'as', nativeName: 'অসমীয়া', englishName: 'Assamese'),
    QuizLanguage(code: 'ur', nativeName: 'اردو', englishName: 'Urdu'),
    QuizLanguage(code: 'sa', nativeName: 'संस्कृतम्', englishName: 'Sanskrit'),
    QuizLanguage(code: 'ne', nativeName: 'नेपाली', englishName: 'Nepali'),
    QuizLanguage(code: 'kok', nativeName: 'कोंकणी', englishName: 'Konkani'),
    QuizLanguage(code: 'sd', nativeName: 'सिंधी', englishName: 'Sindhi'),
    QuizLanguage(code: 'ks', nativeName: 'कश्मीरी', englishName: 'Kashmiri'),
    QuizLanguage(code: 'mai', nativeName: 'मैथिली', englishName: 'Maithili'),
    QuizLanguage(code: 'doi', nativeName: 'डोगरी', englishName: 'Dogri'),
    QuizLanguage(code: 'mni', nativeName: 'মৈতৈলোন্', englishName: 'Manipuri'),
    QuizLanguage(code: 'brx', nativeName: 'बड़ो', englishName: 'Bodo'),
    QuizLanguage(code: 'sat', nativeName: 'ᱥᱟᱱᱛᱟᱲᱤ', englishName: 'Santali'),
  ];

  static QuizLanguage get defaultGujarati => all.first;

  static QuizLanguage byCode(String code) =>
      all.firstWhere((l) => l.code == code, orElse: () => defaultGujarati);
}

enum QuizDifficulty {
  easy(
    label: 'સરળ',
    secondsPerQuestion: 25,
    scoreMultiplier: 1.0,
    color: Color(0xFF22C55E),
  ),
  medium(
    label: 'મધ્યમ',
    secondsPerQuestion: 20,
    scoreMultiplier: 1.25,
    color: Color(0xFFFFA000),
  ),
  hard(
    label: 'કઠિન',
    secondsPerQuestion: 12,
    scoreMultiplier: 1.6,
    color: Color(0xFFEF4444),
  );

  final String label;
  final int secondsPerQuestion;
  final double scoreMultiplier;
  final Color color;

  const QuizDifficulty({
    required this.label,
    required this.secondsPerQuestion,
    required this.scoreMultiplier,
    required this.color,
  });
}

class QuizCategory {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Color secondaryColor;

  const QuizCategory({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.secondaryColor,
  });
}

class QuizQuestion {
  final String id;
  final String categoryId;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  const QuizQuestion({
    required this.id,
    required this.categoryId,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });
}

class AnsweredRecord {
  final QuizQuestion question;
  final int? selectedIndex;
  final bool isSkipped;
  final bool timedOut;

  const AnsweredRecord({
    required this.question,
    required this.selectedIndex,
    this.isSkipped = false,
    this.timedOut = false,
  });

  bool get isCorrect => !isSkipped && !timedOut && selectedIndex == question.correctIndex;
}

class QuizResult {
  final QuizCategory category;
  final QuizDifficulty difficulty;
  final int score;
  final int correctCount;
  final int totalQuestions;
  final int maxStreak;
  final int coinsEarned;
  final bool isNewHighScore;
  final List<AnsweredRecord> records;

  const QuizResult({
    required this.category,
    required this.difficulty,
    required this.score,
    required this.correctCount,
    required this.totalQuestions,
    required this.maxStreak,
    required this.coinsEarned,
    required this.isNewHighScore,
    required this.records,
  });

  double get accuracy => totalQuestions == 0 ? 0 : correctCount / totalQuestions;
}
