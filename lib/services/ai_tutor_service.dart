import 'dart:convert';
import 'package:http/http.dart' as http;
class AiTutorService{
 static const String base='https://throbbing-grass-315c.claudebote8.workers.dev';
 static const String endpoint='$base/chat/completions';
 static const String model='openai/gpt-oss-120b';
 Future<String> checkConnection()async{
  try{final r=await http.get(Uri.parse(base)).timeout(const Duration(seconds:15));if(r.statusCode!=200)throw AiTutorException('Cloudflare вернул HTTP ${r.statusCode}.');final d=jsonDecode(utf8.decode(r.bodyBytes));if(d is Map&&d['ok']==true){final k=d['keys'];if(k is num&&k<1)throw const AiTutorException('Worker доступен, но секрет GROQ_KEYS или GROQ_KEY не настроен.');return 'Worker доступен. Ключей Groq: ${k??"неизвестно"}.';}return 'Worker отвечает, но формат статуса отличается от ожидаемого.';}on AiTutorException{rethrow;}catch(e){throw AiTutorException('Не удалось подключиться к Worker: $e');}
 }
 Future<String> reply(List<Map<String,String>> messages)async{
  late http.Response r;try{r=await http.post(Uri.parse(endpoint),headers:const {'Content-Type':'application/json'},body:jsonEncode({'model':model,'max_tokens':1400,'stream':false,'messages':messages})).timeout(const Duration(seconds:100));}catch(e){throw AiTutorException('Сетевая ошибка при обращении к Cloudflare: $e');}
  final body=utf8.decode(r.bodyBytes);if(r.statusCode<200||r.statusCode>=300){var detail=body;try{final d=jsonDecode(body);if(d is Map)detail=(d['error']??d['message']??body).toString();}catch(_){}if(detail.length>240)detail=detail.substring(0,240);throw AiTutorException('Worker HTTP ${r.statusCode}: $detail');}
  dynamic data;try{data=jsonDecode(body);}catch(_){throw const AiTutorException('Worker вернул не JSON. Проверь адрес Worker.');}
  if(data is! Map)throw const AiTutorException('Неожиданный ответ Worker.');final choices=data['choices'];if(choices is! List||choices.isEmpty)throw AiTutorException('В ответе Worker нет choices: ${body.length>200?body.substring(0,200):body}');
  final msg=choices.first is Map?choices.first['message']:null;final c=msg is Map?msg['content']:null;if(c is String&&c.trim().isNotEmpty)return c.trim();if(c is List){final t=c.whereType<Map>().map((x)=>x['text']?.toString()??'').join('\n').trim();if(t.isNotEmpty)return t;}throw const AiTutorException('ИИ вернул пустой ответ.');
 }
}
class AiTutorException implements Exception{const AiTutorException(this.message);final String message;@override String toString()=>message;}
