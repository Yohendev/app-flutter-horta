import 'package:flutter/material.dart';

import '../modelos/hortalica_catalogo.dart';
import '../modelos_horta.dart';

/// Tipos de cuidado registrados no calendário e diário da horta.
enum TipoRegistroDiario {
  rega('Rega', Icons.water_drop_outlined, Color(0xFF5BA9D8)),
  adubacao('Adubação', Icons.spa_outlined, Color(0xFF38A169)),
  poda('Poda', Icons.content_cut_rounded, Color(0xFFED8936)),
  colheita('Colheita', Icons.agriculture_outlined, Color(0xFFE6AF2B)),
  observacao('Observação', Icons.edit_note_rounded, Color(0xFF97BA7F));

  const TipoRegistroDiario(this.label, this.icone, this.cor);

  final String label;
  final IconData icone;
  final Color cor;

  static TipoRegistroDiario fromName(String? value) => values.firstWhere(
    (item) => item.name == value,
    orElse: () => TipoRegistroDiario.observacao,
  );
}

/// Registro individual de cuidado no calendário da horta.
class RegistroDiario {
  const RegistroDiario({
    required this.id,
    required this.plantaId,
    required this.plantaNome,
    required this.tipo,
    required this.data,
    required this.notas,
  });

  final String id;
  final String plantaId;
  final String plantaNome;
  final TipoRegistroDiario tipo;
  final DateTime data;
  final String notas;

  String get chaveData => chaveDataIso(data);

  Map<String, dynamic> toJson() => {
    'id': id,
    'plantaId': plantaId,
    'plantaNome': plantaNome,
    'tipo': tipo.name,
    'data': chaveData,
    'notas': notas,
  };

  factory RegistroDiario.fromJson(Map<String, dynamic> json) {
    final partes = (json['data'] as String? ?? '').split('-');
    final agora = DateTime.now();
    final data = partes.length == 3
        ? DateTime(
            int.tryParse(partes[0]) ?? agora.year,
            int.tryParse(partes[1]) ?? agora.month,
            int.tryParse(partes[2]) ?? agora.day,
          )
        : DateTime(agora.year, agora.month, agora.day);
    return RegistroDiario(
      id: json['id'] as String? ?? '${agora.microsecondsSinceEpoch}',
      plantaId: json['plantaId'] as String? ?? '',
      plantaNome: json['plantaNome'] as String? ?? 'Planta',
      tipo: TipoRegistroDiario.fromName(json['tipo'] as String?),
      data: data,
      notas: json['notas'] as String? ?? '',
    );
  }
}

/// Resumo do ciclo de desenvolvimento e previsão de colheita de uma planta.
class EstimativaColheita {
  const EstimativaColheita({
    required this.diasCultivo,
    required this.cicloTotalDias,
    required this.diasRestantes,
    required this.progresso,
    required this.dataPrevista,
  });

  final int diasCultivo;
  final int cicloTotalDias;
  final int diasRestantes;
  final double progresso;
  final DateTime dataPrevista;

  bool get prontaParaColheita => diasRestantes == 0;
}

String chaveDataIso(DateTime data) =>
    '${data.year.toString().padLeft(4, '0')}-'
    '${data.month.toString().padLeft(2, '0')}-'
    '${data.day.toString().padLeft(2, '0')}';

/// Controlador reativo do calendário e diário de cuidados da horta.
class DiarioController extends ChangeNotifier {
  DiarioController({List<RegistroDiario>? registrosIniciais}) {
    if (registrosIniciais != null) {
      _registros.addAll(registrosIniciais);
    }
  }

  final List<RegistroDiario> _registros = [];
  int _sequencia = 0;

  List<RegistroDiario> get registros => List.unmodifiable(_registros);

  void inicializarExemplosSeVazio(Planta plantaInicial) {
    if (_registros.isNotEmpty) return;
    final hoje = _somenteData(DateTime.now());
    _registros.addAll([
      RegistroDiario(
        id: 'seed-1',
        plantaId: plantaInicial.id,
        plantaNome: plantaInicial.apelido,
        tipo: TipoRegistroDiario.rega,
        data: hoje.subtract(const Duration(days: 1)),
        notas: 'Rega matinal mantendo o solo úmido sem encharcar.',
      ),
      RegistroDiario(
        id: 'seed-2',
        plantaId: plantaInicial.id,
        plantaNome: plantaInicial.apelido,
        tipo: TipoRegistroDiario.adubacao,
        data: hoje.subtract(const Duration(days: 4)),
        notas: 'Aplicação leve de húmus de minhoca ao redor do caule.',
      ),
      RegistroDiario(
        id: 'seed-3',
        plantaId: plantaInicial.id,
        plantaNome: plantaInicial.apelido,
        tipo: TipoRegistroDiario.poda,
        data: hoje.subtract(const Duration(days: 8)),
        notas: 'Retirada de folhas externas amareladas para estimular brotação.',
      ),
    ]);
  }

