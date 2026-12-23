import 'package:flutter/material.dart';
import '../services/progress_service.dart';
class ProfileScreen extends StatefulWidget{
 const ProfileScreen({super.key,required this.onToggleTheme});final VoidCallback onToggleTheme;
 @override State<ProfileScreen> createState()=>_ProfileScreenState();
}
class _ProfileScreenState extends State<ProfileScreen>{
 final p=ProgressService();int lessons=0,quizzes=0,correct=0,answered=0;
 @override void initState(){super.initState();load();}
 Future<void> load()async{final l=await p.completedLessons();final q=await p.completedQuizzes();final s=await p.answerStats();if(mounted)setState((){lessons=l.length;quizzes=q;correct=s.$1;answered=s.$2;});}
 @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(22),children:[
 Text('Профиль',style:Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight:FontWeight.w800)),const SizedBox(height:22),const Center(child:CircleAvatar(radius:42,child:Icon(Icons.person,size:42))),const SizedBox(height:12),const Center(child:Text('Мой профиль',style:TextStyle(fontWeight:FontWeight.bold,fontSize:20))),const Center(child:Text('Прогресс сохраняется на устройстве.')),
 const SizedBox(height:24),Card(child:Padding(padding:const EdgeInsets.all(16),child:Row(children:[Expanded(child:_Stat('$lessons','Уроков')),Expanded(child:_Stat('$quizzes','Тестов')),Expanded(child:_Stat('$correct/$answered','Верно'))]))),
 const SizedBox(height:16),Card(child:ListTile(leading:const Icon(Icons.palette_outlined),title:const Text('Сменить тему'),subtitle:const Text('Светлая / тёмная'),onTap:widget.onToggleTheme)),const Card(child:ListTile(leading:Icon(Icons.info_outline),title:Text('О приложении'),subtitle:Text('FluxerStudy 1.2 · ORVYN Labs')))
 ]);}
class _Stat extends StatelessWidget{const _Stat(this.value,this.label);final String value,label;@override Widget build(BuildContext context)=>Column(children:[Text(value,style:Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.bold)),Text(label,style:const TextStyle(fontSize:12))]);}
