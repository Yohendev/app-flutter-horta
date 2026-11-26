import 'dart:convert';
import 'package:camera/camera.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'resultado_analise.dart';

class GeminiPlantService {
  static const String _endpoint =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent';

  Future<ResultadoAnalise> analisarPlanta(
    XFile imagem,
    List<String> doencasListadas,
  ) async {
    final apiKey = dotenv.env['GEMINI_API_KEY'] ?? '';
    if (apiKey.isEmpty) {
      throw Exception('GEMINI_API_KEY não encontrada no arquivo .env');
    }

    final bytes = await imagem.readAsBytes();
    final base64Image = base64Encode(bytes);
    final listaFormatada = doencasListadas.join(', ');

    final response = await http.post(
      Uri.parse(_endpoint),
      headers: {
        'Content-Type': 'application/json',
        'x-goog-api-key': apiKey,
      },
      body: jsonEncode({
        'systemInstruction': {
          'parts': [
            {
              'text':
                  'Você é um agrônomo especialista em hortas. Analise a imagem e responda apenas em JSON válido com as chaves "status" e "doenca". '
                  'Regras obrigatórias: '
                  '1) Se a imagem não for de uma planta ou estiver ilegível, retorne {"status": "nao_e_planta", "doenca": null}. '
                  '2) Se a planta parecer saudável, retorne {"status": "saudavel", "doenca": null}. '
                  '3) Se a planta estiver doente e corresponder a uma das doenças desta lista exata: [$listaFormatada], retorne {"status": "doente", "doenca": "NOME_EXATO_DA_LISTA"}. '
                  '4) Se a planta estiver doente mas a doença não estiver na lista ou não for possível identificar, retorne {"status": "desconhecida", "doenca": null}.'
            }
          ]
        },
        'contents': [
          {
            'role': 'user',
            'parts': [
              {'text': 'Analise esta foto seguindo as regras.'},
              {
                'inlineData': {
                  'mimeType': 'image/jpeg',
                  'data': base64Image,
                }
              }
            ]
          }
        ],
        'generationConfig': {
          'temperature': 0.1,
          'responseMimeType': 'application/json',
        }
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      final text = data['candidates'][0]['content']['parts'][0]['text'];
      final content = jsonDecode(text);
      return ResultadoAnalise.fromJson(content);
    } else {
      throw Exception('Erro na API Gemini (${response.statusCode}): ${response.body}');
    }
  }
}