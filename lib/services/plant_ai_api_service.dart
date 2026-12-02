import 'dart:async';
import 'dart:convert';

import 'package:camera/camera.dart';
import 'package:http/http.dart' as http;

import 'resultado_analise.dart';

/// URL padrão do servidor proxy de IA integrada diretamente no aplicativo/APK.
/// Pode ser sobrescrita em compilação via --dart-define=AI_API_URL=...
const String defaultAiApiUrl = String.fromEnvironment(
  'AI_API_URL',
  defaultValue: 'https://horta-ia-api.onrender.com',
);

/// Cliente HTTP que envia fotos foliares para o servidor proxy de IA (sem chaves no APK).
class PlantAiApiService {
  PlantAiApiService({
    String? baseUrl,
    http.Client? client,
  }) : _baseUrl = _normalizarUrl(baseUrl ?? defaultAiApiUrl),
       _client = client ?? http.Client();

  final String _baseUrl;
  final http.Client _client;

  bool get estaConfigurado => _baseUrl.isNotEmpty;

  String get baseUrl => _baseUrl;

  static String _normalizarUrl(String raw) {
    final limpo = raw.trim();
    if (limpo.isEmpty) return '';
    return limpo.endsWith('/') ? limpo.substring(0, limpo.length - 1) : limpo;
  }

  static String _detectarMimeType(String path) {
    final lower = path.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    return 'image/jpeg';
  }

  Future<bool> verificarServidorOnline() async {
    if (!estaConfigurado) return false;
    try {
      final res = await _client
          .get(Uri.parse('$_baseUrl/health'))
          .timeout(const Duration(seconds: 15));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<ResultadoAnalise> analisarPlanta(
    XFile imagem,
    List<String> doencasListadas, {
    String? plantaNome,
  }) async {
    if (!estaConfigurado) {
      throw Exception(
        'Servidor de IA não configurado. Informe a URL do servidor em Perfil → Configurações.',
      );
    }

    final bytes = await imagem.readAsBytes();
    final base64Image = base64Encode(bytes);
    final mimeType = _detectarMimeType(imagem.path);

    try {
      final response = await _client
          .post(
            Uri.parse('$_baseUrl/api/analisar-planta'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'imageBase64': base64Image,
              'mimeType': mimeType,
              'plantaNome': plantaNome ?? '',
              'doencasListadas': doencasListadas,
            }),
          )
          .timeout(const Duration(seconds: 45));

      final corpo = utf8.decode(response.bodyBytes, allowMalformed: true);
      if (response.statusCode == 200) {
        final content = jsonDecode(corpo) as Map<String, dynamic>;
        return ResultadoAnalise.fromJson(content);
      }

      String detalhe = 'Código ${response.statusCode}';
      try {
        final erroJson = jsonDecode(corpo);
        if (erroJson is Map && erroJson['erro'] is String) {
          detalhe = erroJson['erro'] as String;
        }
      } catch (_) {}

      throw Exception(detalhe);
    } on TimeoutException {
      throw Exception(
        'O servidor demorou para responder. Se ele estiver em modo de hibernação, tente novamente em alguns segundos.',
      );
    }
  }
}
