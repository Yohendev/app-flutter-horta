import 'dart:convert';

import '../controllers/diario_controller.dart';
import '../controllers/preferencias_controller.dart';
import '../modelos/hortalica_catalogo.dart';
import '../modelos_horta.dart';
import 'horta_storage_stub.dart'
    if (dart.library.io) 'horta_storage_io.dart'
    as storage_io;

/// Snapshot serializável de uma planta cultivada para persistência/backup.
class PlantaSnapshot {
  const PlantaSnapshot({
    required this.apelido,
    required this.nomePopular,
    required this.nomeCientifico,
    required this.dataPlantio,
    required this.regada,
    required this.luzConcluida,
    this.catalogoId,
  });

  final String apelido;
  final String nomePopular;
  final String nomeCientifico;
  final String? catalogoId;
  final DateTime dataPlantio;
  final bool regada;
  final bool luzConcluida;

  Map<String, dynamic> toJson() => {
    'apelido': apelido,
    'nomePopular': nomePopular,
    'nomeCientifico': nomeCientifico,
    'catalogoId': catalogoId,
    'dataPlantio': chaveDataIso(dataPlantio),
    'regada': regada,
    'luzConcluida': luzConcluida,
  };

  factory PlantaSnapshot.fromJson(Map<String, dynamic> json) {
    final partes = (json['dataPlantio'] as String? ?? '').split('-');
    final agora = DateTime.now();
    final data = partes.length == 3
        ? DateTime(
            int.tryParse(partes[0]) ?? agora.year,
            int.tryParse(partes[1]) ?? agora.month,
            int.tryParse(partes[2]) ?? agora.day,
          )
        : DateTime(agora.year, agora.month, agora.day);
    return PlantaSnapshot(
      apelido: (json['apelido'] as String? ?? 'Planta').trim(),
      nomePopular: (json['nomePopular'] as String? ?? 'Planta').trim(),
      nomeCientifico: (json['nomeCientifico'] as String? ?? '').trim(),
      catalogoId: json['catalogoId'] as String?,
      dataPlantio: data,
      regada: json['regada'] as bool? ?? false,
      luzConcluida: json['luzConcluida'] as bool? ?? false,
    );
  }
}

/// Estado completo exportado ou restaurado da horta.
class HortaBackupPayload {
  const HortaBackupPayload({
    required this.plantas,
    required this.registrosDiario,
    required this.favoritos,
    required this.fases,
    required this.preferencias,
  });

  final List<PlantaSnapshot> plantas;
  final List<RegistroDiario> registrosDiario;
  final List<String> favoritos;
  final Map<String, FaseCrescimento> fases;
  final Map<String, dynamic> preferencias;
}

/// Serviço de persistência local e backup/restauração em JSON.
class HortaStorageService {
  static const String schemaVersion = '1.0.0';

  String montarBackupJson({
    required List<Planta> plantasAtivas,
    required DiarioController diario,
    required PreferenciasController preferencias,
    required List<String> favoritos,
    required Map<String, FaseCrescimento> fases,
  }) {
    final plantasJson = plantasAtivas.map((planta) {
      final rega = planta.tarefas.where((t) => t.tipo == TipoCuidado.rega);
      final luz = planta.tarefas.where((t) => t.tipo == TipoCuidado.luz);
      return PlantaSnapshot(
        apelido: planta.apelido,
        nomePopular: planta.especie.nomePopular,
        nomeCientifico: planta.especie.nomeCientifico,
        catalogoId: planta.especie.catalogoId,
        dataPlantio: planta.dataPlantio,
        regada:
            rega.isNotEmpty && rega.first.status == StatusTarefa.concluida,
        luzConcluida:
            luz.isNotEmpty && luz.first.status == StatusTarefa.concluida,
      ).toJson();
    }).toList();

    final payload = {
      'schemaVersion': schemaVersion,
      'exportadoEm': DateTime.now().toIso8601String(),
      'preferencias': preferencias.toJson(),
      'favoritos': favoritos,
      'fases': fases.map((k, v) => MapEntry(k, v.name)),
      'plantas': plantasJson,
      'diario': diario.registros.map((r) => r.toJson()).toList(),
    };

    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  HortaBackupPayload? decodificarBackupJson(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      if (decoded['plantas'] is! List) return null;

      final plantas = (decoded['plantas'] as List)
          .whereType<Map<String, dynamic>>()
          .map(PlantaSnapshot.fromJson)
          .toList();

      final diario = (decoded['diario'] as List? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(RegistroDiario.fromJson)
          .toList();

      final favoritos = (decoded['favoritos'] as List? ?? const [])
          .whereType<String>()
          .toList();

      final fasesRaw = decoded['fases'];
      final fases = <String, FaseCrescimento>{};
      if (fasesRaw is Map) {
        for (final entry in fasesRaw.entries) {
          final fase = FaseCrescimento.values.firstWhere(
            (f) => f.name == entry.value,
            orElse: () => FaseCrescimento.semeadura,
          );
          fases[entry.key.toString()] = fase;
        }
      }

      final preferencias = decoded['preferencias'] is Map<String, dynamic>
          ? decoded['preferencias'] as Map<String, dynamic>
          : <String, dynamic>{};

      return HortaBackupPayload(
        plantas: plantas,
        registrosDiario: diario,
        favoritos: favoritos,
        fases: fases,
        preferencias: preferencias,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> salvarLocal(String jsonConteudo) =>
      storage_io.gravarArquivoEstado(jsonConteudo);

  Future<HortaBackupPayload?> carregarLocal() async {
    final raw = await storage_io.lerArquivoEstado();
    if (raw == null || raw.trim().isEmpty) return null;
    return decodificarBackupJson(raw);
  }
}
