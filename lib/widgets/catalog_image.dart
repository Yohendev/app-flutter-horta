import 'package:flutter/material.dart';

/// Exibe a imagem de uma hortaliça com placeholder e tratamento de erro/carregamento.
class CatalogImage extends StatelessWidget {
  const CatalogImage({
    super.key,
    required this.imageUrl,
    required this.height,
    required this.iconSize,
    this.borderRadius = 22,
  });

  final String? imageUrl;
  final double height;
  final double iconSize;
  final double borderRadius;

  Widget _placeholder() => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Icon(Icons.eco_rounded, size: iconSize, color: const Color(0xFF76A067)),
      const SizedBox(height: 6),
      const Text(
        'Foto indisponível',
        style: TextStyle(
          color: Color(0xFF718078),
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final image = imageUrl;

    return Container(
      height: height,
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFFEAF1E4),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: image == null
          ? _placeholder()
          : image.startsWith('assets/')
          ? Image.asset(
              image,
              fit: BoxFit.cover,
              width: double.infinity,
              height: height,
              errorBuilder: (_, _, _) => _placeholder(),
            )
          : Image.network(
              image,
              fit: BoxFit.cover,
              width: double.infinity,
              height: height,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 26,
                      height: 26,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Carregando foto',
                      style: TextStyle(
                        color: Color(0xFF718078),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                );
              },
              errorBuilder: (_, _, _) => _placeholder(),
            ),
    );
  }
}
