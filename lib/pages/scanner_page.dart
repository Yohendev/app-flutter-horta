part of '../main.dart';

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

// Controla a tela de escaneamento de folhas (simulando a câmera do celular).
class _ScannerPageState extends State<ScannerPage> {
  Diagnostico? _diagnostico;
  bool _selecionandoResultado = false;

  Future<void> _scan() async {
    if (_diagnostico != null ||
        _selecionandoResultado ||
        !widget.planta.podeEscanear) {
      return;
    }
    _selecionandoResultado = true;
    final reavaliacao = widget.planta.estado == EstadoPlanta.emRecuperacao;
    final resultado = reavaliacao
        ? await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Resultado da reavaliação simulada'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Sem deficiência'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Deficiência persiste'),
                ),
              ],
            ),
          )
        : true;
    _selecionandoResultado = false;
    if (!mounted || resultado == null || !widget.planta.podeEscanear) return;
    final agora = DateTime.now();
    final diagnostico = widget.planta.iniciarDiagnostico(
      realizadoEm: agora,
      uri: 'horta-demo:/folha',
      capturadaEm: agora,
    );
    final deficiencia = widget.deficiencia;
    setState(() => _diagnostico = diagnostico);
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) {
      diagnostico.finalizar(
        StatusDiagnostico.falhou,
        'Escaneamento interrompido',
      );
      return;
    }
    if (resultado) {
      diagnostico.adicionarAchado(
        confianca: 0.7,
        severidade: Severidade.leve,
        recomendacao:
            'Adicione composto orgânico ao solo.\n'
            'Regue sem encharcar e acompanhe por 7 dias.',
        deficiencia: deficiencia,
      );
    }
    diagnostico.finalizar(
      StatusDiagnostico.concluido,
      resultado
          ? 'Análise concluída agora'
          : 'Sem deficiência na reavaliação simulada',
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF163125),
    body: SafeArea(
      child: switch (_diagnostico) {
        final diagnostico?
            when diagnostico.status == StatusDiagnostico.emAnalise =>
          const Center(
            child: CircularProgressIndicator(
              semanticsLabel: 'Analisando folha',
            ),
          ),
        final diagnostico? when diagnostico.achados.isEmpty => Center(
          child: FilledButton(
            onPressed: () => Navigator.pop(context),
            child: Text(diagnostico.observacao),
          ),
        ),
        final diagnostico? => _DiagnosisResult(
          diagnostico: diagnostico,
          onClose: () => Navigator.pop(context),
        ),
        null => _ScannerView(onScan: _scan),
      },
    ),
  );
}

// Controla a tela de escaneamento de folhas (simulando a câmera do celular).
class _ScannerView extends StatelessWidget {
  const _ScannerView({required this.onScan});
  final VoidCallback onScan;
  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fill(child: CustomPaint(painter: _CameraBackdropPainter())),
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
        left: 0,
        right: 0,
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
      Positioned(
        top: 12,
        right: 18,
        child: _ScannerCircle(icon: Icons.flash_on_outlined, onTap: () {}),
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
              child: const Center(
                child: _PlantArtwork(size: 235, potColor: Color(0xFFB16E4F)),
              ),
            ),
            const SizedBox(height: 17),
            const Text(
              'Enquadre uma folha para analisar',
              style: TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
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
              style: TextStyle(color: Colors.white70, fontSize: 12),
            ),
            const SizedBox(height: 17),
            GestureDetector(
              key: const ValueKey('scan-leaf'),
              onTap: onScan,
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
          ],
        ),
      ),
    ],
  );
}

