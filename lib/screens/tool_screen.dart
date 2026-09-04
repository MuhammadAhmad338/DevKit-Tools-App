import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../models/dev_tool.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/tool_actions.dart';

class ToolScreen extends StatefulWidget {
  const ToolScreen({super.key, required this.tool});
  final DevTool tool;
  @override
  State<ToolScreen> createState() => _ToolScreenState();
}

class _ToolScreenState extends State<ToolScreen> {
  final input = TextEditingController();
  final output = TextEditingController();
  String? error;
  int passwordLength = 20;
  bool uppercase = true;
  bool numbers = true;
  bool symbols = true;

  @override
  void initState() {
    super.initState();
    if (widget.tool.id == 'uuid') output.text = ToolActions.uuidV4();
    if (widget.tool.id == 'password') {
      output.text = ToolActions.password(length: passwordLength);
    }
    if (widget.tool.id == 'timestamp') {
      input.text = '${DateTime.now().millisecondsSinceEpoch ~/ 1000}';
    }
  }

  @override
  void dispose() {
    input.dispose();
    output.dispose();
    super.dispose();
  }

  void _run(String Function() action) {
    try {
      setState(() {
        output.text = action();
        error = null;
      });
    } catch (exception) {
      setState(() => error = _friendlyError(exception));
    }
  }

  String _friendlyError(Object exception) {
    if (exception is FormatException) return exception.message.toString();
    return 'Could not process that input. Check the value and try again.';
  }

