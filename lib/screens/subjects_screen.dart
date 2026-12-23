import 'package:flutter/material.dart';
import '../data/study_data.dart';
import 'subject_detail_screen.dart';
class SubjectsScreen extends StatelessWidget{
 const SubjectsScreen({super.key});
 @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(22),children:[
 Text('Предметы',style:Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight:FontWeight.w800)),const SizedBox(height:8),const Text('Открой урок, изучи тему и закрепи знания тестом.'),const SizedBox(height:18),
 ...studySubjects.map((s)=>Padding(padding:const EdgeInsets.only(bottom:10),child:Card(child:ListTile(leading:CircleAvatar(child:Icon(s.icon)),title:Text(s.title),subtitle:Text('${s.subtitle} · ${s.lessons.length} урока'),trailing:const Icon(Icons.chevron_right),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>SubjectDetailScreen(subject:s)))))))
 ]);}
