import 'package:flutter/material.dart';
import '../data/study_data.dart';
import '../services/progress_service.dart';
import 'quiz_screen.dart';

class LessonScreen extends StatelessWidget {
  const LessonScreen({super.key,required this.subject,required this.lesson});
  final StudySubject subject;
  final StudyLesson lesson;
  @override
  Widget build(BuildContext context) {
    final cs=Theme.of(context).colorScheme;
    return Scaffold(
      appBar:AppBar(title:Text(lesson.title)),
      body:ListView(padding:const EdgeInsets.all(20),children:[
        Row(children:[Icon(subject.icon,color:cs.primary),const SizedBox(width:8),Text(subject.title,style:TextStyle(color:cs.onSurfaceVariant)),const Spacer(),const Icon(Icons.schedule,size:16),const SizedBox(width:4),Text(lesson.duration)]),
        const SizedBox(height:20),
        Text(lesson.title,style:Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight:FontWeight.bold)),
        const SizedBox(height:18),
        ...lesson.sections.asMap().entries.map((e)=>Padding(padding:const EdgeInsets.only(bottom:18),child:Card(child:Padding(padding:const EdgeInsets.all(18),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text('${e.key+1}. ${e.value.heading}',style:Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight:FontWeight.bold)),
          const SizedBox(height:10),Text(e.value.body,style:const TextStyle(height:1.55)),
          if(e.value.example!=null)...[const SizedBox(height:12),Container(width:double.infinity,padding:const EdgeInsets.all(13),decoration:BoxDecoration(color:cs.secondaryContainer,borderRadius:BorderRadius.circular(12)),child:Text('Пример: ${e.value.example}',style:TextStyle(color:cs.onSecondaryContainer,height:1.4)))]
        ]))))),
        FilledButton.icon(onPressed:() async {
          await ProgressService().markLesson('${subject.id}:${lesson.title}');
          if(!context.mounted)return;
          await Navigator.push(context,MaterialPageRoute(builder:(_)=>QuizScreen(title:'Проверка: ${lesson.title}',questions:lesson.questions)));
        },icon:const Icon(Icons.check_circle_outline),label:const Text('Я изучил тему — пройти тест')),
        const SizedBox(height:20),
      ]),
    );
  }
}
