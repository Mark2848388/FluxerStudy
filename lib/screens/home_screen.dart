import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onOpenTutor});
  final VoidCallback onOpenTutor;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListView(padding: const EdgeInsets.all(22), children: [
      Row(children: [Container(width: 42, height: 42, decoration: BoxDecoration(color: cs.primary, borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.auto_awesome, color: Colors.white)), const SizedBox(width: 12), const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('ORVYN Labs', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)), Text('FluxerStudy', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800))]), const Spacer(), IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none_rounded))]),
      const SizedBox(height: 28),
      Text('Привет! 👋', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
      const SizedBox(height: 6),
      Text('Учись в своём темпе. Каждый день.', style: TextStyle(color: cs.onSurfaceVariant)),
      const SizedBox(height: 22),
      Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(gradient: LinearGradient(colors: [cs.primary, cs.tertiary]), borderRadius: BorderRadius.circular(24)), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Твой прогресс', style: TextStyle(color: Colors.white70)), SizedBox(height: 8), Text('Начни с малого', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)), SizedBox(height: 6), Text('Реши несколько заданий и создай полезную привычку.', style: TextStyle(color: Colors.white))])),
      const SizedBox(height: 24),
      Text('Продолжить обучение', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      _ActionTile(icon: Icons.calculate_outlined, title: 'Математика', subtitle: 'Тренировка · 5 минут', onTap: () {}),
      _ActionTile(icon: Icons.psychology_outlined, title: 'AI-наставник', subtitle: 'Задай вопрос своему ИИ', onTap: onOpenTutor),
      const SizedBox(height: 20),
      Text('Твоя цель — не идеальность, а прогресс.', style: TextStyle(color: cs.onSurfaceVariant, fontStyle: FontStyle.italic)),
    ]);
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({required this.icon, required this.title, required this.subtitle, required this.onTap});
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Card(child: ListTile(contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), leading: CircleAvatar(child: Icon(icon)), title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)), subtitle: Text(subtitle), trailing: const Icon(Icons.chevron_right), onTap: onTap));
}
