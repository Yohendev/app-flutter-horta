part of '../main.dart';

/// Tela de detalhes completos de uma planta específica no cultivo.
class PlantDetailPage extends StatefulWidget {
  const PlantDetailPage({
    super.key,
    required this.planta,
    required this.rega,
    required this.onWaterChanged,
    required this.hortalica,
    this.onOpenCalendar,
  });

  final Planta planta;
  final TarefaCuidado rega;
  final ValueChanged<bool> onWaterChanged;
  final HortalicaCatalogo? hortalica;
  final VoidCallback? onOpenCalendar;

  @override
  State<PlantDetailPage> createState() => _PlantDetailPageState();
}

class _PlantDetailPageState extends State<PlantDetailPage> {
  bool get _watered => widget.rega.status == StatusTarefa.concluida;

  void _setWatered() {
    widget.onWaterChanged(!_watered);
    if (mounted) setState(() {});
  }

  Future<void> _arquivar() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Arquivar planta?'),
        content: const Text('A planta será removida do cultivo ativo.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Arquivar'),
          ),
        ],
      ),
    );
    if (!mounted || confirmar != true || !widget.planta.podeArquivar) return;
    widget.planta.arquivar();
    Navigator.pop(context);
  }

  Future<void> _registrarTratamento() async {
    final diagnostico = widget.planta.deficienciaAtiva;
    if (diagnostico == null) return;
    String descricao = '';
    final tratamento = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Registrar tratamento'),
        content: TextField(
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Tratamento aplicado'),
          onChanged: (valor) => descricao = valor,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              if (descricao.trim().isNotEmpty) {
                Navigator.pop(context, descricao);
              }
            },
            child: const Text('Registrar'),
          ),
        ],
      ),
    );
    if (!mounted || tratamento == null) return;
    setState(() => widget.planta.registrarTratamento(diagnostico, tratamento));
  }

  @override
  Widget build(BuildContext context) {
    final hortalica = widget.hortalica;
    final planta = widget.planta;
    final nomeCientifico =
        hortalica?.nomeCientifico ?? planta.especie.nomeCientifico;
    final ultimaRega = widget.rega.concluidaEm;

    return Scaffold(
      backgroundColor: _canvas,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 10, 22, 30),
          children: [
            Row(
              children: [
                _RoundIconButton(
                  icon: Icons.arrow_back_rounded,
                  onTap: () => Navigator.pop(context),
                ),
                const Spacer(),
                if (widget.onOpenCalendar != null) ...[
                  _RoundIconButton(
                    icon: Icons.calendar_month_outlined,
                    onTap: widget.onOpenCalendar!,
                  ),
                  const SizedBox(width: 8),
                ],
                if (widget.planta.podeArquivar)
                  PopupMenuButton<VoidCallback>(
                    tooltip: 'Opções da planta',
                    onSelected: (acao) => acao(),
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: _arquivar,
                        child: const Text('Arquivar planta'),
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 15),
            CatalogImage(
              imageUrl: hortalica?.imageUrl,
              height: 276,
              iconSize: 120,
              borderRadius: 29,
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        planta.apelido,
                        style: const TextStyle(
                          fontSize: 27,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (hortalica != null && hortalica.nome != planta.apelido)
                        Text(hortalica.nome),
                      if (nomeCientifico.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          nomeCientifico,
                          style: const TextStyle(
                            fontStyle: FontStyle.italic,
                            color: Color(0xFF718078),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                _HealthPill(estado: planta.estado),
              ],
            ),
            if (planta.estado == EstadoPlanta.comDeficiencia)
              TextButton(
                onPressed: _registrarTratamento,
                child: const Text('Registrar tratamento'),
              ),
            const SizedBox(height: 8),
            Text(
              'Plantio: ${_formatarData(planta.dataPlantio)} · '
              '${_diasDeCultivo(planta)} dias de cultivo',
              style: const TextStyle(color: Color(0xFF718078)),
            ),
            const SizedBox(height: 25),
            const Text(
              'Próximo cuidado',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 11),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(
                      color: Color(0xFFE8F2F9),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.water_drop_outlined,
                      color: Color(0xFF60A9D3),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _watered ? 'Planta regada' : 'Precisa ser regada',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        if (ultimaRega != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            'Última rega: ${_formatarData(ultimaRega)}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF77847C),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: _setWatered,
              style: FilledButton.styleFrom(
                backgroundColor: _sage,
                minimumSize: const Size.fromHeight(54),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(17),
                ),
              ),
              icon: Icon(
                _watered ? Icons.check_rounded : Icons.water_drop_outlined,
              ),
              label: Text(
                _watered ? 'Desfazer rega' : 'Marcar como regada',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
            if (hortalica != null) ...[
              const SizedBox(height: 25),
              DadosHortalica(hortalica: hortalica),
            ],
            const SizedBox(height: 22),
            _PrevisaoColheitaCard(
              planta: planta,
              estimativa: DiarioController.calcularEstimativaColheita(
                planta,
                hortalica,
              ),
              mesesSemeadura: hortalica?.mesesSemeadura,
            ),
            if (planta.diagnosticos.isNotEmpty ||
                planta.tratamentos.isNotEmpty) ...[
              const SizedBox(height: 24),
              const Text(
                'Histórico de diagnósticos e tratamentos',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              ...planta.diagnosticos.reversed.map(
                (diag) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            diag.achados.isEmpty
                                ? Icons.verified_outlined
                                : Icons.medical_information_outlined,
                            size: 18,
                            color: diag.achados.isEmpty ? _sage : _coral,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              diag.achados.isEmpty
                                  ? 'Análise sem deficiência'
                                  : diag.achados.first.deficiencia.nome,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          Text(
                            _formatarData(diag.realizadoEm),
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF718078),
                            ),
                          ),
                        ],
                      ),
                      if (diag.observacao.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          diag.observacao,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF5A6860),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              ...planta.tratamentos.reversed.map(
                (trat) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF3E5),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.healing_outlined,
                        size: 18,
                        color: Color(0xFF56834B),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Tratamento registrado',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              trat.descricao,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        _formatarData(trat.registradoEm),
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF566B5D),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatarData(DateTime data) {
    final dia = data.day.toString().padLeft(2, '0');
    final mes = data.month.toString().padLeft(2, '0');
    return '$dia/$mes/${data.year}';
  }
}
