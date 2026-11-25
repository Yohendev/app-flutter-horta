part of '../main.dart';

/// Página de Guia de Cuidados com dicas e boas práticas de jardinagem.
class CareGuidePage extends StatelessWidget {
  const CareGuidePage({super.key, required this.especie});
  final EspeciePlanta especie;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 110),
      children: [
        const Text(
          'Guia de cuidados',
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 5),
        const Text(
          'Aprenda a cultivar com confiança.',
          style: TextStyle(color: Color(0xFF718078)),
        ),
        const SizedBox(height: 23),
        const _TipHero(),
        const SizedBox(height: 26),
        const Text(
          'Guias de cuidado',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 13),
        for (final (index, guia) in especie.guias.indexed) ...[
          if (index > 0) const SizedBox(height: 11),
          _GuideTile(
            number: '${index + 1}'.padLeft(2, '0'),
            color: switch (guia.categoria) {
              TipoCuidado.rega => _yellow,
              TipoCuidado.luz => _peach,
              TipoCuidado.nutricao => _sage,
            },
            icon: switch (guia.categoria) {
              TipoCuidado.rega => Icons.water_drop_outlined,
              TipoCuidado.luz => Icons.wb_sunny_outlined,
              TipoCuidado.nutricao => Icons.eco_outlined,
            },
            title: guia.titulo,
            subtitle: guia.conteudo,
          ),
        ],
      ],
    );
  }
}

/// Card principal com gradiente para a Dica da Semana.
class _TipHero extends StatelessWidget {
  const _TipHero();

  @override
  Widget build(BuildContext context) => Container(
    height: 185,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(27),
      gradient: const LinearGradient(
        colors: [Color(0xFF54754F), Color(0xFF8FBA78)],
      ),
    ),
    child: Stack(
      children: [
        const Positioned(
          top: 0,
          left: 0,
          right: 100,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Dica da semana',
                style: TextStyle(
                  color: Color(0xFFE9F3E1),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 7),
              Text(
                'Colha as folhas externas primeiro.',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 20,
                  height: 1.12,
                ),
              ),
            ],
          ),
        ),
        const Positioned(
          right: -5,
          bottom: -7,
          child: _PlantArtwork(size: 136, potColor: Color(0xFFDD926A)),
        ),
        Positioned(
          left: 0,
          bottom: 0,
          child: TextButton.icon(
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              padding: EdgeInsets.zero,
            ),
            onPressed: () {},
            icon: const Icon(Icons.play_circle_outline_rounded, size: 19),
            label: const Text(
              'Ver vídeo',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    ),
  );
}

/// Bloco de guia numerado para tutoriais rápidos.
class _GuideTile extends StatelessWidget {
  const _GuideTile({
    required this.number,
    required this.color,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final String number;
  final Color color;
  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(19),
    ),
    child: Row(
      children: [
        Container(
          width: 52,
          height: 57,
          decoration: BoxDecoration(
            color: color.withValues(alpha: .35),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(
            icon,
            color: color == _sage ? const Color(0xFF548744) : _ink,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 11.5, color: Color(0xFF77847C)),
              ),
            ],
          ),
        ),
        Text(
          number,
          style: TextStyle(
            color: color == _yellow ? const Color(0xFFE4B810) : color,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    ),
  );
}
