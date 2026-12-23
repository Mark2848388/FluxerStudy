import 'package:flutter/material.dart';
import '../data/study_data.dart';
import '../services/progress_service.dart';
import 'subject_detail_screen.dart';
import 'quiz_screen.dart';
class HomeScreen extends StatefulWidget{
 const HomeScreen({super.key,required this.onOpenTutor});final VoidCallback onOpenTutor;
 @override State<HomeScreen> createState()=>_HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen>{
 final p=ProgressService();int lessons=0,quizzes=0,correct=0,answered=0;
 @override void initState(){super.initState();load();}
 Future<void> load()async{final d=await p.completedLessons();final q=await p.completedQuizzes();final a=await p.answerStats();if(mounted)setState((){lessons=d.length;quizzes=q;correct=a.$1;answered=a.$2;});}
 @override Widget build(BuildContext context){final cs=Theme.of(context).colorScheme;final s=studySubjects.first;return ListView(padding:const EdgeInsets.all(22),children:[
 const Text('ORVYN Labs',style:TextStyle(fontSize:12,fontWeight:FontWeight.w600)),const SizedBox(height:6),Text('FluxerStudy',style:Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight:FontWeight.w800)),const SizedBox(height:24),Text('Привет! 👋',style:Theme.of(context).textTheme.titleLarge),const Text('Сегодня — хороший день, чтобы узнать что-то новое.'),
 const SizedBox(height:20),Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(gradient:LinearGradient(colors:[cs.primary,cs.tertiary]),borderRadius:BorderRadius.circular(22)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('Твой прогресс',style:TextStyle(color:Colors.white70)),Text('$lessons уроков завершено',style:const TextStyle(color:Colors.white,fontSize:23,fontWeight:FontWeight.bold)),Text('$quizzes тестов · $correct из $answered верных',style:const TextStyle(color:Colors.white))])),
 const SizedBox(height:22),Text('Продолжить обучение',style:Theme.of(context).textTheme.titleLarge),
 Card(child:ListTile(leading:Icon(s.icon),title:Text(s.title),subtitle:Text(s.subtitle),trailing:const Icon(Icons.chevron_right),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>SubjectDetailScreen(subject:s))))),
 Card(child:ListTile(leading:const Icon(Icons.quiz),title:const Text('Быстрая практика'),subtitle:const Text('Смешанный тест'),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>QuizScreen(title:'Смешанная тренировка',questions:allQuestions))))),
 Card(child:ListTile(leading:const Icon(Icons.psychology),title:const Text('AI-наставник'),subtitle:const Text('Задай вопрос своему ИИ'),onTap:widget.onOpenTutor))
 ]);}
}
