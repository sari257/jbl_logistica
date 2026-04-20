import 'package:flutter_test/flutter_test.dart';
import 'package:jbl_logistica/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  testWidgets('App loads smoke test', (WidgetTester tester) async {
    // Construimos la app con Riverpod y provocamos un frame.
    await tester.pumpWidget(const ProviderScope(child: JBLLogisticaApp()));

    // Verificamos que el título de la barra de navegación aparezca, 
    // lo que nos confirma que la pantalla de Inventario cargó correctamente.
    expect(find.text('Inventario de Equipos'), findsOneWidget);
  });
}