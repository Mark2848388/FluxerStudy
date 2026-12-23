import 'package:shared_preferences/shared_preferences.dart';

class ProgressService {
  static const _lessonsKey = 'completed_lessons_v1';
  static const _quizzesKey = 'completed_quizzes_v1';
  static const _correctKey = 'correct_answers_v1';
  static const _answeredKey = 'answered_questions_v1';

  Future<Set<String>> completedLessons() async =>
      (await SharedPreferences.getInstance()).getStringList(_lessonsKey)?.toSet() ?? <String>{};

  Future<int> completedQuizzes() async =>
      (await SharedPreferences.getInstance()).getInt(_quizzesKey) ?? 0;

  Future<(int, int)> answerStats() async {
    final p = await SharedPreferences.getInstance();
    return (p.getInt(_correctKey) ?? 0, p.getInt(_answeredKey) ?? 0);
  }

  Future<void> markLesson(String id) async {
    final p = await SharedPreferences.getInstance();
    final values = p.getStringList(_lessonsKey) ?? <String>[];
    if (!values.contains(id)) {
      values.add(id);
      await p.setStringList(_lessonsKey, values);
    }
  }

  Future<void> recordQuiz({required int correct, required int total}) async {
    final p = await SharedPreferences.getInstance();
    await p.setInt(_quizzesKey, (p.getInt(_quizzesKey) ?? 0) + 1);
    await p.setInt(_correctKey, (p.getInt(_correctKey) ?? 0) + correct);
    await p.setInt(_answeredKey, (p.getInt(_answeredKey) ?? 0) + total);
  }
}
