import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const _sage = Color(0xFF97BA7F);
const _canvas = Color(0xFFF8F8F3);
const _ink = Color(0xFF23352B);

/// Modal inferior para exportar (copiar) ou restaurar backup JSON da horta.
class BackupRestoreSheet extends StatefulWidget {
  const BackupRestoreSheet({
    super.key,
    required this.resumoPlantas,
    required this.resumoDiario,
    required this.resumoFavoritos,
    required this.onCriarBackupJson,
    required this.onRestaurarJson,
  });

  final int resumoPlantas;
  final int resumoDiario;
  final int resumoFavoritos;
  final String Function() onCriarBackupJson;
  final bool Function(String json) onRestaurarJson;

  @override
  State<BackupRestoreSheet> createState() => _BackupRestoreSheetState();
}

class _BackupRestoreSheetState extends State<BackupRestoreSheet> {
  String _jsonColado = '';
  String? _mensagem;
  bool _erro = false;

  Future<void> _copiarBackup() async {
    final json = widget.onCriarBackupJson();
    await Clipboard.setData(ClipboardData(text: json));
    if (!mounted) return;
    setState(() {
      _erro = false;
      _mensagem = 'Backup JSON copiado para a área de transferência!';
    });
  }

  void _restaurar() {
    if (_jsonColado.trim().isEmpty) {
      setState(() {
        _erro = true;
        _mensagem = 'Cole o conteúdo JSON de um backup válido antes de restaurar.';
      });
      return;
    }
    final ok = widget.onRestaurarJson(_jsonColado);
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context, true);
    } else {
      setState(() {
        _erro = true;
        _mensagem = 'JSON inválido. Verifique o conteúdo copiado e tente novamente.';
      });
    }
  }

  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      color: _canvas,
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    padding: EdgeInsets.fromLTRB(
      22,
      14,
      22,
      MediaQuery.of(context).viewInsets.bottom + 24,
    ),
    child: SafeArea(
      top: false,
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
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Backup e restauração',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: _ink,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Fechar backup',
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Text(
                'Dados atuais: ${widget.resumoPlantas} plantas · '
                '${widget.resumoDiario} registros no diário · '
                '${widget.resumoFavoritos} itens na lista de desejos.',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF566B5D),
                ),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: _sage,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: _copiarBackup,
                icon: const Icon(Icons.copy_rounded, size: 18),
                label: const Text(
                  'Copiar backup JSON',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Restaurar de um backup',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            TextField(
              maxLines: 4,
              onChanged: (v) => _jsonColado = v,
              decoration: InputDecoration(
                hintText: 'Cole aqui o JSON exportado anteriormente...',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            if (_mensagem != null) ...[
              const SizedBox(height: 10),
              Text(
                _mensagem!,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: _erro
                      ? const Color(0xFFC0483E)
                      : const Color(0xFF4D7B43),
                ),
              ),
            ],
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: _ink,
                  side: const BorderSide(color: _sage),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: _restaurar,
                icon: const Icon(Icons.restore_rounded, color: _sage),
                label: const Text(
                  'Restaurar dados',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
