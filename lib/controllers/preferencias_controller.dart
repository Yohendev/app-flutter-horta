import 'package:flutter/foundation.dart';

import '../services/plant_ai_api_service.dart';

/// Preferências de lembretes de cuidado configuráveis pelo usuário.
class ConfiguracaoLembretes {
  const ConfiguracaoLembretes({
    this.manhaAtivo = true,
    this.horarioManha = '08:00',
    this.tardeAtivo = false,
    this.horarioTarde = '17:00',
    this.alertaRega = true,
    this.alertaAdubacao = true,
    this.alertaColheita = true,
  });

  final bool manhaAtivo;
  final String horarioManha;
  final bool tardeAtivo;
  final String horarioTarde;
  final bool alertaRega;
  final bool alertaAdubacao;
  final bool alertaColheita;

  ConfiguracaoLembretes copyWith({
    bool? manhaAtivo,
    String? horarioManha,
    bool? tardeAtivo,
    String? horarioTarde,
    bool? alertaRega,
    bool? alertaAdubacao,
    bool? alertaColheita,
  }) => ConfiguracaoLembretes(
    manhaAtivo: manhaAtivo ?? this.manhaAtivo,
    horarioManha: horarioManha ?? this.horarioManha,
    tardeAtivo: tardeAtivo ?? this.tardeAtivo,
    horarioTarde: horarioTarde ?? this.horarioTarde,
    alertaRega: alertaRega ?? this.alertaRega,
    alertaAdubacao: alertaAdubacao ?? this.alertaAdubacao,
    alertaColheita: alertaColheita ?? this.alertaColheita,
  );

  Map<String, dynamic> toJson() => {
    'manhaAtivo': manhaAtivo,
    'horarioManha': horarioManha,
    'tardeAtivo': tardeAtivo,
    'horarioTarde': horarioTarde,
    'alertaRega': alertaRega,
    'alertaAdubacao': alertaAdubacao,
    'alertaColheita': alertaColheita,
  };

  factory ConfiguracaoLembretes.fromJson(Map<String, dynamic> json) =>
      ConfiguracaoLembretes(
        manhaAtivo: json['manhaAtivo'] as bool? ?? true,
        horarioManha: json['horarioManha'] as String? ?? '08:00',
        tardeAtivo: json['tardeAtivo'] as bool? ?? false,
        horarioTarde: json['horarioTarde'] as String? ?? '17:00',
        alertaRega: json['alertaRega'] as bool? ?? true,
        alertaAdubacao: json['alertaAdubacao'] as bool? ?? true,
        alertaColheita: json['alertaColheita'] as bool? ?? true,
      );
}

/// Controlador reativo de perfil do jardineiro e lembretes da horta.
class PreferenciasController extends ChangeNotifier {
  String _nomeJardineiro = 'Júlia Martins';
  String _nivelExperiencia = 'Jardineira iniciante';
  String _localCultivo = 'Horta de apartamento';
  String _nomeHorta = 'Sua horta';
  String _urlServidorIA = defaultAiApiUrl;
  ConfiguracaoLembretes _lembretes = const ConfiguracaoLembretes();

  String get nomeJardineiro => _nomeJardineiro;
  String get primeiroNome => _nomeJardineiro.trim().split(' ').first;
  String get nivelExperiencia => _nivelExperiencia;
  String get localCultivo => _localCultivo;
  String get nomeHorta => _nomeHorta;
  String get urlServidorIA => _urlServidorIA;
  ConfiguracaoLembretes get lembretes => _lembretes;

  void atualizarPerfil({
    String? nomeJardineiro,
    String? nivelExperiencia,
    String? localCultivo,
    String? nomeHorta,
    String? urlServidorIA,
  }) {
    if (nomeJardineiro != null && nomeJardineiro.trim().isNotEmpty) {
      _nomeJardineiro = nomeJardineiro.trim();
    }
    if (nivelExperiencia != null && nivelExperiencia.trim().isNotEmpty) {
      _nivelExperiencia = nivelExperiencia.trim();
    }
    if (localCultivo != null && localCultivo.trim().isNotEmpty) {
      _localCultivo = localCultivo.trim();
    }
    if (nomeHorta != null && nomeHorta.trim().isNotEmpty) {
      _nomeHorta = nomeHorta.trim();
    }
    if (urlServidorIA != null) {
      _urlServidorIA = urlServidorIA.trim();
    }
    notifyListeners();
  }

  void atualizarLembretes(ConfiguracaoLembretes novo) {
    _lembretes = novo;
    notifyListeners();
  }

  Map<String, dynamic> toJson() => {
    'nomeJardineiro': _nomeJardineiro,
    'nivelExperiencia': _nivelExperiencia,
    'localCultivo': _localCultivo,
    'nomeHorta': _nomeHorta,
    'urlServidorIA': _urlServidorIA,
    'lembretes': _lembretes.toJson(),
  };

  void aplicarJson(Map<String, dynamic> json) {
    _nomeJardineiro = json['nomeJardineiro'] as String? ?? _nomeJardineiro;
    _nivelExperiencia =
        json['nivelExperiencia'] as String? ?? _nivelExperiencia;
    _localCultivo = json['localCultivo'] as String? ?? _localCultivo;
    _nomeHorta = json['nomeHorta'] as String? ?? _nomeHorta;
    final url = json['urlServidorIA'];
    if (url is String && url.trim().isNotEmpty) _urlServidorIA = url.trim();
    final lembretesJson = json['lembretes'];
    if (lembretesJson is Map<String, dynamic>) {
      _lembretes = ConfiguracaoLembretes.fromJson(lembretesJson);
    }
    notifyListeners();
  }
}
