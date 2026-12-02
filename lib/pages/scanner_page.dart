part of '../main.dart';

/// Tela de diagnóstico visual por escaneamento de folha (câmera ou galeria).
class ScannerPage extends StatefulWidget {
  const ScannerPage({
    super.key,
    required this.planta,
    required this.deficiencia,
    this.doencasArtigos = const [],
    this.urlServidorIA,
    this.aiService,
  });

  final Planta planta;
  final Deficiencia deficiencia;
  final List<String> doencasArtigos;
  final String? urlServidorIA;
  final PlantAiApiService? aiService;

  @override
  State<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends State<ScannerPage> {
  late final PlantAiApiService _aiService =
      widget.aiService ?? PlantAiApiService(baseUrl: widget.urlServidorIA);
  final DiagnosticoController _diagnosticoController = DiagnosticoController();
  final ImagePicker _imagePicker = ImagePicker();

  Future<XFile?> Function()? _capturarFotoCallback;
  Diagnostico? _diagnostico;
  bool _analisando = false;

  Future<void> _scan() async {
    if (_diagnostico != null || _analisando || !widget.planta.podeEscanear) {
      return;
    }

    if (_capturarFotoCallback == null) {
      await _executarDiagnosticoSimulado();
      return;
    }

    setState(() => _analisando = true);

    try {
      final XFile? foto = await _capturarFotoCallback!.call();
      if (!mounted) return;
      if (foto == null) {
        setState(() => _analisando = false);
        await _executarDiagnosticoSimulado();
        return;
      }

      await _analisarFoto(foto);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao analisar a foto: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _analisando = false);
      }
    }
  }

  Future<void> _escolherDaGaleria() async {
    if (_diagnostico != null || _analisando || !widget.planta.podeEscanear) {
      return;
    }
    try {
      final foto = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (!mounted || foto == null) return;
      setState(() => _analisando = true);
      await _analisarFoto(foto);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao abrir a galeria: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _analisando = false);
      }
    }
  }

  Future<void> _analisarFoto(XFile foto) async {
    final listaDoencas = widget.doencasArtigos.isNotEmpty
        ? widget.doencasArtigos
        : [widget.deficiencia.nome];

    final resultadoIA = await _aiService.analisarPlanta(
      foto,
      listaDoencas,
      plantaNome: widget.planta.especie.nomePopular,
    );

    if (!mounted) return;

    final decisao = _diagnosticoController.avaliarResultado(
      resultadoIA,
      listaDoencas,
    );

    switch (decisao.acao) {
      case AcaoDiagnostico.abrirPopupDoenca:
        await _mostrarPopupDoencaReconhecida(
          decisao.doencaCorrespondente!,
          foto.path,
          resultadoIA,
        );
        break;

      case AcaoDiagnostico.pedirNovaFoto:
        await _mostrarDialogoNovaFoto(decisao.mensagem);
        break;

      case AcaoDiagnostico.avisoNaoReconhecida:
        await _mostrarAvisoNaoReconhecida(decisao.mensagem);
        break;
    }
  }

  Future<void> _executarDiagnosticoSimulado() async {
    final reavaliacao = widget.planta.estado == EstadoPlanta.emRecuperacao;
    final resultado = reavaliacao
        ? await showDialog<bool>(
            context: context,
            builder: (dialogContext) => AlertDialog(
              title: const Text('Resultado da reavaliação simulada'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Sem deficiência'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: const Text('Deficiência persiste'),
                ),
              ],
            ),
          )
        : true;

    if (!mounted || resultado == null || !widget.planta.podeEscanear) return;

    final agora = DateTime.now();
    final diagnostico = widget.planta.iniciarDiagnostico(
      realizadoEm: agora,
      uri: 'horta-demo:/folha',
      capturadaEm: agora,
    );

    setState(() => _diagnostico = diagnostico);
    await WidgetsBinding.instance.endOfFrame;

    if (!mounted) {
      diagnostico.finalizar(StatusDiagnostico.falhou, 'Escaneamento interrompido');
      return;
    }

    if (resultado) {
      diagnostico.adicionarAchado(
        confianca: 0.7,
        severidade: Severidade.leve,
        recomendacao:
            'Adicione composto orgânico ao solo.\n'
            'Regue sem encharcar e acompanhe por 7 dias.',
        deficiencia: widget.deficiencia,
      );
    }
    diagnostico.finalizar(
      StatusDiagnostico.concluido,
      resultado ? 'Análise concluída agora' : 'Sem deficiência na reavaliação simulada',
    );
    if (mounted) setState(() {});
  }

  Future<void> _mostrarPopupDoencaReconhecida(
    String nomeDoenca,
    String caminhoFoto,
    ResultadoAnalise resultadoIA,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(nomeDoenca),
        content: Text(
          resultadoIA.resumo ??
              'Doença reconhecida de acordo com os artigos listados no app.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Tirar outra foto'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              _confirmarDiagnosticoNoEstado(
                nomeDoenca,
                caminhoFoto,
                resultadoIA,
              );
            },
            child: const Text('Ver diagnóstico'),
          ),
        ],
      ),
    );
  }

  void _confirmarDiagnosticoNoEstado(
    String nomeDoenca,
    String caminhoFoto,
    ResultadoAnalise resultadoIA,
  ) {
    final agora = DateTime.now();
    final diagnostico = widget.planta.iniciarDiagnostico(
      realizadoEm: agora,
      uri: caminhoFoto,
      capturadaEm: agora,
    );

    final severidade = switch (resultadoIA.severidade) {
      'grave' => Severidade.grave,
      'moderada' => Severidade.moderada,
      _ => Severidade.leve,
    };

    final deficienciaDetectada = Deficiencia(
      nome: nomeDoenca,
      sintomas:
          resultadoIA.resumo ??
          'Alteração identificada na folha durante o escaneamento.',
    );

    diagnostico.adicionarAchado(
      confianca: resultadoIA.confianca ?? 0.85,
      severidade: severidade,
      recomendacao:
          resultadoIA.recomendacao ??
          'Consulte o artigo de "$nomeDoenca" para o manejo completo.\n'
              'Remova folhas muito comprometidas e evite molhar a folhagem.',
      deficiencia: deficienciaDetectada,
    );

    diagnostico.finalizar(
      StatusDiagnostico.concluido,
      'Doença reconhecida: $nomeDoenca',
    );

    setState(() => _diagnostico = diagnostico);
  }

  Future<void> _mostrarDialogoNovaFoto(String mensagem) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Tirar foto novamente'),
        content: Text(mensagem),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Tentar novamente'),
          ),
        ],
      ),
    );
  }

  Future<void> _mostrarAvisoNaoReconhecida(String mensagem) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Doença não reconhecida'),
        content: Text(mensagem),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Entendi'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF163125),
    body: SafeArea(
      child: switch (_diagnostico) {
        final d? when d.status == StatusDiagnostico.emAnalise =>
          const Center(
            child: CircularProgressIndicator(
              semanticsLabel: 'Analisando folha',
            ),
          ),
        final d? when d.achados.isEmpty => Center(
          child: FilledButton(
            onPressed: () => Navigator.pop(context),
            child: Text(d.observacao),
          ),
        ),
        final d? => _DiagnosisResult(
          diagnostico: d,
          onClose: () => Navigator.pop(context),
        ),
        null => Stack(
          children: [
            _ScannerView(
              onScan: _scan,
              onPickGallery: _escolherDaGaleria,
              onRegisterCapture: (callback) {
                _capturarFotoCallback = callback;
              },
            ),
            if (_analisando)
              const ColoredBox(
                color: Color(0x88000000),
                child: Center(
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    semanticsLabel: 'Analisando folha',
                  ),
                ),
              ),
          ],
        ),
      },
    ),
  );
}

