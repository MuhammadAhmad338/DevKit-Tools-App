import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

enum ToolCategory { format, encode, generate, convert }

extension ToolCategoryUi on ToolCategory {
  String get label => switch (this) {
    ToolCategory.format => 'Format',
    ToolCategory.encode => 'Encode',
    ToolCategory.generate => 'Generate',
    ToolCategory.convert => 'Convert',
  };
}

class DevTool {
  const DevTool({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.icon,
    required this.color,
  });
  final String id;
  final String title;
  final String description;
  final ToolCategory category;
  final IconData icon;
  final Color color;
}

const toolsCatalog = <DevTool>[
  DevTool(
    id: 'json',
    title: 'JSON Formatter',
    description: 'Format, validate, and minify JSON',
    category: ToolCategory.format,
    icon: LucideIcons.braces,
    color: Color(0xFF2563EB),
  ),
  DevTool(
    id: 'base64',
    title: 'Base64',
    description: 'Encode or decode Base64 text',
    category: ToolCategory.encode,
    icon: LucideIcons.binary,
    color: Color(0xFF7C3AED),
  ),
  DevTool(
    id: 'url',
    title: 'URL Encoder',
    description: 'Encode and decode URL components',
    category: ToolCategory.encode,
    icon: LucideIcons.link,
    color: Color(0xFF0D9488),
  ),
  DevTool(
    id: 'jwt',
    title: 'JWT Decoder',
    description: 'Inspect JWT header and payload offline',
    category: ToolCategory.encode,
    icon: LucideIcons.keyRound,
    color: Color(0xFFF97316),
  ),
  DevTool(
    id: 'uuid',
    title: 'UUID Generator',
    description: 'Generate random UUID v4 values',
    category: ToolCategory.generate,
    icon: LucideIcons.fingerprint,
    color: Color(0xFF0891B2),
  ),
  DevTool(
    id: 'password',
    title: 'Password Generator',
    description: 'Create strong, customizable passwords',
    category: ToolCategory.generate,
    icon: LucideIcons.lockKeyhole,
    color: Color(0xFFE11D48),
  ),
  DevTool(
    id: 'words',
    title: 'Word Counter',
    description: 'Count words, characters, lines, and time',
    category: ToolCategory.format,
    icon: LucideIcons.letterText,
    color: Color(0xFF4F46E5),
  ),
  DevTool(
    id: 'timestamp',
    title: 'Timestamp Converter',
    description: 'Convert Unix timestamps and dates',
    category: ToolCategory.convert,
    icon: LucideIcons.clock3,
    color: Color(0xFF475569),
  ),
  DevTool(
    id: 'html',
    title: 'HTML Entities',
    description: 'Escape and unescape HTML characters',
    category: ToolCategory.encode,
    icon: Icons.html,
    color: Color(0xFFEA580C),
  ),
  DevTool(
    id: 'case',
    title: 'Text Case',
    description: 'Convert text between common case styles',
    category: ToolCategory.format,
    icon: Icons.text_fields,
    color: Color(0xFF9333EA),
  ),
  DevTool(
    id: 'number-base',
    title: 'Number Base',
    description: 'Convert decimal, hexadecimal, and binary',
    category: ToolCategory.convert,
    icon: Icons.tag,
    color: Color(0xFF0284C7),
  ),
  DevTool(
    id: 'query',
    title: 'Query Params',
    description: 'Parse query strings or build them from JSON',
    category: ToolCategory.convert,
    icon: Icons.account_tree_outlined,
    color: Color(0xFF059669),
  ),
  DevTool(
    id: 'json-string',
    title: 'JSON String',
    description: 'Escape or unescape a JSON string safely',
    category: ToolCategory.encode,
    icon: Icons.data_object,
    color: Color(0xFFDC2626),
  ),
  DevTool(
    id: 'color',
    title: 'Color Converter',
    description: 'Convert HEX colors to and from RGB',
    category: ToolCategory.convert,
    icon: Icons.palette_outlined,
    color: Color(0xFFDB2777),
  ),
];