  void adicionar({
    required String plantaId,
    required String plantaNome,
    required TipoRegistroDiario tipo,
    required DateTime data,
    required String notas,
  }) {
    final texto = notas.trim().isEmpty ? '${tipo.label} registrada.' : notas.trim();
    _registros.insert(
      0,
      RegistroDiario(
        id: 'log-${DateTime.now().microsecondsSinceEpoch}-${++_sequencia}',
        plantaId: plantaId,
        plantaNome: plantaNome,
        tipo: tipo,
        data: _somenteData(data),
        notas: texto,
      ),
    );
    notifyListeners();
  }

  void remover(String id) {
    _registros.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  void substituirTodos(List<RegistroDiario> novos) {
    _registros
      ..clear()
      ..addAll(novos);
    notifyListeners();
  }

  List<RegistroDiario> filtrar({String? plantaId, DateTime? dia}) {
    final chave = dia == null ? null : chaveDataIso(dia);
    final resultado = _registros.where((item) {
      if (plantaId != null && item.plantaId != plantaId) return false;
      if (chave != null && item.chaveData != chave) return false;
      return true;
    }).toList();
    resultado.sort((a, b) => b.data.compareTo(a.data));
    return resultado;
  }

  Map<String, Set<TipoRegistroDiario>> mapaDeAtividades({String? plantaId}) {
    final mapa = <String, Set<TipoRegistroDiario>>{};
    for (final item in _registros) {
      if (plantaId != null && item.plantaId != plantaId) continue;
      mapa.putIfAbsent(item.chaveData, () => <TipoRegistroDiario>{}).add(item.tipo);
    }
    return mapa;
  }

  /// Calcula o ciclo estimado até a colheita com base na ficha técnica ou categoria.
  static EstimativaColheita calcularEstimativaColheita(
    Planta planta,
    HortalicaCatalogo? hortalica, {
    DateTime? referencia,
  }) {
    final hoje = _somenteData(referencia ?? DateTime.now());
    final plantio = _somenteData(planta.dataPlantio);
    final diasCultivo = hoje.difference(plantio).inDays < 0
        ? 0
        : hoje.difference(plantio).inDays;
    final cicloTotal = _extrairCicloDias(hortalica);
    final restantes = (cicloTotal - diasCultivo).clamp(0, cicloTotal);
    final progresso = (diasCultivo / cicloTotal).clamp(0.0, 1.0);
    return EstimativaColheita(
      diasCultivo: diasCultivo,
      cicloTotalDias: cicloTotal,
      diasRestantes: restantes,
      progresso: progresso,
      dataPrevista: plantio.add(Duration(days: cicloTotal)),
    );
  }

  static int _extrairCicloDias(HortalicaCatalogo? hortalica) {
    final texto = hortalica?.tempoColheita ?? '';
    final faixa = RegExp(r'(\d+)\s*(?:a|–|-)\s*(\d+)').firstMatch(texto);
    if (faixa != null) {
      final min = int.tryParse(faixa.group(1) ?? '');
      final max = int.tryParse(faixa.group(2) ?? '');
      if (min != null && max != null && max > 0) {
        return ((min + max) / 2).round();
      }
    }
    final unico = RegExp(r'(\d+)').firstMatch(texto);
    if (unico != null) {
      final valor = int.tryParse(unico.group(1) ?? '');
      if (valor != null && valor > 0) return valor;
    }
    return switch (hortalica?.categoria) {
      CategoriaHortalica.folhas => 45,
      CategoriaHortalica.ervas => 60,
      CategoriaHortalica.raizes => 75,
      CategoriaHortalica.frutos => 85,
      null => 60,
    };
  }

  static DateTime _somenteData(DateTime d) => DateTime(d.year, d.month, d.day);
}
