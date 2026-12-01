part of '../main.dart';

/// Hub de leitura, cuidados preventivos e diagnóstico botânico.
class CareGuidePage extends StatefulWidget {
  const CareGuidePage({super.key});

  @override
  State<CareGuidePage> createState() => _CareGuidePageState();
}

class _CareGuidePageState extends State<CareGuidePage> {
  final _repository = ConteudoGuiaRepository();
  late Future<ConteudoGuia> _conteudo;

  @override
  void initState() {
    super.initState();
    _conteudo = _repository.carregar();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ConteudoGuia>(
      future: _conteudo,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    color: Color(0xFF66845D),
                    size: 36,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Não foi possível carregar os guias.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${snapshot.error}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF718078),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton.icon(
                    onPressed: () =>
                        setState(() => _conteudo = _repository.recarregar()),
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Tentar novamente'),
                  ),
                ],
              ),
            ),
          );
        }

        final conteudo = snapshot.data;
        if (conteudo == null) {
          return const Center(
            child: CircularProgressIndicator(
              color: Color(0xFF66845D),
              strokeWidth: 2,
            ),
          );
        }

        return _buildConteudo(context, conteudo);
      },
    );
  }

  Widget _buildConteudo(BuildContext context, ConteudoGuia conteudo) {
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
        _TipHero(onRead: () => mostrarArtigoGuia(context, conteudo.guias[2])),
        const SizedBox(height: 26),
        const Text(
          'Guias de cuidado',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 13),
        for (final (index, guia) in conteudo.guias.indexed) ...[
          if (index > 0) const SizedBox(height: 11),
          _GuideTile(
            number: guia.numero ?? '${index + 1}'.padLeft(2, '0'),
            color: switch (guia.categoria) {
              'Rega' => _yellow,
              'Luz' => _peach,
              _ => _sage,
            },
            icon: guia.icone,
            title: guia.titulo,
            subtitle: guia.resumo,
            onTap: () => mostrarArtigoGuia(context, guia),
          ),
        ],
        const SizedBox(height: 11),
        _GuideTile(
          number: '04',
          color: _sage,
          icon: Icons.health_and_safety_outlined,
          title: 'Doenças comuns e diagnóstico',
          subtitle:
              'Identifique sintomas por parte da planta e saiba como tratar.',
          onTap: () => mostrarExploradorDiagnostico(
            context,
            conteudo.categoriasDiagnostico,
          ),
        ),
        const SizedBox(height: 27),
        const Text(
          'Artigos para explorar',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 5),
        const Text(
          'Ideias práticas para fazer sua horta crescer.',
          style: TextStyle(color: Color(0xFF718078), fontSize: 13),
        ),
        const SizedBox(height: 13),
        for (final artigo in conteudo.artigos) ...[
          _ExploreArticleTile(
            artigo: artigo,
            onTap: () => mostrarArtigoGuia(context, artigo),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

/// Card principal da dica semanal.
class _TipHero extends StatelessWidget {
  const _TipHero({required this.onRead});

  final VoidCallback onRead;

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
                'Folhas bonitas\ne verdes.',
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
            onPressed: onRead,
            icon: const Icon(Icons.menu_book_outlined, size: 19),
            label: const Text(
              'Ler guia',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    ),
  );
}

/// Card numerado e interativo para um guia ou acesso ao diagnóstico.
class _GuideTile extends StatelessWidget {
  const _GuideTile({
    required this.number,
    required this.color,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String number;
  final Color color;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(19),
    child: InkWell(
      borderRadius: BorderRadius.circular(19),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(13),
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
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: Color(0xFF77847C),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              children: [
                Text(
                  number,
                  style: TextStyle(
                    color: color == _yellow ? const Color(0xFFE4B810) : color,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: Color(0xFF7C9277),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class _ExploreArticleTile extends StatelessWidget {
  const _ExploreArticleTile({required this.artigo, required this.onTap});

  final ArtigoGuia artigo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(20),
    child: InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFE7EFE1),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(
                artigo.icone,
                color: const Color(0xFF54754F),
                size: 23,
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    artigo.titulo,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    artigo.resumo,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.3,
                      color: Color(0xFF718078),
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    '${artigo.categoria} · ${artigo.minutosLeitura} min de leitura',
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF66845D),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right_rounded, color: Color(0xFF7C9277)),
          ],
        ),
      ),
    ),
  );
}
