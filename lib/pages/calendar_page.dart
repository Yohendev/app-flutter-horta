part of '../main.dart';

String _formatarDataCalendario(DateTime data) =>
    '${data.day.toString().padLeft(2, '0')}/'
    '${data.month.toString().padLeft(2, '0')}/${data.year}';

/// Tela de Calendário da Horta com grade mensal, previsão de colheita e diário de cuidados.
class CalendarPage extends StatefulWidget {
  const CalendarPage({
    super.key,
    required this.plantas,
    required this.diarioController,
    required this.catalogoController,
    this.plantaInicial,
  });

  final List<Planta> plantas;
  final DiarioController diarioController;
  final CatalogoController catalogoController;
  final Planta? plantaInicial;

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  static const _meses = [
    'Janeiro',
    'Fevereiro',
    'Março',
    'Abril',
    'Maio',
    'Junho',
    'Julho',
    'Agosto',
    'Setembro',
    'Outubro',
    'Novembro',
    'Dezembro',
  ];
  static const _diasSemana = ['Dom', 'Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb'];

  late int _ano;
  late int _mes;
  DateTime? _diaSelecionado;
  String? _filtroPlantaId;

  @override
  void initState() {
    super.initState();
    final hoje = DateTime.now();
    _ano = hoje.year;
    _mes = hoje.month;
    _filtroPlantaId = widget.plantaInicial?.id;
  }

  void _mudarMes(int delta) {
    final alvo = DateTime(_ano, _mes + delta, 1);
    setState(() {
      _ano = alvo.year;
      _mes = alvo.month;
    });
  }

  void _irParaHoje() {
    final hoje = DateTime.now();
    setState(() {
      _ano = hoje.year;
      _mes = hoje.month;
      _diaSelecionado = DateTime(hoje.year, hoje.month, hoje.day);
    });
  }

  Planta? get _plantaEmFoco {
    if (_filtroPlantaId != null) {
      for (final p in widget.plantas) {
        if (p.id == _filtroPlantaId) return p;
      }
    }
    return widget.plantas.isNotEmpty ? widget.plantas.first : null;
  }

