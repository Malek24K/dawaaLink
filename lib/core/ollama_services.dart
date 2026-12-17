import 'package:dio/dio.dart';

final _ollama = Dio(
  BaseOptions(
    baseUrl: 'http://127.0.0.1:11434',
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(minutes: 2),
  ),
);

Future<List<double>> createEmbedding(String text) async {
  final response = await _ollama.post<Map<String, dynamic>>(
    '/api/embed',
    data: {
      'model': 'embeddinggemma',
      'input': text,
    },
  );

  final embeddings = response.data?['embeddings'];
  if (embeddings is! List || embeddings.length != 1) {
    throw const FormatException('توقّعنا متجه واحد من Ollama');
  }

  final vector = embeddings.single as List;
  return vector.map((value) => (value as num).toDouble()).toList();
}
