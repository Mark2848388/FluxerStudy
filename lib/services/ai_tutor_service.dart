import 'dart:convert';
import 'package:http/http.dart' as http;

/// Client for the user's Vektor Cloud 5 OpenAI-compatible Worker.
/// Upstream provider keys stay on Cloudflare and are never bundled in the APK.
class AiTutorService {
  static const String _endpoint =
      'https://throbbing-grass-315c.claudebote8.workers.dev/chat/completions';
  static const String _model = 'openai/gpt-oss-120b';

  Future<String> reply(List<Map<String, String>> messages) async {
    final response = await http
        .post(
          Uri.parse(_endpoint),
          headers: const {'Content-Type': 'application/json'},
          body: jsonEncode({
            'model': _model,
            'max_tokens': 1400,
            'stream': false,
            'messages': messages,
          }),
        )
        .timeout(const Duration(seconds: 90));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AiTutorException(
        'Сервер ИИ вернул ошибку ${response.statusCode}. Попробуй ещё раз чуть позже.',
      );
    }

    final data = jsonDecode(utf8.decode(response.bodyBytes));
    if (data is! Map<String, dynamic>) {
      throw const AiTutorException('Получен неожиданный ответ от ИИ.');
    }
    final choices = data['choices'];
    if (choices is! List || choices.isEmpty) {
      throw const AiTutorException('ИИ не вернул ответ. Попробуй переформулировать вопрос.');
    }
    final message = choices.first is Map ? choices.first['message'] : null;
    final content = message is Map ? message['content'] : null;
    if (content is! String || content.trim().isEmpty) {
      throw const AiTutorException('Ответ ИИ оказался пустым. Попробуй ещё раз.');
    }
    return content.trim();
  }
}

class AiTutorException implements Exception {
  const AiTutorException(this.message);
  final String message;
  @override
  String toString() => message;
}
