import 'package:flutter_test/flutter_test.dart';
import 'package:gujarati_quiz_game/data/quiz_data.dart';
import 'package:gujarati_quiz_game/main.dart';

void main() {
  test('All 220 quiz questions have valid options, unique IDs, and correctIndex', () {
    expect(QuizData.categories.length, 15);
    expect(QuizData.allQuestions.length, 220);
    final ids = QuizData.allQuestions.map((q) => q.id).toSet();
    expect(ids.length, 220);
    for (final q in QuizData.allQuestions) {
      expect(q.options.length, 4, reason: 'Question ${q.id} must have 4 options');
      expect(
        q.correctIndex >= 0 && q.correctIndex < 4,
        isTrue,
        reason: 'Question ${q.id} has invalid correctIndex',
      );
      expect(q.explanation.isNotEmpty, isTrue);
    }
  });

  test('Non-repeating round selection avoids seen questions', () {
    final round1 = QuizData.getQuestionsForRound(categoryId: 'gujarat', limit: 10);
    final seen = round1.map((q) => q.id).toSet();
    final round2 = QuizData.getQuestionsForRound(
      categoryId: 'gujarat',
      seenIds: seen,
      limit: 10,
    );
    final overlap = round2.where((q) => seen.contains(q.id)).length;
    expect(overlap, 0);
  });

  testWidgets('Home screen shows Gujarati title and starts quiz', (tester) async {
    await tester.pumpWidget(const GujaratiQuizApp());
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('જ્ઞાન કસોટી'), findsOneWidget);
    expect(find.text('મિક્સ ચેલેન્જ'), findsOneWidget);
    expect(find.text('ગુજરાત દર્શન'), findsOneWidget);

    await tester.tap(find.text('મિક્સ ચેલેન્જ'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('પ્રશ્ન 1/10'), findsOneWidget);
    expect(find.text('50 : 50'), findsOneWidget);
  });
}
