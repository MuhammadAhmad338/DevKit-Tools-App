import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/local_secrets.dart';

class ChatApi {
  ChatApi({http.Client? client, String? apiKey, String? model})
    : _client = client ?? http.Client(),
      apiKey = buildTimeApiKey.isNotEmpty
          ? buildTimeApiKey
          : (apiKey?.trim() ?? ''),
      model = model?.trim().isNotEmpty == true ? model!.trim() : buildTimeModel;
  final http.Client _client;
  final String apiKey;
  final String model;

  static const baseUrl = String.fromEnvironment(
    'CHAT_API_BASE_URL',
    defaultValue: 'https://your-domain.com',
  );
  static const buildTimeApiKey = String.fromEnvironment(
    'GEMINI_API_KEY',
    defaultValue: localGeminiApiKey,
  );
  static const buildTimeModel = String.fromEnvironment(
    'GEMINI_MODEL',
    defaultValue: 'gemini-3.1-flash-lite',
  );
  static const quotaFallbackModel = 'gemini-3.1-flash-lite';

  bool get isDirectMode => apiKey.isNotEmpty;
  bool get isConfigured => isDirectMode || !baseUrl.contains('your-domain.com');

  Future<String> send(String message, List<Map<String, String>> history) async {
    if (isDirectMode) {
      return _sendDirectToGemini(message, history);
    }
    return _sendThroughServer(message, history);
  }

  Stream<String> sendStream(
    String message,
    List<Map<String, String>> history,
  ) async* {
    if (!isDirectMode) {
      yield await _sendThroughServer(message, history);
      return;
    }

    final contents = _contents(message, history);
    var requestModel = model;
    var response = await _generateStream(contents, requestModel);
    if (response.statusCode == 429 && requestModel != quotaFallbackModel) {
      await response.stream.drain<void>();
      requestModel = quotaFallbackModel;
      response = await _generateStream(contents, requestModel);
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final body = await response.stream.bytesToString();
      Map<String, dynamic>? data;
      try {
        data = jsonDecode(body) as Map<String, dynamic>;
      } on FormatException {
        data = null;
      }
      if (response.statusCode == 429) {
        throw ChatApiException(
          'Gemini quota is exhausted for $requestModel. Wait for the quota reset or enable billing for the API-key project.',
        );
      }
      throw ChatApiException(
        data == null
            ? 'Gemini returned ${response.statusCode}.'
            : _apiError(data) ?? 'Gemini returned ${response.statusCode}.',
      );
    }

    var receivedText = false;
    await for (final line
        in response.stream
            .transform(utf8.decoder)
            .transform(const LineSplitter())) {
      if (!line.startsWith('data:')) continue;
      final payload = line.substring(5).trim();
      if (payload.isEmpty || payload == '[DONE]') continue;
      try {
        final data = jsonDecode(payload) as Map<String, dynamic>;
        final text = _candidateText(data);
        if (text.isNotEmpty) {
          receivedText = true;
          yield text;
        }
      } on FormatException {
        continue;
      }
    }
    if (!receivedText) {
      throw const ChatApiException(
        'Gemini returned no response. The prompt may have been blocked.',
      );
    }
  }

  Future<String> _sendDirectToGemini(
    String message,
    List<Map<String, String>> history,
  ) async {
    final contents = _contents(message, history);

    var requestModel = model;
    var response = await _generate(contents, requestModel);
    if (response.statusCode == 429 && requestModel != quotaFallbackModel) {
      requestModel = quotaFallbackModel;
      response = await _generate(contents, requestModel);
    }

    final data = _decodeResponse(response);
    if (response.statusCode == 429) {
      throw ChatApiException(
        'Gemini quota is exhausted for $requestModel. Wait for the quota reset or enable billing for the API-key project.',
      );
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ChatApiException(
        _apiError(data) ?? 'Gemini returned ${response.statusCode}.',
      );
    }

    final text = _candidateText(data);
    if (text.isEmpty) {
      throw const ChatApiException('Gemini returned an empty response.');
    }
    return text;
  }

  List<Map<String, Object>> _contents(
    String message,
    List<Map<String, String>> history,
  ) {
    return [
      ...history.map(
        (item) => {
          'role': item['role'] == 'assistant' ? 'model' : 'user',
          'parts': [
            {'text': item['content'] ?? ''},
          ],
        },
      ),
      {
        'role': 'user',
        'parts': [
          {'text': message},
        ],
      },
    ];
  }

  Future<http.Response> _generate(
    List<Map<String, Object>> contents,
    String requestModel,
  ) {
    return _client.post(
      Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/'
        '$requestModel:generateContent',
      ),
      headers: {'content-type': 'application/json', 'x-goog-api-key': apiKey},
      body: jsonEncode({'contents': contents}),
    );
  }

  Future<http.StreamedResponse> _generateStream(
    List<Map<String, Object>> contents,
    String requestModel,
  ) {
    final request =
        http.Request(
            'POST',
            Uri.parse(
              'https://generativelanguage.googleapis.com/v1beta/models/'
              '$requestModel:streamGenerateContent?alt=sse',
            ),
          )
          ..headers.addAll({
            'content-type': 'application/json',
            'accept': 'text/event-stream',
            'x-goog-api-key': apiKey,
          })
          ..body = jsonEncode({'contents': contents});
    return _client.send(request);
  }

  Future<String> _sendThroughServer(
    String message,
    List<Map<String, String>> history,
  ) async {
    if (baseUrl.contains('your-domain.com')) {
      throw const ChatApiException(
        'Set GEMINI_API_KEY for direct mode or CHAT_API_BASE_URL for server mode.',
      );
    }
    final response = await _client.post(
      Uri.parse('$baseUrl/api/chat'),
      headers: {'content-type': 'application/json'},
      body: jsonEncode({'message': message, 'history': history}),
    );
    final data = _decodeResponse(response);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ChatApiException(
        _apiError(data) ?? 'Server returned ${response.statusCode}.',
      );
    }
    final value = data['message'] ?? data['response'] ?? data['text'];
    if (value is! String) {
      throw const ChatApiException('Unexpected response from /api/chat.');
    }
    return value;
  }

  Map<String, dynamic> _decodeResponse(http.Response response) {
    try {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } on FormatException {
      throw const ChatApiException('The API returned an invalid response.');
    }
  }

  String? _apiError(Map<String, dynamic> data) {
    final error = data['error'];
    return error is Map<String, dynamic> ? error['message'] as String? : null;
  }

  String _candidateText(Map<String, dynamic> data) {
    final candidates = data['candidates'];
    if (candidates is! List || candidates.isEmpty) return '';
    final candidate = candidates.first;
    if (candidate is! Map<String, dynamic>) return '';
    final content = candidate['content'];
    if (content is! Map<String, dynamic>) return '';
    final parts = content['parts'];
    if (parts is! List) return '';
    return parts
        .whereType<Map<String, dynamic>>()
        .map((part) => part['text'])
        .whereType<String>()
        .join();
  }
}

class ChatApiException implements Exception {
  const ChatApiException(this.message);
  final String message;
  @override
  String toString() => message;
}