  Future<void> _abrirNovoRegistro() async {
    if (widget.plantas.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Adicione uma planta antes de registrar um cuidado.'),
        ),
      );
      return;
    }

    var tipo = TipoRegistroDiario.rega;
    var plantaSelecionada = _plantaEmFoco ?? widget.plantas.first;
    var data = _diaSelecionado ?? DateTime.now();
    var notas = '';

    final confirmado = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _canvas,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            22,
            18,
            22,
            MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD5DDD4),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Registrar cuidado no diário',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Tipo de cuidado',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: TipoRegistroDiario.values.map((item) {
                    final ativo = item == tipo;
                    return ChoiceChip(
                      selected: ativo,
                      selectedColor: item.cor.withAlpha(45),
                      avatar: Icon(item.icone, size: 16, color: item.cor),
                      label: Text(item.label),
                      onSelected: (_) => setModalState(() => tipo = item),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                if (widget.plantas.length > 1) ...[
                  DropdownButtonFormField<String>(
                    initialValue: plantaSelecionada.id,
                    decoration: InputDecoration(
                      labelText: 'Planta',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    items: widget.plantas
                        .map(
                          (p) => DropdownMenuItem(
                            value: p.id,
                            child: Text(p.apelido),
                          ),
                        )
                        .toList(),
                    onChanged: (id) {
                      if (id == null) return;
                      final encontrada = widget.plantas.firstWhere(
                        (p) => p.id == id,
                      );
                      setModalState(() => plantaSelecionada = encontrada);
                    },
                  ),
                  const SizedBox(height: 12),
                ],
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Data: ${_formatarDataCalendario(data)}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () async {
                        final escolhida = await showDatePicker(
                          context: context,
                          initialDate: data,
                          firstDate: DateTime(2024),
                          lastDate: DateTime(2030),
                        );
                        if (escolhida != null) {
                          setModalState(() => data = escolhida);
                        }
                      },
                      icon: const Icon(Icons.calendar_today_rounded, size: 16),
                      label: const Text('Alterar data'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  maxLines: 3,
                  onChanged: (valor) => notas = valor,
                  decoration: InputDecoration(
                    labelText: 'Anotações (opcional)',
                    hintText: 'Ex.: Rega matinal ou adubação orgânica',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: _sage,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: () => Navigator.pop(sheetContext, true),
                    icon: const Icon(Icons.check_rounded),
                    label: const Text(
                      'Salvar no calendário',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (confirmado == true && mounted) {
      widget.diarioController.adicionar(
        plantaId: plantaSelecionada.id,
        plantaNome: plantaSelecionada.apelido,
        tipo: tipo,
        data: data,
        notas: notas,
      );
      setState(() {
        _ano = data.year;
        _mes = data.month;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _canvas,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([
            widget.diarioController,
            widget.catalogoController,
          ]),
          builder: (context, _) {
            final foco = _plantaEmFoco;
            final hortalica = foco == null
                ? null
                : widget.catalogoController.hortalicaPorId(
                    foco.especie.catalogoId,
                  );
            final estimativa = foco == null
                ? null
                : DiarioController.calcularEstimativaColheita(foco, hortalica);
            final atividades = widget.diarioController.mapaDeAtividades(
              plantaId: _filtroPlantaId,
            );
            final registros = widget.diarioController.filtrar(
              plantaId: _filtroPlantaId,
              dia: _diaSelecionado,
            );

            return ListView(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 36),
              children: [
                Row(
                  children: [
                    _RoundIconButton(
                      icon: Icons.arrow_back_rounded,
                      onTap: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Calendário da horta',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: _sage,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      onPressed: _abrirNovoRegistro,
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text(
                        'Registrar',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                if (widget.plantas.length > 1) ...[
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 36,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        ChoiceChip(
                          label: const Text('Todas'),
                          selected: _filtroPlantaId == null,
                          selectedColor: const Color(0xFFEAF3E5),
                          onSelected: (_) =>
                              setState(() => _filtroPlantaId = null),
                        ),
                        const SizedBox(width: 8),
                        ...widget.plantas.map(
                          (p) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(p.apelido),
                              selected: _filtroPlantaId == p.id,
                              selectedColor: const Color(0xFFEAF3E5),
                              onSelected: (_) =>
                                  setState(() => _filtroPlantaId = p.id),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (foco != null && estimativa != null) ...[
                  const SizedBox(height: 18),
                  _PrevisaoColheitaCard(
                    planta: foco,
                    estimativa: estimativa,
                    mesesSemeadura: hortalica?.mesesSemeadura,
                  ),
                ],
                const SizedBox(height: 18),
                _GradeCalendarioCard(
                  ano: _ano,
                  mes: _mes,
                  tituloMes: '${_meses[_mes - 1]} $_ano',
                  diasSemana: _diasSemana,
                  diaSelecionado: _diaSelecionado,
                  atividades: atividades,
                  onMesAnterior: () => _mudarMes(-1),
                  onProximoMes: () => _mudarMes(1),
                  onHoje: _irParaHoje,
                  onSelecionarDia: (dia) {
                    setState(() {
                      if (_diaSelecionado != null &&
                          chaveDataIso(_diaSelecionado!) == chaveDataIso(dia)) {
                        _diaSelecionado = null;
                      } else {
                        _diaSelecionado = dia;
                      }
                    });
                  },
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  children: TipoRegistroDiario.values
                      .map(
                        (item) => Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: item.cor,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              item.label,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF627168),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _diaSelecionado == null
                            ? 'Diário de cuidados'
                            : 'Registros em ${_formatarDataCalendario(_diaSelecionado!)}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (_diaSelecionado != null)
                      TextButton(
                        onPressed: () => setState(() => _diaSelecionado = null),
                        child: const Text('Ver todos'),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                if (registros.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.event_note_rounded,
                          size: 34,
                          color: _sage,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _diaSelecionado == null
                              ? 'Nenhum cuidado registrado ainda.'
                              : 'Nenhum registro neste dia.',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Toque em "Registrar" para acompanhar regas, adubações, podas e colheitas.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF718078),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ...registros.map(
                    (registro) => _RegistroDiarioTile(
                      registro: registro,
                      onRemover: () =>
                          widget.diarioController.remover(registro.id),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _PrevisaoColheitaCard extends StatelessWidget {
  const _PrevisaoColheitaCard({
    required this.planta,
    required this.estimativa,
    this.mesesSemeadura,
  });

  final Planta planta;
  final EstimativaColheita estimativa;
  final List<String>? mesesSemeadura;

  @override
  Widget build(BuildContext context) {
    final pct = (estimativa.progresso * 100).round();
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _yellow,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.agriculture_outlined, color: _ink, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Previsão de colheita · ${planta.apelido}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(190),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '$pct%',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: estimativa.progresso,
              minHeight: 8,
              backgroundColor: Colors.white.withAlpha(150),
              valueColor: const AlwaysStoppedAnimation<Color>(_sage),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            estimativa.prontaParaColheita
                ? 'Período estimado de colheita atingido!'
                : 'Dia ${estimativa.diasCultivo} de ${estimativa.cicloTotalDias} · '
                      'Faltam ~${estimativa.diasRestantes} dias '
                      '(previsão: ${_formatarDataCalendario(estimativa.dataPrevista)})',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
          if (mesesSemeadura != null && mesesSemeadura!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'Época indicada de semeadura: ${mesesSemeadura!.join(', ')}',
              style: const TextStyle(fontSize: 11, color: Color(0xFF3E4E43)),
            ),
          ],
        ],
      ),
    );
  }
}

class _GradeCalendarioCard extends StatelessWidget {
  const _GradeCalendarioCard({
    required this.ano,
    required this.mes,
    required this.tituloMes,
    required this.diasSemana,
    required this.diaSelecionado,
    required this.atividades,
    required this.onMesAnterior,
    required this.onProximoMes,
    required this.onHoje,
    required this.onSelecionarDia,
  });

  final int ano;
  final int mes;
  final String tituloMes;
  final List<String> diasSemana;
  final DateTime? diaSelecionado;
  final Map<String, Set<TipoRegistroDiario>> atividades;
  final VoidCallback onMesAnterior;
  final VoidCallback onProximoMes;
  final VoidCallback onHoje;
  final ValueChanged<DateTime> onSelecionarDia;

  @override
  Widget build(BuildContext context) {
    final primeiroDia = DateTime(ano, mes, 1);
    final offset = primeiroDia.weekday % 7; // Dom = 0, Seg = 1, ... Sáb = 6
    final totalDias = DateTime(ano, mes + 1, 0).day;
    final hojeChave = chaveDataIso(DateTime.now());
    final selecionadoChave = diaSelecionado == null
        ? null
        : chaveDataIso(diaSelecionado!);
    final totalCelulas = offset + totalDias;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                tooltip: 'Mês anterior',
                onPressed: onMesAnterior,
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Expanded(
                child: Text(
                  tituloMes,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              TextButton(
                onPressed: onHoje,
                style: TextButton.styleFrom(
                  foregroundColor: _sage,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: Size.zero,
                ),
                child: const Text(
                  'Hoje',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                ),
              ),
              IconButton(
                tooltip: 'Próximo mês',
                onPressed: onProximoMes,
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: diasSemana
                .map(
                  (d) => Expanded(
                    child: Text(
                      d,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF718078),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 6,
              crossAxisSpacing: 4,
              childAspectRatio: 0.95,
            ),
            itemCount: totalCelulas,
            itemBuilder: (_, index) {
              if (index < offset) return const SizedBox.shrink();
              final diaNum = index - offset + 1;
              final data = DateTime(ano, mes, diaNum);
              final chave = chaveDataIso(data);
              final ehHoje = chave == hojeChave;
              final selecionado = chave == selecionadoChave;
              final tipos = atividades[chave]?.toList() ?? const [];

              return InkWell(
                onTap: () => onSelecionarDia(data),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  decoration: BoxDecoration(
                    color: selecionado
                        ? _sage
                        : ehHoje
                        ? const Color(0xFFEAF3E5)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$diaNum',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: ehHoje || selecionado
                              ? FontWeight.w800
                              : FontWeight.w600,
                          color: selecionado ? Colors.white : _ink,
                        ),
                      ),
                      const SizedBox(height: 3),
                      if (tipos.isNotEmpty)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: tipos
                              .take(3)
                              .map(
                                (t) => Container(
                                  width: 5,
                                  height: 5,
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 1,
                                  ),
                                  decoration: BoxDecoration(
                                    color: selecionado ? Colors.white : t.cor,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              )
                              .toList(),
                        )
                      else
                        const SizedBox(height: 5),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _RegistroDiarioTile extends StatelessWidget {
  const _RegistroDiarioTile({
    required this.registro,
    required this.onRemover,
  });

  final RegistroDiario registro;
  final VoidCallback onRemover;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: registro.tipo.cor.withAlpha(35),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(registro.tipo.icone, color: registro.tipo.cor, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${registro.tipo.label} · ${registro.plantaNome}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  Text(
                    _formatarDataCalendario(registro.data),
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF718078),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                registro.notas,
                style: const TextStyle(fontSize: 12, color: Color(0xFF5A6860)),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Remover registro',
          onPressed: onRemover,
          icon: const Icon(
            Icons.delete_outline_rounded,
            size: 19,
            color: Color(0xFF9BA49D),
          ),
        ),
      ],
    ),
  );
}
