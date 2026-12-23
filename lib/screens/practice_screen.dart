import 'package:flutter/material.dart';

class PracticeScreen extends StatefulWidget {
  const PracticeScreen({super.key});
  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}
class _PracticeScreenState extends State<PracticeScreen> {
  int question = 0, score = 0;
  bool answered = false;
  final questions = const [( 'Сколько будет 7 × 8?', ['54', '56', '64', '48'], 1), ('Чему равна сумма углов треугольника?', ['90°', '180°', '270°', '360°'], 1), ('Сколько будет 144 ÷ 12?', ['10', '11', '12', '14'], 2)];
  void choose(int i) {
    if (answered) return;
    setState(() { answered = true; if (i == questions[question].$3) score++; });
  }
  void next() => setState(() { if (question < questions.length - 1) { question++; answered = false; } else { question = 0; score = 0; answered = false; } });
  @override
  Widget build(BuildContext context) {
    final q = questions[question];
    final cs = Theme.of(context).colorScheme;
    return ListView(padding: const EdgeInsets.all(22), children: [
      Text('Практика', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
      const SizedBox(height: 6), const Text('Небольшая тренировка для разминки.'),
      const SizedBox(height: 24),
      LinearProgressIndicator(value: (question + 1) / questions.length, minHeight: 7, borderRadius: BorderRadius.circular(8)),
      const SizedBox(height: 12), Text('Вопрос ${question + 1} из ${questions.length} · Верно: $score', style: TextStyle(color: cs.onSurfaceVariant)),
      const SizedBox(height: 24), Text(q.$1, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
      const SizedBox(height: 20),
      ...List.generate(q.$2.length, (i) => Padding(padding: const EdgeInsets.only(bottom: 10), child: OutlinedButton(onPressed: () => choose(i), style: OutlinedButton.styleFrom(padding: const EdgeInsets.all(17), alignment: Alignment.centerLeft, side: BorderSide(color: answered && i == q.$3 ? Colors.green : cs.outlineVariant)), child: Row(children: [Expanded(child: Text(q.$2[i])), if (answered && i == q.$3) const Icon(Icons.check_circle, color: Colors.green)])))),
      if (answered) ...[const SizedBox(height: 8), Text(q.$3 >= 0 ? 'Ответ принят.' : '', style: const TextStyle(fontWeight: FontWeight.w600)), FilledButton(onPressed: next, child: Text(question == questions.length - 1 ? 'Начать заново' : 'Следующий вопрос'))],
    ]);
  }
}