  Future<void> _copy() async {
    if (output.text.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: output.text));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Copied to clipboard'),
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final favorite = state.favorites.contains(widget.tool.id);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.tool.title,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: favorite ? 'Remove favorite' : 'Add favorite',
            onPressed: () => state.toggleFavorite(widget.tool.id),
            icon: Icon(
              LucideIcons.star,
              color: favorite ? AppTheme.favorite : null,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            _ToolHeader(tool: widget.tool),
            const SizedBox(height: 20),
            if (widget.tool.id == 'uuid')
              _generatorPanel(
                label: 'Generated UUID',
                generate: ToolActions.uuidV4,
              )
            else if (widget.tool.id == 'password')
              _passwordPanel()
            else if (widget.tool.id == 'words')
              _wordCounter()
            else
              _transformPanel(),
          ],
        ),
      ),
    );
  }

  Widget _transformPanel() {
    final id = widget.tool.id;
    final hint = switch (id) {
      'json' => '{"hello": "world"}',
      'jwt' => 'Paste a JWT token',
      'timestamp' => 'Unix seconds, milliseconds, or an ISO date',
      'html' => '<p class="intro">Hello & welcome</p>',
      'case' => 'hello world example',
      'number-base' => 'Enter a decimal, HEX, or binary number',
      'query' => 'page=2&sort=newest or {"page": 2}',
      'json-string' => 'Enter text, or a quoted JSON string to unescape',
      'color' => '#2563EB or rgb(37, 99, 235)',
      _ => 'Enter text',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Input',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: input,
          minLines: id == 'jwt' ? 4 : 6,
          maxLines: 12,
          autocorrect: false,
          enableSuggestions: false,
          style: const TextStyle(fontFamily: 'monospace'),
          decoration: InputDecoration(
            hintText: hint,
            errorText: error,
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: _actionsFor(id)),
        const SizedBox(height: 22),
        Row(
          children: [
            Text(
              'Output',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const Spacer(),
            IconButton.outlined(
              tooltip: 'Copy output',
              onPressed: output.text.isEmpty ? null : _copy,
              icon: const Icon(LucideIcons.copy, size: 19),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          controller: output,
          readOnly: true,
          minLines: 6,
          maxLines: 16,
          style: const TextStyle(fontFamily: 'monospace'),
          decoration: const InputDecoration(
            hintText: 'Your result will appear here',
            alignLabelWithHint: true,
          ),
        ),
      ],
    );
  }

  List<Widget> _actionsFor(String id) {
    FilledButton button(
      String label,
      IconData icon,
      String Function() action,
    ) => FilledButton.icon(
      onPressed: () => _run(action),
      icon: Icon(icon, size: 18),
      label: Text(label),
    );
    OutlinedButton alternate(String label, String Function() action) =>
        OutlinedButton(onPressed: () => _run(action), child: Text(label));
    return switch (id) {
      'json' => [
        button(
          'Format',
          LucideIcons.wandSparkles,
          () => ToolActions.formatJson(input.text),
        ),
        alternate('Minify', () => ToolActions.minifyJson(input.text)),
      ],
      'base64' => [
        button(
          'Encode',
          LucideIcons.lockKeyhole,
          () => ToolActions.encodeBase64(input.text),
        ),
        alternate('Decode', () => ToolActions.decodeBase64(input.text)),
      ],
      'url' => [
        button(
          'Encode',
          LucideIcons.link,
          () => ToolActions.encodeUrl(input.text),
        ),
        alternate('Decode', () => ToolActions.decodeUrl(input.text)),
      ],
      'jwt' => [
        button(
          'Decode token',
          LucideIcons.keyRound,
          () => ToolActions.decodeJwt(input.text),
        ),
      ],
      'timestamp' => [
        button(
          'Timestamp → date',
          LucideIcons.clock3,
          () => ToolActions.timestampToDate(input.text),
        ),
        alternate(
          'Date → timestamp',
          () => ToolActions.dateToTimestamp(input.text),
        ),
      ],
      'html' => [
        button(
          'Escape HTML',
          LucideIcons.codeXml,
          () => ToolActions.encodeHtml(input.text),
        ),
        alternate('Unescape', () => ToolActions.decodeHtml(input.text)),
      ],
      'case' => [
        button(
          'Title Case',
          LucideIcons.letterText,
          () => ToolActions.titleCase(input.text),
        ),
        alternate('camelCase', () => ToolActions.camelCase(input.text)),
        alternate('snake_case', () => ToolActions.snakeCase(input.text)),
        alternate('kebab-case', () => ToolActions.kebabCase(input.text)),
        alternate('UPPERCASE', () => input.text.toUpperCase()),
        alternate('lowercase', () => input.text.toLowerCase()),
      ],
      'number-base' => [
        button(
          'Decimal → HEX',
          LucideIcons.binary,
          () => ToolActions.decimalToHex(input.text),
        ),
        alternate(
          'Decimal → binary',
          () => ToolActions.decimalToBinary(input.text),
        ),
        alternate('HEX → decimal', () => ToolActions.hexToDecimal(input.text)),
        alternate(
          'Binary → decimal',
          () => ToolActions.binaryToDecimal(input.text),
        ),
      ],
      'query' => [
        button(
          'Parse query',
          LucideIcons.listTree,
          () => ToolActions.parseQuery(input.text),
        ),
        alternate('Build from JSON', () => ToolActions.buildQuery(input.text)),
      ],
      'json-string' => [
        button(
          'Escape string',
          LucideIcons.braces,
          () => ToolActions.escapeJsonString(input.text),
        ),
        alternate(
          'Unescape string',
          () => ToolActions.unescapeJsonString(input.text),
        ),
      ],
      'color' => [
        button(
          'HEX → RGB',
          LucideIcons.palette,
          () => ToolActions.hexToRgb(input.text),
        ),
        alternate('RGB → HEX', () => ToolActions.rgbToHex(input.text)),
      ],
      _ => [],
    };
  }

  Widget _generatorPanel({
    required String label,
    required String Function() generate,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: Theme.of(
          context,
        ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 8),
      TextField(
        controller: output,
        readOnly: true,
        style: const TextStyle(fontFamily: 'monospace'),
        decoration: InputDecoration(
          suffixIcon: IconButton(
            onPressed: _copy,
            icon: const Icon(LucideIcons.copy),
          ),
        ),
      ),
      const SizedBox(height: 14),
      SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: () => setState(() => output.text = generate()),
          icon: const Icon(LucideIcons.refreshCw),
          label: const Text('Generate another'),
        ),
      ),
    ],
  );

  Widget _passwordPanel() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _generatorPanel(
        label: 'Generated password',
        generate: () => ToolActions.password(
          length: passwordLength,
          uppercase: uppercase,
          numbers: numbers,
          symbols: symbols,
        ),
      ),
      const SizedBox(height: 24),
      Text(
        'Length: $passwordLength',
        style: Theme.of(
          context,
        ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
      Slider(
        value: passwordLength.toDouble(),
        min: 8,
        max: 64,
        divisions: 56,
        label: '$passwordLength',
        onChanged: (value) => setState(() {
          passwordLength = value.round();
          output.text = ToolActions.password(
            length: passwordLength,
            uppercase: uppercase,
            numbers: numbers,
            symbols: symbols,
          );
        }),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Uppercase letters'),
        value: uppercase,
        onChanged: (value) => setState(() => uppercase = value),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Numbers'),
        value: numbers,
        onChanged: (value) => setState(() => numbers = value),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Symbols'),
        value: symbols,
        onChanged: (value) => setState(() => symbols = value),
      ),
    ],
  );

  Widget _wordCounter() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      TextField(
        controller: input,
        minLines: 10,
        maxLines: 18,
        onChanged: (_) => setState(() {}),
        decoration: const InputDecoration(
          hintText: 'Start typing or paste your text…',
          alignLabelWithHint: true,
        ),
      ),
      const SizedBox(height: 16),
      GridView.count(
        crossAxisCount: 2,
        childAspectRatio: 2.2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        children: ToolActions.textStats(input.text).entries
            .map(
              (entry) => Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${entry.value}${entry.key == 'Read time' ? ' min' : ''}',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(entry.key),
                    ],
                  ),
                ),
              ),
            )
            .toList(),
      ),
    ],
  );
}

class _ToolHeader extends StatelessWidget {
  const _ToolHeader({required this.tool});
  final DevTool tool;
  @override
  Widget build(BuildContext context) {
    final toolColor = AppTheme.toolColor(context, tool.color);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: toolColor.withValues(alpha: .14),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(tool.icon, color: toolColor, size: 28),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tool.description,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 5),
              Row(
                children: [
                  const Icon(LucideIcons.zap, size: 16, color: AppTheme.accent),
                  const SizedBox(width: 4),
                  Text(
                    'Runs offline',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.accent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
