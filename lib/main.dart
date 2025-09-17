import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:upgrader/upgrader.dart';
import 'package:url_launcher/url_launcher_string.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'screens/welcome_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/factura_screen.dart';
import 'screens/notacredito_screen.dart';
import 'observers/global_navigator_observer.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FacPlusApp());
}

class FacPlusApp extends StatelessWidget {
  const FacPlusApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Configuración única de Upgrader (sin dialog ni flags agresivos)
    final upgrader = Upgrader(
      countryCode: 'ec',
      durationUntilAlertAgain: const Duration(days: 1),
      debugLogging: true,
      // minAppVersion: '8.1.1', // si quieres forzar mínima
      //iOSAppStoreId: '6747995641', // requerido en iOS (ID numérico)
    );

    return MaterialApp(
      title: 'FacPlus',
      debugShowCheckedModeBanner: false,

      // Envolvemos TODAS las pantallas con el banner global
      builder: (context, child) => GlobalUpgradeWrapper(
        upgrader: upgrader,
        child: child ?? const SizedBox.shrink(),
      ),

      // Localización
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('es', 'ES'),
        Locale('en', 'US'),
      ],
      locale: const Locale('es', 'ES'),

      // Observers (incluye el de upgrade para detectar navegación)
      navigatorObservers: [
        GlobalNavigatorObserver(),
        UpgradeNavObserver(), // 👈 necesario para re-mostrar el banner
      ],

      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/dashboard':
            return MaterialPageRoute(builder: (_) => DashboardScreen());
          case '/factura':
            return MaterialPageRoute(builder: (_) => FacturaScreen());
          case '/notaCredito':
            return MaterialPageRoute(builder: (_) => NotaCreditoScreen());
          default:
            return MaterialPageRoute(builder: (_) => const WelcomeScreen());
        }
      },
      home: const WelcomeScreen(),
    );
  }
}

class _UpgradeCenteredCard extends StatelessWidget {
  const _UpgradeCenteredCard({
    required this.onUpdate,
    required this.onClose,
  });

  final VoidCallback onUpdate;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final maxWidth = mq.size.width > 500 ? 420.0 : mq.size.width * 0.9;

    return Material(
      color: Colors.transparent,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Card(
          elevation: 16,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Icon(Icons.system_update, color: Color(0xFF090452)),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Nueva versión disponible',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                      ),
                    ),
                    IconButton(icon: const Icon(Icons.close), onPressed: onClose),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Actualiza FacPlus para obtener mejoras y nuevas funcionalidades.',
                  textAlign: TextAlign.start,
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    //TextButton(onPressed: onClose, child: const Text('LUEGO')),
                    //const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: onUpdate,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF090452),
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('ACTUALIZAR'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Observer que emite un “tick” en cada navegación para rearmar el banner.
class UpgradeNavObserver extends NavigatorObserver {
  static final ValueNotifier<int> tick = ValueNotifier<int>(0);
  void _bump() => tick.value++;

  @override
  void didPush(Route route, Route? previousRoute) => _bump();
  @override
  void didPop(Route route, Route? previousRoute) => _bump();
  @override
  void didReplace({Route? newRoute, Route? oldRoute}) => _bump();
  @override
  void didRemove(Route route, Route? previousRoute) => _bump();
}

/// Wrapper global que pinta un MaterialBanner (no bloquea la UI).
class GlobalUpgradeWrapper extends StatefulWidget {
  const GlobalUpgradeWrapper({
    super.key,
    required this.upgrader,
    required this.child,
  });

  final Upgrader upgrader;
  final Widget child;

  @override
  State<GlobalUpgradeWrapper> createState() => _GlobalUpgradeWrapperState();
}

class _GlobalUpgradeWrapperState extends State<GlobalUpgradeWrapper> {
  bool _ready = false;          // Espera primer frame
  bool _decided = false;        // Ya preguntó a Upgrader
  bool _shouldShow = false;     // ¿mostrar ahora?
  bool _updateAvailable = false; // ¿hay update?
  late final VoidCallback _navListener;

  @override
  void initState() {
    super.initState();

    // Espera primer frame y consulta a Upgrader una sola vez
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      setState(() => _ready = true);

      bool show = false;
      try {
        show = await widget.upgrader.shouldDisplayUpgrade();
      } catch (_) {
        show = false;
      }

      if (!mounted) return;
      setState(() {
        _decided = true;
        _updateAvailable = show; // ✅ guarda si hay update
        _shouldShow = show;      // muéstralo ahora si aplica
         
        // PARA PRUEBAS (forzar siempre): descomenta estas 2 líneas
        //_updateAvailable = true;
        //_shouldShow = true; 
      });
    });

    // Cada navegación vuelve a mostrar el banner si hay update
    _navListener = () {
      if (!mounted) return;
      if (_decided && _updateAvailable) {
        setState(() => _shouldShow = true);
      }
    };
    UpgradeNavObserver.tick.addListener(_navListener);
  }

  @override
  void dispose() {
    UpgradeNavObserver.tick.removeListener(_navListener);
    super.dispose();
  }

  Future<String> _playStoreUrl() async {
    final info = await PackageInfo.fromPlatform();
    return 'https://play.google.com/store/apps/details?id=${info.packageName}';
  }

  Future<void> _openStore() async {
    final url = await _playStoreUrl();
    if (await canLaunchUrlString(url)) {
      await launchUrlString(url, mode: LaunchMode.externalApplication);
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo abrir la tienda.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) return widget.child;

    return Stack(
      children: [
        widget.child,
        if (_decided && _shouldShow) ...[
  // scrim (tocar fuera cierra)
  Positioned.fill(
    child: GestureDetector(
      onTap: () => setState(() => _shouldShow = false),
      child: Container(color: Colors.black54),
    ),
  ),
  // tarjeta centrada
  Center(
    child: _UpgradeCenteredCard(
      onUpdate: _openStore,
      onClose: () => setState(() => _shouldShow = false),
    ),
  ),
],
      ],
    );
  }
}

