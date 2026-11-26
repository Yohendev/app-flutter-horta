import 'dart:convert';
import 'package:camera/camera.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'resultado_analise.dart';

class GroqPlantService {
  static const String _endpoint =
      'https://api.groq.com/openai/v1/chat/completions';

  Future<ResultadoAnalise> analisarPlanta(
    XFile imagem,
    List<String> doencasListadas,
  ) async {
    final apiKey = dotenv.env['GROQ_API_KEY'] ?? '';
    if (apiKey.isEmpty) {
      throw Exception('GROQ_API_KEY não encontrada no arquivo .env');
    }

    final bytes = await imagem.readAsBytes();
    final base64Image = base64Encode(bytes);
    final listaFormatada = doencasListadas.join(', ');

    final response = await http.post(
      Uri.parse(_endpoint),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      },
      body: jsonEncode({
        'model': 'qwen/qwen3.8-27b',
        'response_format': {'type': 'json_object'},
        'temperature': 0.1,
        'messages': [
          {
            'role': 'system',
            'content':
                'Você é um agrônomo especialista em hortas. Analise a imagem e responda apenas em JSON válido com as chaves "status" e "doenca". '
                'Regras obrigatórias: '
                '1) Se a imagem não for de uma planta ou estiver ilegível, retorne {"status": "nao_e_planta", "doenca": null}. '
                '2) Se a planta parecer saudável, retorne {"status": "saudavel", "doenca": null}. '
                '3) Se a planta estiver doente e corresponder a uma das doenças desta lista exata: [$listaFormatada], retorne {"status": "doente", "doenca": "NOME_EXATO_DA_LISTA"}. '
                '4) Se a planta estiver doente mas a doença não estiver na lista ou não for possível identificar, retorne {"status": "desconhecida", "doenca": null}.'
          },
          {
            'role': 'user',
            'content': [
              {
                'type': 'text',
                'text': 'Analise esta foto seguindo as regras.'
              },
              {
                'type': 'image_url',
                'image_url': {
                  'url': 'data:image/jpeg;base64,$base64Image',
                },
              },
            ],
          },
        ],
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      final content = jsonDecode(data['choices'][0]['message']['content']);
      return ResultadoAnalise.fromJson(content);
    } else {
      throw Exception('Erro na API Groq (${response.statusCode}): ${response.body}');
    }
  }
}