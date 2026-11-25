part of '../main.dart';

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

/// Indicador em formato de pílula para o estado de saúde da planta.
class _HealthPill extends StatelessWidget {
  const _HealthPill({required this.estado});

  final EstadoPlanta estado;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: const Color(0xFFEAF3E5),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      switch (estado) {
        EstadoPlanta.cadastrada => 'Cadastrada',
        EstadoPlanta.saudavel => 'Saudável',
        EstadoPlanta.precisaDeCuidado => 'Precisa ser regada',
        EstadoPlanta.emDiagnostico => 'Em diagnóstico',
        EstadoPlanta.comDeficiencia => 'Com deficiência',
        EstadoPlanta.emRecuperacao => 'Em recuperação',
        EstadoPlanta.arquivada => 'Arquivada',
      },
      style: const TextStyle(
        color: Color(0xFF56834B),
        fontSize: 11,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}

/// Etiqueta compacta utilizada para tags informativas (ex: status de rega/sol).
class _TinyTag extends StatelessWidget {
  const _TinyTag({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
    decoration: BoxDecoration(
      color: const Color(0xFFF1F5EE),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: _sage),
        const SizedBox(width: 3),
        Text(
          text,
          style: const TextStyle(
            fontSize: 9,
            color: _ink,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}

/// Componente de tarefa diária com ícone, título, subtítulo e controle interativo.
class _CareTask extends StatelessWidget {
  const _CareTask({
    required this.done,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.trailing,
  });

  final bool done;
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Widget trailing;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: .13),
            shape: BoxShape.circle,
          ),
          child: Icon(
            done ? Icons.check_rounded : icon,
            color: done ? _sage : iconColor,
            size: 22,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  decoration: done ? TextDecoration.lineThrough : null,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 12, color: Color(0xFF78847C)),
              ),
            ],
          ),
        ),
        trailing,
      ],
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

    canvas.drawLine(Offset(w * .5, h * .80), Offset(w * .50, h * .25), stem);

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
  bool shouldRepaint(covariant _PlantPainter old) => old.potColor != potColor;
}

/// Fundo com folhas estilizadas para simulação de escaneamento.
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

    final leafPaint = Paint()..color = const Color(0xFF82AD70).withValues(alpha: .45);
    for (var i = 0; i < 8; i++) {
      final x = (i % 3) * size.width / 3 + 10;
      final y = (i ~/ 3) * size.height / 3 + 50;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(i * .52);
      canvas.drawOval(const Rect.fromLTWH(-18, -66, 44, 132), leafPaint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

/// Calcula a contagem de dias entre o plantio e hoje.
int _diasDeCultivo(Planta planta) {
  final hoje = DateTime.now();
  final p = planta.dataPlantio;
  return DateTime.utc(hoje.year, hoje.month, hoje.day)
      .difference(DateTime.utc(p.year, p.month, p.day))
      .inDays;
}
