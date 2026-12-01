import 'package:flutter/material.dart';

import '../modelos/conteudo_guia.dart';
import 'artigo_guia_sheet.dart';

Future<void> mostrarExploradorDiagnostico(
  BuildContext context,
  List<CategoriaDiagnostico> categorias,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => ExploradorDiagnosticoSheet(categorias: categorias),
  );
}

class ExploradorDiagnosticoSheet extends StatefulWidget {
  const ExploradorDiagnosticoSheet({super.key, required this.categorias});

  final List<CategoriaDiagnostico> categorias;

  @override
  State<ExploradorDiagnosticoSheet> createState() =>
      _ExploradorDiagnosticoSheetState();
}

class _ExploradorDiagnosticoSheetState
    extends State<ExploradorDiagnosticoSheet> {
  int _categoriaSelecionada = 0;

  CategoriaDiagnostico get _categoria =>
      widget.categorias[_categoriaSelecionada];

  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0xFFF7F7F2),
    clipBehavior: Clip.antiAlias,
    borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
    child: SizedBox(
      height: MediaQuery.sizeOf(context).height * .92,
      child: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 0),
              child: Column(
                children: [
                  Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFCBD4C8),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Diagnóstico botânico',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Fechar diagnóstico',
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Escolha a parte da planta para explorar sinais comuns.',
                      style: TextStyle(color: Color(0xFF718078), fontSize: 13),
                    ),
                  ),
                  const SizedBox(height: 15),
                  SizedBox(
                    height: 42,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: widget.categorias.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final categoria = widget.categorias[index];
                        return ChoiceChip(
                          avatar: Icon(categoria.icone, size: 17),
                          label: Text(categoria.nome),
                          selected: _categoriaSelecionada == index,
                          onSelected: (_) =>
                              setState(() => _categoriaSelecionada = index),
                          selectedColor: const Color(0xFFDCE9D6),
                          backgroundColor: Colors.white,
                          labelStyle: TextStyle(
                            color: _categoriaSelecionada == index
                                ? const Color(0xFF3F6340)
                                : const Color(0xFF58665C),
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                          side: BorderSide.none,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 15),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                itemCount: _categoria.problemas.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final problema = _categoria.problemas[index];
                  return _ProblemaCard(problema: problema);
                },
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _ProblemaCard extends StatelessWidget {
  const _ProblemaCard({required this.problema});

  final ProblemaBotanico problema;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(18),
    child: InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => mostrarArtigoGuia(context, problema.artigo),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: const Color(0xFFE7EFE1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                problema.artigo.icone,
                color: const Color(0xFF54754F),
                size: 21,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    problema.titulo,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    problema.resumo,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.3,
                      color: Color(0xFF718078),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 7),
            const Icon(Icons.chevron_right_rounded, color: Color(0xFF7C9277)),
          ],
        ),
      ),
    ),
  );
}
