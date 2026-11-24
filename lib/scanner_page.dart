import 'package:flutter/material.dart';

import 'diagnostico_saude.dart';
import 'modelos_horta.dart';

const _sage = Color(0xFF97BA7F);
const _coral = Color(0xFFF9998D);
const _yellow = Color(0xFFFFE04E);
const _ink = Color(0xFF23352B);
const _canvas = Color(0xFFF8F8F3);

class ScannerPage extends StatefulWidget {
  const ScannerPage({
    super.key,
    required this.planta,
    required this.deficiencia,
  });

  final Planta planta;
  final Deficiencia deficiencia;

  @override
  State<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends State<ScannerPage> {
  bool _permissaoCamera = true;
  bool _temConexao = true;
  bool _boaIluminacao = true;
  bool _focoNitido = true;
  String _modoSimulacao = 'deficiencia';
  bool _analisando = false;
  Diagnostico? _diagnosticoAtual;

  @override
  void initState() {
    super.initState();
    if (widget.planta.diagnosticos.isNotEmpty) {
      _diagnosticoAtual = widget.planta.diagnosticos.last;
    }
  }

  Future<void> _capturarEAnalisar() async {
    // A1: Permissão da câmera negada
    if (!_permissaoCamera) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Permissão da câmera negada'),
          content: const Text(
            'A câmera é necessária para fotografar a folha. '
            'Abra as configurações para permitir ou cancele.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(ctx);
                setState(() => _permissaoCamera = true);
              },
              child: const Text('Abrir configurações'),
            ),
          ],
        ),
      );
      return;
    }

    final controller = ControladorDiagnosticoUC07(
      servicoIA: ServicoAnaliseFolhaIASimulado(
        deficienciaPadrao: widget.deficiencia,
        simularFalha: _modoSimulacao == 'falha',
        simularInconclusivo: _modoSimulacao == 'inconclusivo',
        simularSaudavel: _modoSimulacao == 'saudavel',
      ),
    );

    // A2: Foto sem qualidade suficiente (nada enviado/criado)
    if (!controller.validarQualidadeImagem(
      boaIluminacao: _boaIluminacao,
      focoNitido: _focoNitido,
    )) {
      final motivo = !_boaIluminacao
          ? 'Iluminação insuficiente. Enquadre a folha em boa luz.'
          : 'Foco insuficiente. Ajuste a distância da câmera.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: _coral,
          content: Text(
            motivo,
            style: const TextStyle(color: _ink, fontWeight: FontWeight.w700),
          ),
        ),
      );
      return;
    }

    setState(() => _analisando = true);

    final agora = DateTime.now();
    final diag = await controller.executar(
      planta: widget.planta,
      uriImagem:
          'file:///folha_${widget.planta.id}_${agora.millisecondsSinceEpoch}.jpg',
      capturadaEm: agora,
      temConexao: _temConexao && _modoSimulacao != 'falha',
    );

    if (!mounted) return;
    setState(() {
      _analisando = false;
      _diagnosticoAtual = diag;
    });
  }

  Future<void> _selecionarEspecieManual(Diagnostico diag) async {
    const especies = [
      'Alface crespa',
      'Manjericão',
      'Tomate cereja',
      'Hortelã',
    ];
    final escolhida = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Confirmar espécie manualmente',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
            ),
            for (final nome in especies)
              ListTile(
                leading: const Icon(Icons.eco_outlined, color: _sage),
                title: Text(nome),
                onTap: () => Navigator.pop(ctx, nome),
              ),
          ],
        ),
      ),
    );

    if (escolhida == null || !mounted) return;

    if (widget.planta.podeEscanear) {
      final agora = DateTime.now();
      final novo = widget.planta.iniciarDiagnostico(
        realizadoEm: agora,
        uri: diag.imagem.uri,
        capturadaEm: diag.imagem.capturadaEm,
      );
      novo.adicionarAchado(
        confianca: 0.75,
        severidade: Severidade.moderada,
        recomendacao:
            'Acompanhe as folhas da espécie $escolhida e ajuste a adubação se necessário.',
        deficiencia: widget.deficiencia,
      );
      novo.finalizar(
        StatusDiagnostico.concluido,
        '${widget.deficiencia.nome} ($escolhida — manual).',
      );
      setState(() => _diagnosticoAtual = novo);
    }
  }

  @override
  Widget build(BuildContext context) {
    final historico = widget.planta.diagnosticos.reversed.toList();

    return Scaffold(
      backgroundColor: _canvas,
      appBar: AppBar(
        backgroundColor: _canvas,
        title: Text(
          'Scanner • ${widget.planta.apelido}',
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              children: [
                const Text(
                  'Enquadre a folha em boa iluminação antes de capturar.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: _sage,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: _analisando ? null : _capturarEAnalisar,
                    icon: _analisando
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.document_scanner_outlined),
                    label: Text(
                      _analisando ? 'Analisando...' : 'Escanear folha',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Simular condições (UC-07)',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Permissão da câmera (A1)'),
                  value: _permissaoCamera,
                  onChanged: (v) => setState(() => _permissaoCamera = v),
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Conexão com internet (A3)'),
                  value: _temConexao,
                  onChanged: (v) => setState(() => _temConexao = v),
                ),
                Row(
                  children: [
                    Expanded(
                      child: FilterChip(
                        label: const Text('Boa luz'),
                        selected: _boaIluminacao,
                        onSelected: (v) => setState(() => _boaIluminacao = v),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilterChip(
                        label: const Text('Foco nítido'),
                        selected: _focoNitido,
                        onSelected: (v) => setState(() => _focoNitido = v),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: _modoSimulacao,
                  decoration: const InputDecoration(
                    labelText: 'Cenário de retorno',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'deficiencia',
                      child: Text('Deficiência encontrada'),
                    ),
                    DropdownMenuItem(
                      value: 'saudavel',
                      child: Text('Planta saudável (A5)'),
                    ),
                    DropdownMenuItem(
                      value: 'inconclusivo',
                      child: Text('Não identificada (A4)'),
                    ),
                    DropdownMenuItem(
                      value: 'falha',
                      child: Text('IA indisponível (A3)'),
                    ),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _modoSimulacao = v);
                  },
                ),
              ],
            ),
          ),
          if (_diagnosticoAtual != null) ...[
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: _yellow.withValues(alpha: .35),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Resultado: ${_diagnosticoAtual!.status.name}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _diagnosticoAtual!.observacao,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  for (final achado in _diagnosticoAtual!.achados) ...[
                    const Divider(height: 18),
                    Text(
                      '${achado.deficiencia.nome} • '
                      'Confiança: ${(achado.confianca * 100).toStringAsFixed(0)}% • '
                      'Severidade: ${achado.severidade.name}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      achado.recomendacao,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ],
                  const SizedBox(height: 10),
                  const Text(
                    ControladorDiagnosticoUC07.avisoAgronomico,
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                  if (_diagnosticoAtual!.status ==
                      StatusDiagnostico.falhou) ...[
                    const SizedBox(height: 10),
                    FilledButton(
                      onPressed: _capturarEAnalisar,
                      child: const Text('Tentar novamente'),
                    ),
                  ],
                  if (_diagnosticoAtual!.status ==
                      StatusDiagnostico.inconclusivo) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      children: [
                        FilledButton(
                          onPressed: () =>
                              _selecionarEspecieManual(_diagnosticoAtual!),
                          child: const Text('Escolher espécie'),
                        ),
                        OutlinedButton(
                          onPressed: _capturarEAnalisar,
                          child: const Text('Recapturar'),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 22),
          const Text(
            'Histórico da planta',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          for (final d in historico) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.history_rounded, color: _sage),
                title: Text(
                  d.observacao.isEmpty ? d.status.name : d.observacao,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
                subtitle: Text(
                  'Status: ${d.status.name} • Img: ${d.imagem.id.substring(0, 8)}',
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
