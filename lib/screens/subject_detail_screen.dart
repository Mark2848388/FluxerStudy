import 'package:flutter/material.dart';
import '../data/study_data.dart';
import '../services/progress_service.dart';
import 'lesson_screen.dart';
import 'quiz_screen.dart';
class SubjectDetailScreen extends StatefulWidget{
 const SubjectDetailScreen({super.key,required this.subject});final StudySubject subject;
 @override State<SubjectDetailScreen> createState()=>_SubjectDetailScreenState();
}
class _SubjectDetailScreenState extends State<SubjectDetailScreen>{
 final progress=ProgressService();Set<String> done={};
 @override void initState(){super.initState();load();}
 Future<void> load()async{final d=await progress.completedLessons();if(mounted)setState(()=>done=d);}
 @override Widget build(BuildContext context){
  final s=widget.subject;final cs=Theme.of(context).colorScheme;
  final count=s.lessons.where((l)=>done.contains('${s.id}:${l.title}')).length;
  return Scaffold(appBar:AppBar(title:Text(s.title)),body:ListView(padding:const EdgeInsets.all(20),children:[
   Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(color:cs.primaryContainer,borderRadius:BorderRadius.circular(20)),child:Row(children:[Icon(s.icon,size:40,color:cs.onPrimaryContainer),const SizedBox(width:14),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(s.title,style:TextStyle(fontSize:22,fontWeight:FontWeight.bold,color:cs.onPrimaryContainer)),Text(s.subtitle,style:TextStyle(color:cs.onPrimaryContainer))]))])),
   const SizedBox(height:18),Text('Прогресс: $count из ${s.lessons.length} уроков'),const SizedBox(height:8),LinearProgressIndicator(value:s.lessons.isEmpty?0:count/s.lessons.length),const SizedBox(height:20),Text('Уроки',style:Theme.of(context).textTheme.titleLarge),
   ...s.lessons.map((lesson){final isDone=done.contains('${s.id}:${lesson.title}');return Card(child:ListTile(leading:CircleAvatar(child:Icon(isDone?Icons.check:Icons.menu_book)),title:Text(lesson.title),subtitle:Text('${lesson.duration} · ${lesson.sections.length} раздела'),trailing:const Icon(Icons.chevron_right),onTap:()async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>LessonScreen(subject:s,lesson:lesson)));await load();}));}),
   const SizedBox(height:12),FilledButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>QuizScreen(title:'Тест: ${s.title}',questions:s.lessons.expand((l)=>l.questions).toList()))),icon:const Icon(Icons.quiz),label:const Text('Проверить знания'))
  ]));
 }
}
