import 'package:flutter/material.dart';

class ConteudoGuia {
  const ConteudoGuia({
    required this.guias,
    required this.artigos,
    required this.categoriasDiagnostico,
  });

  final List<ArtigoGuia> guias;
  final List<ArtigoGuia> artigos;
  final List<CategoriaDiagnostico> categoriasDiagnostico;
}

class SecaoGuia {
  const SecaoGuia({required this.titulo, required this.paragrafos});

  final String titulo;
  final List<String> paragrafos;

  factory SecaoGuia.fromJson(Object? source) {
    final json = _mapFromJson(source, 'seção');
    final paragrafosJson = json['paragraphs'];
    if (paragrafosJson is! List ||
        paragrafosJson.any((item) => item is! String)) {
      throw const FormatException('Parágrafos inválidos em uma seção do guia.');
    }

    return SecaoGuia(
      titulo: _requiredString(json, 'heading'),
      paragrafos: List<String>.unmodifiable(paragrafosJson.cast<String>()),
    );
  }
}

class ArtigoGuia {
  const ArtigoGuia({
    required this.id,
    required this.titulo,
    required this.resumo,
    required this.categoria,
    required this.minutosLeitura,
    required this.icone,
    required this.secoes,
    this.numero,
    this.dicaPratica,
  });

  final String id;
  final String titulo;
  final String resumo;
  final String categoria;
  final int minutosLeitura;
  final IconData icone;
  final List<SecaoGuia> secoes;
  final String? numero;
  final String? dicaPratica;

  factory ArtigoGuia.fromJson(Object? source) {
    final json = _mapFromJson(source, 'artigo');
    return ArtigoGuia(
      id: _requiredString(json, 'id'),
      titulo: _requiredString(json, 'title'),
      resumo: _requiredString(json, 'summary'),
      categoria: _requiredString(json, 'category'),
      minutosLeitura: _requiredInt(json, 'minutesRead'),
      icone: _iconFromKey(_requiredString(json, 'icon')),
      secoes: _requiredList(json, 'sections', SecaoGuia.fromJson),
      numero: _optionalString(json, 'number'),
      dicaPratica: _optionalString(json, 'tip'),
    );
  }
}

class ProblemaBotanico {
  const ProblemaBotanico({
    required this.titulo,
    required this.resumo,
    required this.artigo,
  });

  final String titulo;
  final String resumo;
  final ArtigoGuia artigo;

  factory ProblemaBotanico.fromJson(Object? source) {
    final json = _mapFromJson(source, 'problema botânico');
    return ProblemaBotanico(
      titulo: _requiredString(json, 'title'),
      resumo: _requiredString(json, 'summary'),
      artigo: ArtigoGuia.fromJson(json['article']),
    );
  }
}

class CategoriaDiagnostico {
  const CategoriaDiagnostico({
    required this.nome,
    required this.icone,
    required this.problemas,
  });

  final String nome;
  final IconData icone;
  final List<ProblemaBotanico> problemas;

  factory CategoriaDiagnostico.fromJson(Object? source) {
    final json = _mapFromJson(source, 'categoria de diagnóstico');
    return CategoriaDiagnostico(
      nome: _requiredString(json, 'name'),
      icone: _iconFromKey(_requiredString(json, 'icon')),
      problemas: _requiredList(json, 'problems', ProblemaBotanico.fromJson),
    );
  }
}

Map<String, Object?> _mapFromJson(Object? source, String description) {
  if (source is Map<String, dynamic>) return source.cast<String, Object?>();
  throw FormatException('Formato inválido para $description.');
}

String _requiredString(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is String) return value;
  throw FormatException('O campo "$key" precisa ser texto.');
}

String? _optionalString(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value == null) return null;
  if (value is String) return value;
  throw FormatException('O campo "$key" precisa ser texto.');
}

int _requiredInt(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is int) return value;
  throw FormatException('O campo "$key" precisa ser um número inteiro.');
}

List<T> _requiredList<T>(
  Map<String, Object?> json,
  String key,
  T Function(Object?) decode,
) {
  final value = json[key];
  if (value is List) {
    return List<T>.unmodifiable(value.map(decode));
  }
  throw FormatException('O campo "$key" precisa ser uma lista.');
}

IconData _iconFromKey(String key) => switch (key) {
  'air' => Icons.air_outlined,
  'bloom' => Icons.filter_vintage_outlined,
  'blur' => Icons.blur_on_outlined,
  'bug' => Icons.bug_report_outlined,
  'cloud' => Icons.cloud_outlined,
  'compost' => Icons.compost_outlined,
  'crack' => Icons.linear_scale_outlined,
  'eco' => Icons.eco_outlined,
  'flower' => Icons.local_florist_outlined,
  'fruit' => Icons.circle_outlined,
  'grain' => Icons.grain_outlined,
  'grass' => Icons.grass_outlined,
  'growth' => Icons.trending_flat_rounded,
  'pest' => Icons.pest_control_outlined,
  'search' => Icons.search_outlined,
  'spa' => Icons.spa_outlined,
  'sun' => Icons.wb_sunny_outlined,
  'thermometer' => Icons.device_thermostat_outlined,
  'twilight' => Icons.wb_twilight_outlined,
  'waterDrop' => Icons.water_drop_outlined,
  'yard' => Icons.yard_outlined,
  _ => throw FormatException('Ícone de guia desconhecido: "$key".'),
};
