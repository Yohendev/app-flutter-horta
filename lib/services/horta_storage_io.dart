import 'dart:io';

File _arquivoEstado() {
  final base = Platform.isWindows
      ? (Platform.environment['LOCALAPPDATA'] ?? Directory.systemTemp.path)
      : Directory.systemTemp.path;
  final pasta = Directory('$base${Platform.pathSeparator}horta_app');
  if (!pasta.existsSync()) {
    pasta.createSync(recursive: true);
  }
  return File('${pasta.path}${Platform.pathSeparator}estado_horta_v1.json');
}

Future<String?> lerArquivoEstado() async {
  if (Platform.environment.containsKey('FLUTTER_TEST')) return null;
  try {
    final arquivo = _arquivoEstado();
    if (!await arquivo.exists()) return null;
    return await arquivo.readAsString();
  } catch (_) {
    return null;
  }
}

Future<void> gravarArquivoEstado(String conteudo) async {
  if (Platform.environment.containsKey('FLUTTER_TEST')) return;
  try {
    final arquivo = _arquivoEstado();
    await arquivo.writeAsString(conteudo, flush: true);
  } catch (_) {}
}
