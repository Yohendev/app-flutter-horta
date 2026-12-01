import 'dart:convert';

import 'package:flutter/services.dart';

import '../modelos/conteudo_guia.dart';

class ConteudoGuiaRepository {
  static ConteudoGuia? _conteudoEmCache;

  Future<ConteudoGuia> carregar() async {
    final conteudo = _conteudoEmCache;
    if (conteudo != null) return conteudo;

    final carregado = await _carregarArquivos();
    _conteudoEmCache = carregado;
    return carregado;
  }

  Future<ConteudoGuia> recarregar() {
    _conteudoEmCache = null;
    return carregar();
  }

  Future<ConteudoGuia> _carregarArquivos() async {
    const arquivos = [
      'assets/conteudo_guia/guias.json',
      'assets/conteudo_guia/artigos.json',
      'assets/conteudo_guia/diagnostico_folhas.json',
      'assets/conteudo_guia/diagnostico_plantas.json',
      'assets/conteudo_guia/diagnostico_caule.json',
      'assets/conteudo_guia/diagnostico_flores.json',
      'assets/conteudo_guia/diagnostico_frutas.json',
      'assets/conteudo_guia/diagnostico_pragas.json',
    ];
    final conteudos = await Future.wait(arquivos.map(rootBundle.loadString));

    return ConteudoGuia(
      guias: _artigosFromJson(conteudos[0]),
      artigos: _artigosFromJson(conteudos[1]),
      categoriasDiagnostico: List<CategoriaDiagnostico>.unmodifiable(
        conteudos
            .skip(2)
            .map(
              (conteudo) => CategoriaDiagnostico.fromJson(jsonDecode(conteudo)),
            ),
      ),
    );
  }

  List<ArtigoGuia> _artigosFromJson(String conteudo) {
    final decoded = jsonDecode(conteudo);
    if (decoded is! List) {
      throw const FormatException(
        'O arquivo de artigos precisa conter uma lista.',
      );
    }
    return List<ArtigoGuia>.unmodifiable(decoded.map(ArtigoGuia.fromJson));
  }
}
