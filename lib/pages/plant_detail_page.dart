part of '../main.dart';

class PlantDetailPage extends StatefulWidget {
  const PlantDetailPage({
    super.key,
    required this.planta,
    required this.rega,
    required this.onWaterChanged,
    required this.catalogoController,
  });
  final Planta planta;
  final TarefaCuidado rega;
  final ValueChanged<bool> onWaterChanged;
  final CatalogoController catalogoController;
  @override
  State<PlantDetailPage> createState() => _PlantDetailPageState();
}

// É a tela de detalhes completos de uma planta específica (neste caso, demonstrando a Alface crespa / Lactuca sativa).
class _PlantDetailPageState extends State<PlantDetailPage> {
  bool get _watered => widget.rega.status == StatusTarefa.concluida;

  void _setWatered() {
    final novoEstado = !_watered;
    widget.onWaterChanged(novoEstado);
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
  Widget build(BuildContext context) => Scaffold(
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
          Container(
            height: 276,
            decoration: BoxDecoration(
              color: const Color(0xFFE6EFE0),
              borderRadius: BorderRadius.circular(29),
            ),
            child: const Center(
              child: _PlantArtwork(size: 245, potColor: _peach),
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.planta.apelido,
                      style: TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (widget.planta.especie.nomeCientifico.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        widget.planta.especie.nomeCientifico,
                        style: const TextStyle(
                          fontStyle: FontStyle.italic,
                          color: Color(0xFF718078),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              _HealthPill(estado: widget.planta.estado),
            ],
          ),
          if (widget.planta.estado == EstadoPlanta.comDeficiencia)
            TextButton(
              onPressed: _registrarTratamento,
              child: const Text('Registrar tratamento'),
            ),
          const SizedBox(height: 21),
          const Row(
            children: [
              _PlantMetric(
                icon: Icons.water_drop_outlined,
                label: 'Água',
                value: 'A cada 2 dias',
                color: Color(0xFF60A9D3),
              ),
              SizedBox(width: 9),
              _PlantMetric(
                icon: Icons.wb_sunny_outlined,
                label: 'Luz',
                value: 'Sol suave',
                color: Color(0xFFE6AF2B),
              ),
              SizedBox(width: 9),
              _PlantMetric(
                icon: Icons.thermostat_outlined,
                label: 'Clima',
                value: '15°–25°',
                color: _coral,
              ),
            ],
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
                      const SizedBox(height: 2),
                      Text(
                        _watered
                            ? 'O solo está recebendo água suficiente.'
                            : 'Toque o solo: ele está quase seco.',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF77847C),
                        ),
                      ),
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
              _watered ? 'Planta regada' : 'Marcar como regada',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    ),
  );
}

// É a tela de detalhes completos de uma planta específica (neste caso, demonstrando a Alface crespa / Lactuca sativa).
class _PlantMetric extends StatelessWidget {
  const _PlantMetric({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 21),
          const SizedBox(height: 5),
          Text(
            label,
            style: const TextStyle(color: Color(0xFF738078), fontSize: 10),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    ),
  );
}

/// Placeholder temporário para a tela de Scanner/Diagnóstico.
