class ResultadoAnalise {
  const ResultadoAnalise({
    required this.status,
    this.doenca,
    this.confianca,
    this.severidade,
    this.recomendacao,
    this.resumo,
  });

  final String status; // 'doente', 'saudavel', 'nao_e_planta', 'desconhecida'
  final String? doenca;
  final double? confianca;
  final String? severidade;
  final String? recomendacao;
  final String? resumo;

  factory ResultadoAnalise.fromJson(Map<String, dynamic> json) {
    final rawDoenca = json['doenca']?.toString().trim();
    final rawConfianca = json['confianca'];
    final confianca = rawConfianca is num
        ? rawConfianca.toDouble().clamp(0.0, 1.0)
        : double.tryParse(rawConfianca?.toString() ?? '')?.clamp(0.0, 1.0);
    final rawRecomendacao = json['recomendacao']?.toString().trim();
    final rawResumo = json['resumo']?.toString().trim();
    final rawSeveridade = json['severidade']?.toString().trim().toLowerCase();

    return ResultadoAnalise(
      status: (json['status']?.toString().trim() ?? 'desconhecida')
          .toLowerCase(),
      doenca:
          (rawDoenca == null ||
              rawDoenca.isEmpty ||
              rawDoenca.toLowerCase() == 'null')
          ? null
          : rawDoenca,
      confianca: confianca,
      severidade: rawSeveridade == null || rawSeveridade.isEmpty
          ? null
          : rawSeveridade,
      recomendacao: rawRecomendacao == null || rawRecomendacao.isEmpty
          ? null
          : rawRecomendacao,
      resumo: rawResumo == null || rawResumo.isEmpty ? null : rawResumo,
    );
  }
}
