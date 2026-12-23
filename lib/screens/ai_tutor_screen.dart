import 'package:flutter/material.dart';
import '../services/ai_tutor_service.dart';

class AiTutorScreen extends StatefulWidget {
  const AiTutorScreen({super.key});

  @override
  State<AiTutorScreen> createState() => _AiTutorScreenState();
}

class _AiTutorScreenState extends State<AiTutorScreen> {
  final _service = AiTutorService();
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final List<_ChatEntry> _messages = [];
  bool _sending = false;

  static const _systemPrompt = '''
Ты — FluxerStudy AI Tutor, доброжелательный и точный школьный наставник.
Отвечай на русском языке, если ученик не попросил другой язык.
Объясняй понятным школьнику языком, по шагам и с короткими примерами.
Если ученик просит решить задачу, показывай ход решения и проверяй понимание.
Не выдумывай факты, формулы, цитаты или условия заданий. Если данных не хватает,
задай один конкретный уточняющий вопрос. Помогай готовиться к ВПР, ОГЭ и ЕГЭ,
но не утверждай, что ответ является официальным ключом. Структурируй длинные ответы.
''';

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _send([String? preset]) async {
    final text = (preset ?? _input.text).trim();
    if (text.isEmpty || _sending) return;
    _input.clear();
    setState(() {
      _messages.add(_ChatEntry(text: text, isUser: true));
      _sending = true;
    });
    _moveToBottom();

    try {
      final conversation = <Map<String, String>>[
        {'role': 'system', 'content': _systemPrompt},
        for (final item in _messages)
          {'role': item.isUser ? 'user' : 'assistant', 'content': item.text},
      ];
      final answer = await _service.reply(conversation);
      if (!mounted) return;
      setState(() => _messages.add(_ChatEntry(text: answer, isUser: false)));
    } catch (error) {
      if (!mounted) return;
      final message = error is AiTutorException
          ? error.message
          : 'Не удалось связаться с ИИ. Проверь интернет и попробуй снова.';
      setState(() => _messages.add(_ChatEntry(text: message, isUser: false, isError: true)));
    } finally {
      if (mounted) {
        setState(() => _sending = false);
        _moveToBottom();
      }
    }
  }

  void _moveToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: cs.primaryContainer,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(Icons.auto_awesome_rounded, color: cs.onPrimaryContainer),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('AI-наставник', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                    Text('FluxerStudy · powered by Vektor Cloud', style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Новый диалог',
                onPressed: _sending ? null : () => setState(() => _messages.clear()),
                icon: const Icon(Icons.add_comment_outlined),
              ),
            ],
          ),
        ),
        Expanded(
          child: _messages.isEmpty
              ? _WelcomePanel(onPrompt: (value) => _send(value))
              : ListView.builder(
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  itemCount: _messages.length + (_sending ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == _messages.length) return const _TypingBubble();
                    return _MessageBubble(entry: _messages[index]);
                  },
                ),
        ),
        if (_sending)
          const Padding(
            padding: EdgeInsets.fromLTRB(18, 0, 18, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('Наставник думает…', style: TextStyle(fontSize: 12)),
            ),
          ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: TextField(
                    controller: _input,
                    minLines: 1,
                    maxLines: 5,
                    textCapitalization: TextCapitalization.sentences,
                    onSubmitted: (_) => _send(),
                    decoration: InputDecoration(
                      hintText: 'Спроси о чём-нибудь…',
                      filled: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: _sending ? null : () => _send(),
                  icon: const Icon(Icons.arrow_upward_rounded),
                  tooltip: 'Отправить',
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _WelcomePanel extends StatelessWidget {
  const _WelcomePanel({required this.onPrompt});
  final ValueChanged<String> onPrompt;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    const prompts = [
      ('Объясни тему', 'Объясни мне квадратные уравнения простыми словами и на примере.'),
      ('Помоги с задачей', 'Помоги решить задачу по математике пошагово.'),
      ('Подготовка к ОГЭ', 'Составь короткую тренировку для подготовки к ОГЭ по математике.'),
      ('Английский', 'Потренируй со мной английский: начни с простого диалога.'),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
      children: [
        const SizedBox(height: 12),
        Icon(Icons.school_rounded, size: 52, color: cs.primary),
        const SizedBox(height: 16),
        Text('Давай разберёмся вместе', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        Text('Спроси о сложной теме, пришли условие задачи или попроси объяснить решение по шагам.', textAlign: TextAlign.center, style: TextStyle(color: cs.onSurfaceVariant, height: 1.4)),
        const SizedBox(height: 28),
        Text('С чего начнём?', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        ...prompts.map((prompt) => Padding(
          padding: const EdgeInsets.only(bottom: 9),
          child: Card(
            child: ListTile(
              leading: Icon(Icons.arrow_outward_rounded, color: cs.primary),
              title: Text(prompt.$1, style: const TextStyle(fontWeight: FontWeight.w600)),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => onPrompt(prompt.$2),
            ),
          ),
        )),
      ],
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.entry});
  final _ChatEntry entry;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final background = entry.isError
        ? cs.errorContainer
        : entry.isUser
            ? cs.primaryContainer
            : cs.surfaceContainerHighest;
    final foreground = entry.isError
        ? cs.onErrorContainer
        : entry.isUser
            ? cs.onPrimaryContainer
            : cs.onSurface;
    return Align(
      alignment: entry.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .84),
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(18)),
        child: SelectableText(entry.text, style: TextStyle(color: foreground, height: 1.4)),
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();
  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: Container(
      margin: const EdgeInsets.symmetric(vertical: 5),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(18)),
      child: const SizedBox(width: 34, height: 18, child: Center(child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)))),
    ),
  );
}

class _ChatEntry {
  const _ChatEntry({required this.text, required this.isUser, this.isError = false});
  final String text;
  final bool isUser;
  final bool isError;
}
