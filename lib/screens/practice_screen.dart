import 'package:flutter/material.dart';
import '../data/study_data.dart';
import 'quiz_screen.dart';
class PracticeScreen extends StatelessWidget{
 const PracticeScreen({super.key});
 @override Widget build(BuildContext context){final cs=Theme.of(context).colorScheme;return ListView(padding:const EdgeInsets.all(22),children:[
 Text('Практика',style:Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight:FontWeight.w800)),const SizedBox(height:8),const Text('Решай тесты, получай объяснения и отслеживай результат.'),const SizedBox(height:18),
 Container(padding:const EdgeInsets.all(18),decoration:BoxDecoration(color:cs.primaryContainer,borderRadius:BorderRadius.circular(20)),child:Row(children:[Icon(Icons.bolt,size:36,color:cs.onPrimaryContainer),const SizedBox(width:12),Expanded(child:Text('Смешанная тренировка · разные предметы',style:TextStyle(color:cs.onPrimaryContainer,fontWeight:FontWeight.w600)))])),
 const SizedBox(height:12),FilledButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>QuizScreen(title:'Смешанная тренировка',questions:allQuestions))),icon:const Icon(Icons.play_arrow),label:const Text('Начать тренировку')),const SizedBox(height:22),Text('По предметам',style:Theme.of(context).textTheme.titleLarge),
 ...studySubjects.map((s)=>Card(child:ListTile(leading:CircleAvatar(child:Icon(s.icon)),title:Text(s.title),subtitle:Text('${s.lessons.fold<int>(0,(n,l)=>n+l.questions.length)} вопросов'),trailing:const Icon(Icons.chevron_right),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>QuizScreen(title:'Тренировка: ${s.title}',questions:s.lessons.expand((l)=>l.questions).toList()))))))
 ]);}}
