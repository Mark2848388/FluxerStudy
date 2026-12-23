import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:markdown/markdown.dart' show ExtensionSet;
import 'package:flutter/material.dart';
import '../services/ai_tutor_service.dart';
class AiTutorScreen extends StatefulWidget{const AiTutorScreen({super.key});@override State<AiTutorScreen> createState()=>_AiTutorScreenState();}
class _AiTutorScreenState extends State<AiTutorScreen>{
 final service=AiTutorService();final input=TextEditingController();final scroll=ScrollController();final List<_Entry> messages=[];bool sending=false,checking=false;String? status;
 static const prompt=r'''Ты — FluxerStudy AI Tutor, доброжелательный школьный наставник. Отвечай по-русски, объясняй понятно и по шагам. Показывай формулы, ход решения и примеры. Используй Markdown: заголовки, списки, **выделения**, таблицы GitHub Markdown, короткие абзацы. Формулы записывай LaTeX в \[...\] или \(...\). Не показывай служебные символы без необходимости. Учитывай выбранный класс ученика, если он указан. Помогай готовиться к ВПР, ОГЭ и ЕГЭ. Не выдумывай факты и официальные ответы. Если данных мало, задай уточняющий вопрос.''';
 @override void dispose(){input.dispose();scroll.dispose();super.dispose();}
 Future<void> check()async{setState(()=>checking=true);try{final s=await service.checkConnection();if(mounted)setState(()=>status=s);}catch(e){if(mounted)setState(()=>status=e.toString());}finally{if(mounted)setState(()=>checking=false);}}
 Future<void> send([String? preset])async{final t=(preset??input.text).trim();if(t.isEmpty||sending)return;input.clear();setState((){messages.add(_Entry(t,true));sending=true;});move();
 try{final m=<Map<String,String>>[{'role':'system','content':prompt},for(final x in messages){'role':x.user?'user':'assistant','content':x.text}];final a=await service.reply(m);if(!mounted)return;setState(()=>messages.add(_Entry(a,false)));}
 catch(e){if(!mounted)return;setState(()=>messages.add(_Entry(e.toString(),false,true)));}
 finally{if(mounted){setState(()=>sending=false);move();}}}
 void move(){WidgetsBinding.instance.addPostFrameCallback((_){if(scroll.hasClients)scroll.animateTo(scroll.position.maxScrollExtent,duration:const Duration(milliseconds:250),curve:Curves.easeOut);});}
 @override Widget build(BuildContext context){final cs=Theme.of(context).colorScheme;return Column(children:[
 Padding(padding:const EdgeInsets.fromLTRB(14,8,8,8),child:Row(children:[Icon(Icons.auto_awesome,color:cs.primary,size:30),const SizedBox(width:10),const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('AI-наставник',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),Text('Vektor Cloud · gpt-oss-120b',style:TextStyle(fontSize:11))])),IconButton(onPressed:checking?null:check,tooltip:'Проверить Cloudflare',icon:checking?const SizedBox(width:18,height:18,child:CircularProgressIndicator(strokeWidth:2)):const Icon(Icons.cloud_sync)),IconButton(onPressed:sending?null:()=>setState(()=>messages.clear()),tooltip:'Новый диалог',icon:const Icon(Icons.add_comment_outlined))])),
 if(status!=null)Padding(padding:const EdgeInsets.symmetric(horizontal:14),child:Container(width:double.infinity,padding:const EdgeInsets.all(10),decoration:BoxDecoration(color:cs.surfaceContainerHighest,borderRadius:BorderRadius.circular(10)),child:Text(status!,style:const TextStyle(fontSize:12)))),
 Expanded(child:messages.isEmpty?_Welcome(onTap:send):ListView.builder(controller:scroll,padding:const EdgeInsets.all(14),itemCount:messages.length+(sending?1:0),itemBuilder:(c,i)=>i==messages.length?const Padding(padding:EdgeInsets.all(12),child:CircularProgressIndicator()):_Bubble(entry:messages[i]))),
 SafeArea(top:false,child:Padding(padding:const EdgeInsets.all(10),child:Row(children:[Expanded(child:TextField(controller:input,minLines:1,maxLines:5,onSubmitted:(_)=>send(),decoration:InputDecoration(hintText:'Спроси о чём-нибудь…',filled:true,border:OutlineInputBorder(borderRadius:BorderRadius.circular(24),borderSide:BorderSide.none)))),const SizedBox(width:8),IconButton.filled(onPressed:sending?null:()=>send(),icon:const Icon(Icons.arrow_upward))])))
 ]);}
}
class _Welcome extends StatelessWidget{const _Welcome({required this.onTap});final ValueChanged<String> onTap;@override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(20),children:[const Icon(Icons.school,size:48),const SizedBox(height:12),Text('Давай разберёмся вместе',textAlign:TextAlign.center,style:Theme.of(context).textTheme.headlineSmall),const SizedBox(height:8),const Text('Сначала нажми на облако вверху, чтобы проверить Worker.',textAlign:TextAlign.center),const SizedBox(height:18),... [('Объясни тему','Объясни квадратные уравнения простыми словами.'),('Помоги с задачей','Помоги решить задачу по математике пошагово.'),('Подготовка к ОГЭ','Составь короткую тренировку к ОГЭ по математике.'),('Английский','Потренируй со мной простой диалог на английском.')].map((p)=>Card(child:ListTile(title:Text(p.$1),trailing:const Icon(Icons.chevron_right),onTap:()=>onTap(p.$2))))]);}
class _Bubble extends StatelessWidget {
 const _Bubble({required this.entry});
 final _Entry entry;
 String _cleanMath(String source) {
   var s = source.replaceAll(r'\[', '').replaceAll(r'\]', '').replaceAll(r'\(', '').replaceAll(r'\)', '');
   s = s.replaceAll(r'\times', '×').replaceAll(r'\cdot', '·').replaceAll(r'\div', '÷').replaceAll(r'\neq', '≠').replaceAll(r'\leq', '≤').replaceAll(r'\geq', '≥').replaceAll(r'\pi', 'π').replaceAll(r'\sqrt', '√').replaceAll(r'\rightarrow', '→').replaceAll(r'\approx', '≈');
   s = s.replaceAllMapped(RegExp(r'\^\{([^}]+)\}'), (m) => _sup(m[1]!));
   s = s.replaceAllMapped(RegExp(r'_\{([^}]+)\}'), (m) => '_${m[1]}');
   return s;
 }
 String _sup(String v) {
   const map = {'0':'⁰','1':'¹','2':'²','3':'³','4':'⁴','5':'⁵','6':'⁶','7':'⁷','8':'⁸','9':'⁹','+':'⁺','-':'⁻','n':'ⁿ'};
   return v.split('').map((x) => map[x] ?? x).join();
 }
 @override Widget build(BuildContext context) {
   final c = Theme.of(context).colorScheme;
   final color = entry.error ? c.onErrorContainer : entry.user ? c.onPrimaryContainer : c.onSurface;
   final content = _cleanMath(entry.text);
   return Align(
     alignment: entry.user ? Alignment.centerRight : Alignment.centerLeft,
     child: Container(
       constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .90),
       margin: const EdgeInsets.symmetric(vertical: 6),
       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
       decoration: BoxDecoration(
         color: entry.error ? c.errorContainer : entry.user ? c.primaryContainer : c.surfaceContainerHighest,
         borderRadius: BorderRadius.only(
           topLeft: const Radius.circular(20), topRight: const Radius.circular(20),
           bottomLeft: Radius.circular(entry.user ? 20 : 5), bottomRight: Radius.circular(entry.user ? 5 : 20),
         ),
       ),
       child: entry.user || entry.error
         ? SelectableText(content, style: TextStyle(color: color, height: 1.5, fontSize: 15))
         : MarkdownBody(
             data: content,
             selectable: true,
             extensionSet: ExtensionSet.gitHubWeb,
             styleSheet: MarkdownStyleSheet(
               p: TextStyle(color: color, height: 1.55, fontSize: 15),
               h1: TextStyle(color: color, fontSize: 21, fontWeight: FontWeight.w800),
               h2: TextStyle(color: color, fontSize: 19, fontWeight: FontWeight.w700),
               h3: TextStyle(color: color, fontSize: 17, fontWeight: FontWeight.w700),
               strong: TextStyle(color: color, fontWeight: FontWeight.w800),
               em: TextStyle(color: color, fontStyle: FontStyle.italic),
               code: TextStyle(color: c.tertiary, backgroundColor: c.surface, fontFamily: 'monospace'),
               codeblockDecoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(12)),
               blockquoteDecoration: BoxDecoration(color: c.surface, border: Border(left: BorderSide(color: c.primary, width: 3))),
               tableHead: TextStyle(color: color, fontWeight: FontWeight.w800),
               tableBody: TextStyle(color: color, height: 1.4),
               tableBorder: TableBorder.all(color: c.outlineVariant, borderRadius: BorderRadius.circular(8)),
               tableCellsPadding: const EdgeInsets.all(9),
               horizontalRuleDecoration: BoxDecoration(border: Border(top: BorderSide(color: c.outlineVariant))),
             ),
           ),
     ),
   );
 }
}
class _Entry{const _Entry(this.text,this.user,[this.error=false]);final String text;final bool user,error;}