// Controla a tela de escaneamento de folhas (simulando a câmera do celular).
class _ScannerCircle extends StatelessWidget {
  const _ScannerCircle({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    customBorder: const CircleBorder(),
    child: Container(
      width: 42,
      height: 42,
      decoration: const BoxDecoration(
        color: Color(0x66000000),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: Colors.white),
    ),
  );
}

// Exibe o resultado do diagnóstico após o escaneamento da folha.
class _DiagnosisResult extends StatelessWidget {
  const _DiagnosisResult({required this.diagnostico, required this.onClose});
  final Diagnostico diagnostico;
  final VoidCallback onClose;
  @override
  Widget build(BuildContext context) => Stack(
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
                    child: const Icon(
                      Icons.check_rounded,
                      color: Color(0xFF528747),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${diagnostico.planta.especie.nomePopular.split(' ').first} identificada',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                          ),
                        ),
                        Text(
                          diagnostico.observacao,
                          style: TextStyle(
                            color: Color(0xFF77847C),
                            fontSize: 12,
                          ),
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
                    const Icon(
                      Icons.info_outline_rounded,
                      color: Color(0xFFD68B24),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            diagnostico.achados.single.deficiencia.nome,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            diagnostico.achados.single.deficiencia.sintomas,
                            style: TextStyle(fontSize: 12, height: 1.28),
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
              for (final (index, passo)
                  in diagnostico.achados.single.recomendacao
                      .split('\n')
                      .indexed)
                _ResultStep(number: '${index + 1}', text: passo),
              const SizedBox(height: 17),
              FilledButton(
                onPressed: onClose,
                style: FilledButton.styleFrom(
                  backgroundColor: _sage,
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Concluir',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );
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
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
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

/// Cabeçalho padrão para seções com título e botão de ação à direita.
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.action,
    required this.onAction,
  });
  final String title;
  final String action;
  final VoidCallback onAction;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 19),
        ),
      ),
      TextButton(
        onPressed: onAction,
        style: TextButton.styleFrom(
          foregroundColor: _sage,
          padding: EdgeInsets.zero,
        ),
        child: Text(
          action,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
        ),
      ),
    ],
  );
}

/// Botão circular contendo um ícone (usado em barras de navegação superiores e voltar).
class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    shape: const CircleBorder(),
    child: InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: SizedBox(width: 43, height: 43, child: Icon(icon, size: 21)),
    ),
  );
}

/// Componente gráfico vetorizado customizado para ilustrar a plantinha e o vaso.
class _PlantArtwork extends StatelessWidget {
  const _PlantArtwork({required this.size, required this.potColor});
  final double size;
  final Color potColor;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: CustomPaint(painter: _PlantPainter(potColor)),
  );
}

/// Desenha o vaso e as folhas usando o CustomPainter.
class _PlantPainter extends CustomPainter {
  _PlantPainter(this.potColor);
  final Color potColor;
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stem = Paint()
      ..color = const Color(0xFF467243)
      ..strokeWidth = w * .035
      ..strokeCap = StrokeCap.round;
    final dark = Paint()..color = const Color(0xFF4F874A);
    final mid = Paint()..color = const Color(0xFF70A966);
    final light = Paint()..color = const Color(0xFF9FC88B);
    final pot = Paint()..color = potColor;
    final soil = Paint()..color = const Color(0xFF70503D);
    final baseY = h * .80;
    canvas.drawLine(Offset(w * .5, baseY), Offset(w * .50, h * .25), stem);
    final leaves = <(Offset, double, double, Paint)>[
      (Offset(w * .48, h * .40), -.92, .34, dark),
      (Offset(w * .51, h * .46), -.45, .38, mid),
      (Offset(w * .50, h * .35), .13, .38, light),
      (Offset(w * .52, h * .49), .55, .39, dark),
      (Offset(w * .49, h * .57), .92, .31, mid),
      (Offset(w * .49, h * .55), -1.28, .29, light),
      (Offset(w * .50, h * .27), -.20, .29, mid),
    ];
    for (final leaf in leaves) {
      canvas.save();
      canvas.translate(leaf.$1.dx, leaf.$1.dy);
      canvas.rotate(leaf.$2);
      final path = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(w * leaf.$3, -h * .10, w * leaf.$3, -h * .26)
        ..quadraticBezierTo(w * .05, -h * .25, 0, 0);
      canvas.drawPath(path, leaf.$4);
      canvas.restore();
    }
    final potPath = Path()
      ..moveTo(w * .29, h * .76)
      ..lineTo(w * .71, h * .76)
      ..lineTo(w * .64, h * .94)
      ..quadraticBezierTo(w * .5, h, w * .36, h * .94)
      ..close();
    canvas.drawPath(potPath, pot);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * .25, h * .72, w * .5, h * .09),
        Radius.circular(w * .03),
      ),
      pot,
    );
    canvas.drawOval(Rect.fromLTWH(w * .29, h * .735, w * .42, h * .035), soil);
  }

  @override
  bool shouldRepaint(covariant _PlantPainter oldDelegate) =>
      oldDelegate.potColor != potColor;
}

class _CameraBackdropPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF142E22), Color(0xFF4F7851)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, paint);
    final leafPaint = Paint()
      ..color = const Color(0xFF82AD70).withValues(alpha: .45);
    for (var i = 0; i < 8; i++) {
      final x = (i % 3) * size.width / 3 + 10;
      final y = (i ~/ 3) * size.height / 3 + 50;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(i * .52);
      canvas.drawOval(Rect.fromLTWH(-18, -66, 44, 132), leafPaint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
