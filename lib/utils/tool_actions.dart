import 'dart:convert';
import 'dart:math';

abstract final class ToolActions {
  static const _hex = '0123456789abcdef';
  static final _random = Random.secure();
  static String formatJson(String input) =>
      const JsonEncoder.withIndent('  ').convert(jsonDecode(input));
  static String minifyJson(String input) => jsonEncode(jsonDecode(input));
  static String encodeBase64(String input) => base64Encode(utf8.encode(input));
  static String decodeBase64(String input) =>
      utf8.decode(base64Decode(input.trim()));
  static String encodeUrl(String input) => Uri.encodeComponent(input);
  static String decodeUrl(String input) => Uri.decodeComponent(input);

  static String decodeJwt(String input) {
    final parts = input.trim().split('.');
    if (parts.length < 2) {
      throw const FormatException(
        'A JWT must contain at least two dot-separated parts.',
      );
    }
    Map<String, dynamic> decodePart(String value) =>
        jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(value))))
            as Map<String, dynamic>;
    return const JsonEncoder.withIndent('  ').convert({
      'header': decodePart(parts[0]),
      'payload': decodePart(parts[1]),
      'signature': parts.length > 2 ? parts[2] : '',
      'verified': false,
      'note': 'Decoded locally. The signature has not been verified.',
    });
  }

  static String uuidV4() {
    final chars = List.generate(32, (_) => _hex[_random.nextInt(16)]);
    chars[12] = '4';
    chars[16] = _hex[(int.parse(chars[16], radix: 16) & 0x3) | 0x8];
    return '${chars.take(8).join()}-${chars.skip(8).take(4).join()}-${chars.skip(12).take(4).join()}-${chars.skip(16).take(4).join()}-${chars.skip(20).join()}';
  }

  static String password({
    required int length,
    bool symbols = true,
    bool numbers = true,
    bool uppercase = true,
  }) {
    var chars = 'abcdefghijklmnopqrstuvwxyz';
    if (uppercase) chars += 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    if (numbers) chars += '0123456789';
    if (symbols) chars += r'!@#$%^&*()-_=+[]{}';
    return List.generate(
      length,
      (_) => chars[_random.nextInt(chars.length)],
    ).join();
  }

  static Map<String, int> textStats(String input) {
    final trimmed = input.trim();
    final words = trimmed.isEmpty ? 0 : trimmed.split(RegExp(r'\s+')).length;
    return {
      'Words': words,
      'Characters': input.length,
      'No spaces': input.replaceAll(RegExp(r'\s'), '').length,
      'Lines': input.isEmpty ? 0 : '\n'.allMatches(input).length + 1,
      'Read time': words == 0 ? 0 : (words / 200).ceil(),
    };
  }

  static String timestampToDate(String input) {
    var value = int.parse(input.trim());
    if (value.abs() < 100000000000) value *= 1000;
    final date = DateTime.fromMillisecondsSinceEpoch(value);
    return 'Local: ${date.toLocal().toIso8601String()}\nUTC:   ${date.toUtc().toIso8601String()}';
  }

  static String dateToTimestamp(String input) {
    final date = DateTime.parse(input.trim());
    return 'Seconds: ${date.millisecondsSinceEpoch ~/ 1000}\nMilliseconds: ${date.millisecondsSinceEpoch}';
  }
}
