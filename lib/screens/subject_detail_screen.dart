import 'package:flutter/material.dart';
import '../data/study_data.dart';
import '../services/progress_service.dart';
import 'lesson_screen.dart';
import 'quiz_screen.dart';

class SubjectDetailScreen extends StatefulWidget {
  const SubjectDetailScreen({super.key, required this.subject});
  final StudySubject subject;
  @override
  State<SubjectDetailScreen> createState() => _SubjectDetailScreenState();
}

class _SubjectDetailScreenState extends State<SubjectDetailScreen> {
  final _progress = ProgressService();
  Set<String> _done = {};
  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final done = await _progress.completedLessons();
    if (mounted) setState(() => _done = done);
  }
  @override
  Widget build(BuildContext context) {
    final s = widget.subject;
    final cs = Theme.of(context).colorScheme;
    final count = s.lessons.where((l) => _done.contains('${s.id}:${l.title}')).length;
    return Scaffold(
      appBar: AppBar(title: Text(s.title)),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(22)), child: Row(children: [Icon(s.icon,size:42,color:cs.onPrimaryContainer),const SizedBox(width:16),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(s.title,style:TextStyle(fontSize:22,fontWeight:FontWeight.bold,color:cs.onPrimaryContainer)),Text(s.subtitle,style:TextStyle(color:cs.onPrimaryContainer))]))])),
        const SizedBox(height:18),
        Text('Прогресс: $count из ${s.lessons.length} уроков',style:Theme.of(context).textTheme.titleMedium),
        const SizedBox(height:8),
        LinearProgressIndicator(value:s.lessons.isEmpty?0:count/s.lessons.length,minHeight:7,borderRadius:BorderRadius.circular(8)),
        const SizedBox(height:22),
        Text('Уроки',style:Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.bold)),
        const SizedBox(height:10),
        ...s.lessons.asMap().entries.map((entry) {
          final lesson=entry.value; final id='${s.id}:${lesson.title}'; final done=_done.contains(id);
          return Padding(padding:const EdgeInsets.only(bottom:10),child:Card(child:ListTile(leading:CircleAvatar(child:Icon(done?Icons.check:Icons.play_lesson_outlined)),title:Text(lesson.title,style:const TextStyle(fontWeight:FontWeight.w700)),subtitle:Text('${lesson.duration} · ${lesson.sections.length} раздела'),trailing:const Icon(Icons.chevron_right),onTap:() async { await Navigator.push(context,MaterialPageRoute(builder:(_)=>LessonScreen(subject:s,lesson:lesson))); await _load(); })));
        }),
        const SizedBox(height:12),
        FilledButton.icon(onPressed:() => Navigator.push(context,MaterialPageRoute(builder:(_)=>QuizScreen(title:'Тест: ${s.title}',questions:s.lessons.expand((l)=>l.questions).toList())),icon:const Icon(Icons.quiz_outlined),label:const Text('Проверить знания')),
      ]),
    );
  }
}
