import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.onToggleTheme});
  final VoidCallback onToggleTheme;
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(22), children: [
    Text('Профиль', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
    const SizedBox(height: 22),
    const Center(child: CircleAvatar(radius: 42, child: Icon(Icons.person, size: 42))),
    const SizedBox(height: 12), const Center(child: Text('Мой профиль', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20))),
    const Center(child: Text('Твой путь к знаниям начинается здесь.')),
    const SizedBox(height: 28),
    Card(child: ListTile(leading: const Icon(Icons.palette_outlined), title: const Text('Сменить тему'), subtitle: const Text('Светлая / тёмная'), trailing: const Icon(Icons.chevron_right), onTap: onToggleTheme)),
    const Card(child: ListTile(leading: Icon(Icons.emoji_events_outlined), title: Text('Достижения'), subtitle: Text('Система достижений скоро появится'))),
    const Card(child: ListTile(leading: Icon(Icons.info_outline), title: Text('О приложении'), subtitle: Text('FluxerStudy · 1.0.0 · ORVYN Labs'))),
  ]);
}
