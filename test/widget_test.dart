import 'package:devkittoolsapp/main.dart';
import 'package:devkittoolsapp/state/app_state.dart';
import 'package:devkittoolsapp/utils/tool_actions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('shows the tool catalog and opens JSON Formatter', (
    tester,
  ) async {
    final state = AppState();
    await state.load();
    await state.completeOnboarding();
    await tester.pumpWidget(DevKitToolsApp(state: state));
    expect(find.text('Build faster. Anywhere.'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1400));
    await tester.pumpAndSettle();

    expect(find.text('DevKit Tools'), findsOneWidget);
    expect(find.text('JSON Formatter'), findsOneWidget);
    expect(find.text('Base64'), findsOneWidget);

    await tester.tap(find.text('JSON Formatter'));
    await tester.pumpAndSettle();
    expect(find.text('Format'), findsOneWidget);
    expect(find.text('Minify'), findsOneWidget);
  });

  test('offline transforms return expected values', () {
    expect(ToolActions.formatJson('{"ok":true}'), '{\n  "ok": true\n}');
    expect(
      ToolActions.decodeBase64(ToolActions.encodeBase64('hello ✓')),
      'hello ✓',
    );
    expect(
      ToolActions.decodeUrl(ToolActions.encodeUrl('a value & more')),
      'a value & more',
    );
    expect(
      ToolActions.uuidV4(),
      matches(
        RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
        ),
      ),
    );
    expect(
      ToolActions.encodeHtml('<b>A & B</b>'),
      '&lt;b&gt;A &amp; B&lt;/b&gt;',
    );
    expect(ToolActions.decodeHtml('&lt;b&gt;A&#33;&lt;/b&gt;'), '<b>A!</b>');
    expect(ToolActions.camelCase('Hello, useful world!'), 'helloUsefulWorld');
    expect(ToolActions.snakeCase('HTTP response code'), 'http_response_code');
    expect(ToolActions.decimalToHex('255'), 'FF');
    expect(ToolActions.binaryToDecimal('0b11111111'), '255');
    expect(
      ToolActions.parseQuery('tag=dart&page=2'),
      '{\n  "tag": "dart",\n  "page": "2"\n}',
    );
    expect(
      ToolActions.parseQuery('tag=dart&tag=flutter'),
      '{\n  "tag": [\n    "dart",\n    "flutter"\n  ]\n}',
    );
    expect(
      ToolActions.buildQuery('{"tag":"dart","page":2}'),
      'tag=dart&page=2',
    );
    expect(ToolActions.unescapeJsonString('"hello\\nworld"'), 'hello\nworld');
    expect(ToolActions.hexToRgb('#2563EB'), 'rgb(37, 99, 235)');
    expect(ToolActions.rgbToHex('rgb(37, 99, 235)'), '#2563EB');
  });
}
