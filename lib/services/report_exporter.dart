import '../localization/app_strings.dart';
import '../models/quiz_models.dart';

/// Builds a printable A4 HTML or plain-text test report for any completed quiz round.
/// Zero third-party dependencies required.
class ReportExporter {
  static String buildTextReport(QuizResult result, AppStrings s) {
    final now = DateTime.now();
    final dateStr =
        '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year} '
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    final accPct = (result.accuracy * 100).round();

    final buf = StringBuffer()
      ..writeln('====================================')
      ..writeln('${s.appTitle} — ${s.topBadge}')
      ..writeln('====================================')
      ..writeln('Subject : ${s.categoryTitle(result.category.id, result.category.title)}')
      ..writeln('Level   : ${s.difficultyLabel(result.difficulty.name)}')
      ..writeln('Date    : $dateStr')
      ..writeln('Score   : ${result.score}  |  ${s.correctAns}: ${result.correctCount}/${result.totalQuestions} ($accPct%)')
      ..writeln('====================================')
      ..writeln();

    for (var i = 0; i < result.records.length; i++) {
      final rec = result.records[i];
      final q = rec.question;
      final status = rec.isCorrect
          ? '✅'
          : rec.isSkipped
              ? '⏭️'
              : rec.timedOut
                  ? '⏱️'
                  : '❌';
      buf.writeln('${i + 1}. $status ${q.question}');
      for (var j = 0; j < q.options.length; j++) {
        final mark = j == q.correctIndex ? '  [✔]' : (j == rec.selectedIndex ? '  [✖]' : '');
        buf.writeln('   ${s.optLetters[j]}) ${q.options[j]}$mark');
      }
      buf.writeln('   💡 ${q.explanation}');
      buf.writeln();
    }

    return buf.toString();
  }
}
