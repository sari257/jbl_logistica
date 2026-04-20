import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/inventario_screen.dart';
import 'screens/supervisores_screen.dart';
import 'screens/permiso_acceso_screen.dart';
import 'views/login_screen.dart'; // Importación de la nueva pantalla de Login
import 'services/database_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicializar Hive Database antes de ejecutar la App
  await DatabaseService().initDatabase();

  runApp(
    // ProviderScope es obligatorio para usar Riverpod
    const ProviderScope(
      child: JBLLogisticaApp(),
    ),
  );
}

class JBLLogisticaApp extends StatelessWidget {
  const JBLLogisticaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'JBL Logística',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF002D56), // Azul Marino
          brightness: Brightness.light,
          secondary: const Color(0xFFF4F4F4), // Gris Industrial (para usar explícitamente si se necesita)
        ),
        // Aplicar Google Fonts (ej. Lato) a toda la aplicación
        textTheme: GoogleFonts.latoTextTheme(
          Theme.of(context).textTheme,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
        ),
      ),
      home: const LoginScreen(),
    );
  }
}

class NavegacionPrincipal extends StatefulWidget {
  const NavegacionPrincipal({super.key});

  @override
  State<NavegacionPrincipal> createState() => _NavegacionPrincipalState();
}

class _NavegacionPrincipalState extends State<NavegacionPrincipal> {
  int _indiceActual = 0;

  final List<String> _titulosPantalla = const [
    'Inventario de Equipos',
    'Permisos de Acceso',
    'Gestión de Supervisores',
  ];

  final List<Widget> _pantallas = const [
    InventarioScreen(),
    PermisoAccesoScreen(),
    SupervisoresScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Si el ancho es menor a 600, asumimos móvil y usamos Drawer
        if (constraints.maxWidth < 600) {
          return Scaffold(
            appBar: AppBar(
              title: Text(_titulosPantalla[_indiceActual]),
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Theme.of(context).colorScheme.onPrimary,
            ),
            drawer: Drawer(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  DrawerHeader(
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Menú JBL',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onPrimary,
                            fontSize: 24,
                          ),
                        ),
                        Text(
                          'Control Logístico',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onPrimary.withValues(alpha: 0.8),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.inventory_2),
                    title: const Text('Inventario'),
                    selected: _indiceActual == 0,
                    onTap: () {
                      _seleccionarDestino(0);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.assignment),
                    title: const Text('Permisos de Acceso'),
                    selected: _indiceActual == 1,
                    onTap: () {
                      _seleccionarDestino(1);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.manage_accounts),
                    title: const Text('Supervisores'),
                    selected: _indiceActual == 2,
                    onTap: () {
                      _seleccionarDestino(2);
                    },
                  ),
                ],
              ),
            ),
            body: _pantallas[_indiceActual],
          );
        } else {
          // Para pantallas más grandes, usamos NavigationRail
          return Scaffold(
            appBar: AppBar(
              title: Text(_titulosPantalla[_indiceActual]),
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Theme.of(context).colorScheme.onPrimary,
              automaticallyImplyLeading: false, // Oculta el botón de Drawer en desktop
            ),
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: _indiceActual,
                  onDestinationSelected: (int index) {
                    setState(() {
                      _indiceActual = index;
                    });
                  },
                  labelType: NavigationRailLabelType.all,
                  destinations: const <NavigationRailDestination>[
                    NavigationRailDestination(
                      icon: Icon(Icons.inventory_2_outlined),
                      selectedIcon: Icon(Icons.inventory_2),
                      label: Text('Inventario'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.assignment_outlined),
                      selectedIcon: Icon(Icons.assignment),
                      label: Text('Permisos'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.manage_accounts_outlined),
                      selectedIcon: Icon(Icons.manage_accounts),
                      label: Text('Supervisores'),
                    ),
                  ],
                ),
                const VerticalDivider(thickness: 1, width: 1),
                // Contenido de la pantalla seleccionada
                Expanded(
                  child: _pantallas[_indiceActual],
                ),
              ],
            ),
          );
        }
      },
    );
  }

  void _seleccionarDestino(int index) {
    setState(() {
      _indiceActual = index;
    });
    // Solo cierra el drawer si es una pantalla pequeña
    if (MediaQuery.of(context).size.width < 600) {
      Navigator.pop(context); 
    }
  }
}