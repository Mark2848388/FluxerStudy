import 'package:flutter/material.dart';

class SubjectsScreen extends StatelessWidget {
  const SubjectsScreen({super.key});
  static const subjects = [('Математика', 'Алгебра, геометрия и задачи', Icons.calculate_outlined), ('Русский язык', 'Правила, орфография и практика', Icons.translate), ('Физика', 'Законы и решение задач', Icons.science_outlined), ('История', 'События, даты и личности', Icons.account_balance_outlined), ('Биология', 'Живые системы и природа', Icons.eco_outlined), ('Английский язык', 'Слова, грамматика и диалоги', Icons.language)];
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(22), children: [
    Text('Предметы', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
    const SizedBox(height: 6), const Text('Выбери направление для занятий.'),
    const SizedBox(height: 20),
    ...subjects.map((s) => Card(child: ListTile(leading: CircleAvatar(child: Icon(s.$3)), title: Text(s.$1, style: const TextStyle(fontWeight: FontWeight.w700)), subtitle: Text(s.$2), trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16), onTap: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Раздел «${s.$1}» будет добавлен следующим этапом.')))))),
  ]);
}
