import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:image_picker/image_picker.dart';

import 'controllers/catalogo_controller.dart';
import 'controllers/diario_controller.dart';
import 'controllers/preferencias_controller.dart';
import 'data/conteudo_guia.dart';
import 'modelos/hortalica_catalogo.dart';
import 'modelos/conteudo_guia.dart';
import 'modelos_horta.dart';
import 'widgets/catalogo_widgets.dart';
import 'widgets/artigo_guia_sheet.dart';
import 'widgets/explorador_diagnostico_sheet.dart';
import 'widgets/central_lembretes_sheet.dart';
import 'widgets/calculadora_botanica_sheet.dart';
import 'widgets/backup_restore_sheet.dart';
import 'services/plant_ai_api_service.dart';
import 'services/resultado_analise.dart';
import 'services/horta_storage_service.dart';
import 'controllers/diagnostico_controller.dart';

part 'app/horta_app.dart';
part 'shell/garden_shell.dart';
part 'shell/garden_navigation.dart';
part 'widgets/common_widgets.dart';
part 'pages/home_page.dart';
part 'pages/plants_page.dart';
part 'pages/care_guide_page.dart';
part 'pages/profile_page.dart';
part 'pages/plant_detail_page.dart';
part 'pages/scanner_page.dart';
part 'pages/calendar_page.dart';

const _yellow = Color(0xFFFFE04E);
const _sage = Color(0xFF97BA7F);
const _coral = Color(0xFFF9998D);
const _peach = Color(0xFFF6A882);
const _ink = Color(0xFF23352B);
const _canvas = Color(0xFFF8F8F3);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const HortaApp());
}
