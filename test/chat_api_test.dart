import 'package:devkittoolsapp/services/chat_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('combines streamed Gemini SSE chunks in order', () async {
    final client = MockClient((request) async {
      expect(request.url.queryParameters['alt'], 'sse');
      return http.Response(
        'data: {"candidates":[{"content":{"parts":[{"text":"Hello "}]}}]}\n\n'
        'data: {"candidates":[{"content":{"parts":[{"text":"**Flutter**"}]}}]}\n\n',
        200,
        headers: {'content-type': 'text/event-stream'},
      );
    });
    final api = ChatApi(client: client);

    final result = await api.sendStream('Say hello', const []).join();

    expect(result, 'Hello **Flutter**');
  });
}