class _ScannerView extends StatefulWidget {
  const _ScannerView({
    required this.onScan,
    required this.onPickGallery,
    required this.onRegisterCapture,
  });

  final VoidCallback onScan;
  final VoidCallback onPickGallery;
  final void Function(Future<XFile?> Function() captureFn) onRegisterCapture;

  @override
  State<_ScannerView> createState() => _ScannerViewState();
}

class _ScannerViewState extends State<_ScannerView> with WidgetsBindingObserver {
  CameraController? _controller;
  bool _cameraPronta = false;
  bool _flashLigado = false;
  String? _erroCamera;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.onRegisterCapture(_tirarFoto);
    _inicializarCamera();
  }

  Future<void> _inicializarCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (mounted) setState(() => _erroCamera = 'Nenhuma câmera encontrada');
        return;
      }

      final cameraTraseira = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      final controller = CameraController(
        cameraTraseira,
        ResolutionPreset.high,
        enableAudio: false,
      );

      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }

      setState(() {
        _controller = controller;
        _cameraPronta = true;
      });
    } on CameraException catch (e) {
      if (mounted) {
        setState(() => _erroCamera = 'Permissão negada ou erro na câmera (${e.code})');
      }
    }
  }

  Future<XFile?> _tirarFoto() async {
    final controller = _controller;
    if (controller == null || !_cameraPronta || !controller.value.isInitialized) {
      return null;
    }
    if (controller.value.isTakingPicture) {
      return null;
    }
    try {
      return await controller.takePicture();
    } on CameraException {
      return null;
    }
  }

  Future<void> _alternarFlash() async {
    final controller = _controller;
    if (controller == null || !_cameraPronta) return;

    final novoModo = _flashLigado ? FlashMode.off : FlashMode.torch;
    try {
      await controller.setFlashMode(novoModo);
      setState(() => _flashLigado = !_flashLigado);
    } catch (_) {}
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _controller;
    if (controller == null) return;

    if (state == AppLifecycleState.inactive || state == AppLifecycleState.paused) {
      _cameraPronta = false;
      _controller = null;
      controller.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _inicializarCamera();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cameraPronta = false;
    _controller?.dispose();
    _controller = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fill(child: _buildCameraFeed()),
      Positioned(
        top: 12,
        left: 18,
        child: _ScannerCircle(
          icon: Icons.arrow_back_rounded,
          onTap: () => Navigator.pop(context),
        ),
      ),
      const Positioned(
        top: 21,
        left: 72,
        right: 72,
        child: IgnorePointer(
          child: Text(
            'Diagnóstico da planta',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 17,
            ),
          ),
        ),
      ),
      Positioned(
        top: 12,
        right: 18,
        child: _ScannerCircle(
          icon: _flashLigado ? Icons.flash_on_rounded : Icons.flash_off_rounded,
          onTap: _alternarFlash,
        ),
      ),
      Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 272,
              height: 344,
              decoration: BoxDecoration(
                border: Border.all(color: _yellow, width: 2.5),
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            const SizedBox(height: 17),
            const Text(
              'Enquadre uma folha para analisar',
              style: TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                shadows: [Shadow(blurRadius: 6, color: Colors.black54)],
              ),
            ),
          ],
        ),
      ),
      Positioned(
        left: 0,
        right: 0,
        bottom: 30,
        child: Column(
          children: [
            const Text(
              'Aponte para uma folha com boa iluminação',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12,
                shadows: [Shadow(blurRadius: 6, color: Colors.black54)],
              ),
            ),
            const SizedBox(height: 17),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Tooltip(
                  message: 'Escolher foto da galeria',
                  child: _ScannerCircle(
                    key: const ValueKey('pick-gallery'),
                    icon: Icons.photo_library_outlined,
                    onTap: widget.onPickGallery,
                  ),
                ),
                const SizedBox(width: 28),
                GestureDetector(
                  key: const ValueKey('scan-leaf'),
                  onTap: widget.onScan,
                  child: Container(
                    width: 72,
                    height: 72,
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.white, width: 3),
                      shape: BoxShape.circle,
                    ),
                    child: const DecoratedBox(
                      decoration: BoxDecoration(
                        color: _yellow,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 28),
                const SizedBox(width: 44, height: 44),
              ],
            ),
          ],
        ),
      ),
    ],
  );

  Widget _buildCameraFeed() {
    if (_erroCamera != null) {
      return Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(painter: _CameraBackdropPainter()),
          Center(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 400),
              child: Text(
                _erroCamera!,
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ),
          ),
        ],
      );
    }

    final controller = _controller;
    if (!_cameraPronta || controller == null) {
      return const ColoredBox(
        color: Color(0xFF163125),
        child: Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    }

    return ClipRect(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: controller.value.previewSize!.height,
          height: controller.value.previewSize!.width,
          child: CameraPreview(controller),
        ),
      ),
    );
  }
}

