import 'package:flutter/material.dart';
import '../data/study_data.dart';
import '../services/progress_service.dart';
class QuizScreen extends StatefulWidget {
 const QuizScreen({super.key,required this.title,required this.questions});
 final String title; final List<StudyQuestion> questions;
 @override State<QuizScreen> createState()=>_QuizScreenState();
}
class _QuizScreenState extends State<QuizScreen>{
 int index=0,score=0,selected=-1; bool finished=false,saved=false;
 Future<void> next()async{
  if(selected<0)return;
  if(selected==widget.questions[index].correct)score++;
  if(index<widget.questions.length-1){setState((){index++;selected=-1;});}
  else{setState(()=>finished=true);if(!saved){saved=true;await ProgressService().recordQuiz(correct:score,total:widget.questions.length);}}
 }
 @override Widget build(BuildContext context){
  final cs=Theme.of(context).colorScheme;
  if(widget.questions.isEmpty)return Scaffold(appBar:AppBar(title:Text(widget.title)),body:const Center(child:Text('Вопросов пока нет.')));
  if(finished)return Scaffold(appBar:AppBar(title:Text(widget.title)),body:Center(child:Padding(padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[Icon(Icons.emoji_events,size:64,color:cs.primary),const SizedBox(height:16),Text('Тест завершён!',style:Theme.of(context).textTheme.headlineMedium),Text('Правильных ответов: $score из ${widget.questions.length}'),const SizedBox(height:20),LinearProgressIndicator(value:score/widget.questions.length),const SizedBox(height:24),FilledButton(onPressed:()=>Navigator.pop(context),child:const Text('Вернуться'))]))));
  final q=widget.questions[index];
  return Scaffold(appBar:AppBar(title:Text(widget.title)),body:ListView(padding:const EdgeInsets.all(20),children:[
   LinearProgressIndicator(value:(index+1)/widget.questions.length,minHeight:7),const SizedBox(height:12),Text('Вопрос ${index+1} из ${widget.questions.length}'),const SizedBox(height:22),Text(q.text,style:Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight:FontWeight.bold)),const SizedBox(height:18),
   ...List.generate(q.options.length,(i)=>Padding(padding:const EdgeInsets.only(bottom:8),child:RadioListTile<int>(value:i,groupValue:selected,onChanged:(v)=>setState(()=>selected=v??-1),title:Text(q.options[i]),tileColor:selected==i?cs.secondaryContainer:null,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(14))))),
   if(selected>=0)Container(padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:cs.surfaceContainerHighest,borderRadius:BorderRadius.circular(12)),child:Text(q.explanation)),
   const SizedBox(height:18),FilledButton(onPressed:selected<0?null:next,child:Text(index==widget.questions.length-1?'Завершить тест':'Следующий вопрос'))
  ]));
 }
}
