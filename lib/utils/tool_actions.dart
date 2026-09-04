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

  static String encodeHtml(String input) => input
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&#39;');

  static String decodeHtml(String input) => input.replaceAllMapped(
    RegExp(r'&(amp|lt|gt|quot|apos|#39|#x[0-9a-fA-F]+|#[0-9]+);'),
    (match) {
      final entity = match.group(1)!;
      const named = {
        'amp': '&',
        'lt': '<',
        'gt': '>',
        'quot': '"',
        'apos': "'",
        '#39': "'",
      };
      if (named.containsKey(entity)) return named[entity]!;
      final radix = entity.startsWith('#x') ? 16 : 10;
      final digits = entity.substring(radix == 16 ? 2 : 1);
      final value = int.tryParse(digits, radix: radix);
      return value == null ? match.group(0)! : String.fromCharCode(value);
    },
  );

  static List<String> _words(String input) {
    final spaced = input
        .replaceAllMapped(
          RegExp(r'([a-z0-9])([A-Z])'),
          (match) => '${match.group(1)} ${match.group(2)}',
        )
        .replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), ' ')
        .trim();
    return spaced.isEmpty
        ? const []
        : spaced
              .split(RegExp(r'\s+'))
              .map((word) => word.toLowerCase())
              .toList();
  }

  static String titleCase(String input) => _words(
    input,
  ).map((word) => '${word[0].toUpperCase()}${word.substring(1)}').join(' ');
  static String camelCase(String input) {
    final words = _words(input);
    if (words.isEmpty) return '';
    return words.first +
        words
            .skip(1)
            .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
            .join();
  }

  static String snakeCase(String input) => _words(input).join('_');
  static String kebabCase(String input) => _words(input).join('-');

  static String decimalToHex(String input) =>
      int.parse(input.trim()).toRadixString(16).toUpperCase();
  static String decimalToBinary(String input) =>
      int.parse(input.trim()).toRadixString(2);
  static String hexToDecimal(String input) => int.parse(
    input.trim().replaceFirst(RegExp(r'^0x', caseSensitive: false), ''),
    radix: 16,
  ).toString();
  static String binaryToDecimal(String input) => int.parse(
    input.trim().replaceFirst(RegExp(r'^0b', caseSensitive: false), ''),
    radix: 2,
  ).toString();

  static String parseQuery(String input) {
    final value = input.trim();
    final uri = value.contains('?')
        ? Uri.parse(value)
        : Uri.parse('https://local.invalid/?$value');
    final grouped = <String, dynamic>{};
    for (final entry in uri.queryParametersAll.entries) {
      grouped[entry.key] = entry.value.length == 1
          ? entry.value.first
          : entry.value;
    }
    return const JsonEncoder.withIndent('  ').convert(grouped);
  }

  static String buildQuery(String input) {
    final value = jsonDecode(input) as Map<String, dynamic>;
    final pairs = <String>[];
    for (final entry in value.entries) {
      final values = entry.value is List ? entry.value as List : [entry.value];
      for (final item in values) {
        if (item == null) continue;
        pairs.add(
          '${Uri.encodeQueryComponent(entry.key)}=${Uri.encodeQueryComponent(item.toString())}',
        );
      }
    }
    return pairs.join('&');
  }

  static String escapeJsonString(String input) => jsonEncode(input);
  static String unescapeJsonString(String input) {
    final decoded = jsonDecode(input);
    if (decoded is! String) {
      throw const FormatException('Enter a quoted JSON string to unescape.');
    }
    return decoded;
  }

  static String hexToRgb(String input) {
    var hex = input.trim().replaceFirst('#', '');
    if (hex.length == 3 || hex.length == 4) {
      hex = hex.split('').map((character) => '$character$character').join();
    }
    if (hex.length != 6 && hex.length != 8) {
      throw const FormatException('Use a 3, 4, 6, or 8 digit HEX color.');
    }
    final value = int.tryParse(hex, radix: 16);
    if (value == null) {
      throw const FormatException('That is not a valid HEX color.');
    }
    final channels = <int>[
      int.parse(hex.substring(0, 2), radix: 16),
      int.parse(hex.substring(2, 4), radix: 16),
      int.parse(hex.substring(4, 6), radix: 16),
    ];
    if (hex.length == 8) {
      final alpha = int.parse(hex.substring(6, 8), radix: 16) / 255;
      return 'rgba(${channels.join(', ')}, ${alpha.toStringAsFixed(2)})';
    }
    return 'rgb(${channels.join(', ')})';
  }

  static String rgbToHex(String input) {
    final matches = RegExp(
      r'[\d.]+',
    ).allMatches(input).map((m) => m.group(0)!).toList();
    if (matches.length < 3 || matches.length > 4) {
      throw const FormatException('Use RGB values such as rgb(37, 99, 235).');
    }
    final rgb = matches.take(3).map(int.parse).toList();
    if (rgb.any((channel) => channel < 0 || channel > 255)) {
      throw const FormatException('RGB channels must be between 0 and 255.');
    }
    final buffer = StringBuffer('#');
    for (final channel in rgb) {
      buffer.write(channel.toRadixString(16).padLeft(2, '0'));
    }
    if (matches.length == 4) {
      final alpha = double.parse(matches[3]);
      if (alpha < 0 || alpha > 1) {
        throw const FormatException('Alpha must be between 0 and 1.');
      }
      buffer.write((alpha * 255).round().toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString().toUpperCase();
  }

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