class _ScannerCircle extends StatelessWidget {
  const _ScannerCircle({super.key, required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    customBorder: const CircleBorder(),
    child: Container(
      width: 42,
      height: 42,
      decoration: const BoxDecoration(color: Color(0x66000000), shape: BoxShape.circle),
      child: Icon(icon, color: Colors.white),
    ),
  );
}

class _DiagnosisResult extends StatelessWidget {
  const _DiagnosisResult({required this.diagnostico, required this.onClose});

  final Diagnostico diagnostico;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final achado = diagnostico.achados.single;

    return Stack(
      children: [
        Positioned.fill(child: CustomPaint(painter: _CameraBackdropPainter())),
        Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 560),
            padding: const EdgeInsets.fromLTRB(23, 15, 23, 30),
            decoration: const BoxDecoration(
              color: _canvas,
              borderRadius: BorderRadius.vertical(top: Radius.circular(31)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 43,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD5DAD4),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 21),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        color: Color(0xFFE5F0DF),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.check_rounded, color: Color(0xFF528747)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${diagnostico.planta.especie.nomePopular.split(' ').first} identificada',
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
                          ),
                          Text(
                            diagnostico.observacao,
                            style: const TextStyle(color: Color(0xFF77847C), fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 19),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF0DC),
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.info_outline_rounded, color: Color(0xFFD68B24)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              achado.deficiencia.nome,
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              achado.deficiencia.sintomas,
                              style: const TextStyle(fontSize: 12, height: 1.28),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'O que fazer agora',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                ),
                const SizedBox(height: 8),
                for (final (index, passo) in achado.recomendacao.split('\n').indexed)
                  _ResultStep(number: '${index + 1}', text: passo),
                const SizedBox(height: 17),
                FilledButton(
                  onPressed: onClose,
                  style: FilledButton.styleFrom(
                    backgroundColor: _sage,
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text('Concluir', style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ResultStep extends StatelessWidget {
  const _ResultStep({required this.number, required this.text});

  final String number;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 7),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 20,
          height: 20,
          alignment: Alignment.center,
          decoration: const BoxDecoration(color: _sage, shape: BoxShape.circle),
          child: Text(
            number,
            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(text, style: const TextStyle(fontSize: 12.5)),
          ),
        ),
      ],
    ),
  );
}