import 'package:flutter/material.dart';
import '../data/study_data.dart';
import '../services/progress_service.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key,required this.title,required this.questions});
  final String title;
  final List<StudyQuestion> questions;
  @override
  State<QuizScreen> createState()=>_QuizScreenState();
}
class _QuizScreenState extends State<QuizScreen>{
  int _index=0,_score=0,_selected=-1;
  bool _finished=false,_saved=false;
  Future<void> _next() async {
    if(_selected<0)return;
    if(_selected==widget.questions[_index].correct)_score++;
    if(_index<widget.questions.length-1){setState(()=>{_index++,_selected=-1});}
    else{
      setState(()=>_finished=true);
      if(!_saved){_saved=true;await ProgressService().recordQuiz(correct:_score,total:widget.questions.length);}
    }
  }
  @override
  Widget build(BuildContext context){
    final cs=Theme.of(context).colorScheme;
    if(widget.questions.isEmpty)return Scaffold(appBar:AppBar(title:Text(widget.title)),body:const Center(child:Text('Для этой темы пока нет вопросов.')));
    if(_finished)return Scaffold(appBar:AppBar(title:Text(widget.title)),body:Center(child:Padding(padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[
      Icon(Icons.emoji_events_rounded,size:64,color:cs.primary),const SizedBox(height:16),
      Text('Тест завершён!',style:Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight:FontWeight.bold)),
      const SizedBox(height:8),Text('Правильных ответов: $_score из ${widget.questions.length}',style:Theme.of(context).textTheme.titleLarge),
      const SizedBox(height:18),LinearProgressIndicator(value:_score/widget.questions.length,minHeight:9),
      const SizedBox(height:24),FilledButton(onPressed:()=>Navigator.pop(context),child:const Text('Вернуться к уроку'))
    ]))));
    final q=widget.questions[_index];
    return Scaffold(appBar:AppBar(title:Text(widget.title)),body:ListView(padding:const EdgeInsets.all(20),children:[
      LinearProgressIndicator(value:(_index+1)/widget.questions.length,minHeight:7,borderRadius:BorderRadius.circular(8)),
      const SizedBox(height:12),Text('Вопрос ${_index+1} из ${widget.questions.length}'),
      const SizedBox(height:22),Text(q.text,style:Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight:FontWeight.bold)),
      const SizedBox(height:18),
      ...List.generate(q.options.length,(i)=>Padding(padding:const EdgeInsets.only(bottom:9),child( child: RadioListTile<int>(value:i,groupValue:_selected, onChanged:(v)=>setState(()=>_selected=v??-1),title:Text(q.options[i]),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(14)),tileColor:_selected==i?cs.secondaryContainer:null)))),
      if(_selected>=0)...[const SizedBox(height:10),Container(padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:cs.surfaceContainerHighest,borderRadius:BorderRadius.circular(14)),child:Text(q.explanation,style:const TextStyle(height:1.4)))],
      const SizedBox(height:18),FilledButton(onPressed:_selected<0?null:_next,child:Text(_index==widget.questions.length-1?'Завершить тест':'Следующий вопрос'))
    ]));
  }
}
