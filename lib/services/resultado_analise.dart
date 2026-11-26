class ResultadoAnalise {
  final String status; // 'doente', 'saudavel', 'nao_e_planta', 'desconhecida'
  final String? doenca;

  ResultadoAnalise({
    required this.status,
    this.doenca,
  });

  factory ResultadoAnalise.fromJson(Map<String, dynamic> json) {
    final rawDoenca = json['doenca']?.toString().trim();
    return ResultadoAnalise(
      status: (json['status']?.toString().trim() ?? 'desconhecida').toLowerCase(),
      doenca: (rawDoenca == null || rawDoenca.isEmpty || rawDoenca.toLowerCase() == 'null')
          ? null
          : rawDoenca,
    );
  }
}