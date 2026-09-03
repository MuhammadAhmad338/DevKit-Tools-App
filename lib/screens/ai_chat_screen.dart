import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../services/chat_api.dart';

class AiChatScreen extends StatefulWidget {
  const AiChatScreen({super.key});
  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  final controller = TextEditingController();
  final scrollController = ScrollController();
  final api = ChatApi();
  final messages = <Map<String, String>>[];
  bool loading = false;

  Future<void> _send() async {
    final text = controller.text.trim();
    if (text.isEmpty || loading) return;
    final history = List<Map<String, String>>.from(messages);
    controller.clear();
    setState(() {
      messages.add({'role': 'user', 'content': text});
      messages.add({'role': 'assistant', 'content': ''});
      loading = true;
    });
    _scrollToBottom();
    var responseText = '';
    try {
      await for (final chunk in api.sendStream(text, history)) {
        responseText += chunk;
        if (!mounted) return;
        setState(() => messages.last['content'] = responseText);
        _scrollToBottom();
      }
    } catch (error) {
      if (mounted) {
        if (responseText.isEmpty && messages.last['role'] == 'assistant') {
          setState(() => messages.removeLast());
        }
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('$error')));
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !scrollController.hasClients) return;
      scrollController.animateTo(
        scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    controller.dispose();
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: messages.isEmpty
            ? const _EmptyChat()
            : ListView.builder(
                controller: scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  final message = messages[index];
                  final user = message['role'] == 'user';
                  return Align(
                    alignment: user
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 520),
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: user
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(
                                context,
                              ).colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: user
                          ? Text(
                              message['content']!,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.onPrimary,
                                height: 1.4,
                              ),
                            )
                          : message['content']!.isEmpty
                          ? const _TypingIndicator()
                          : MarkdownBody(
                              data: message['content']!,
                              styleSheet: _markdownStyle(context),
                            ),
                    ),
                  );
                },
              ),
      ),
      SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  minLines: 1,
                  maxLines: 3,
                  style: const TextStyle(fontSize: 14),
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _send(),
                  decoration: const InputDecoration(
                    hintText: 'Ask about code or developer tools…',
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              IconButton.filled(
                onPressed: loading ? null : _send,
                iconSize: 18,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(
                  width: 40,
                  height: 40,
                ),
                icon: loading
                    ? const SizedBox.square(
                        dimension: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(LucideIcons.send),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

MarkdownStyleSheet _markdownStyle(BuildContext context) {
  final theme = Theme.of(context);
  final colors = theme.colorScheme;
  return MarkdownStyleSheet.fromTheme(theme).copyWith(
    p: theme.textTheme.bodyMedium?.copyWith(
      color: colors.onSurface,
      height: 1.5,
    ),
    strong: theme.textTheme.bodyMedium?.copyWith(
      color: colors.onSurface,
      fontWeight: FontWeight.w800,
    ),
    code: theme.textTheme.bodySmall?.copyWith(
      color: colors.onSurface,
      fontFamily: 'monospace',
      backgroundColor: colors.surfaceContainer,
    ),
    codeblockPadding: const EdgeInsets.all(12),
    codeblockDecoration: BoxDecoration(
      color: colors.surfaceContainer,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: colors.outlineVariant),
    ),
    blockquoteDecoration: BoxDecoration(
      color: colors.surfaceContainer,
      border: Border(left: BorderSide(color: colors.primary, width: 3)),
    ),
  );
}

class _TypingIndicator extends StatelessWidget {
  const _TypingIndicator();

  @override
  Widget build(BuildContext context) =>
      const SizedBox(width: 42, child: LinearProgressIndicator(minHeight: 3));
}

class _EmptyChat extends StatelessWidget {
  const _EmptyChat();

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(36),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              LucideIcons.sparkles,
              size: 34,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'DevKit AI',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          const Text(
            'Ask questions, debug code, and get help with developer tasks.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}
