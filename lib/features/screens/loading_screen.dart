import 'package:flutter/material.dart';
import 'dart:async';

enum LoadingMode { full, partial }

class LoadingScreen extends StatefulWidget {
  /// onLoad debe llamar a [updateProgress] con valores de 0.0 a 1.0
  final Future<void> Function(void Function(double progress)) onLoad;
  final LoadingMode mode;

  const LoadingScreen({
    super.key,
    required this.onLoad,
    required this.mode,
  });

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> {
  late Timer _messageTimer;
  int _messageIndex = 0;
  String message = "";
  double _progress = 0.0;
  bool _completed = false;
  bool _showBackWarning = false;

  // Mensajes para PRIMERA VEZ: según % de progreso
  final List<_ProgressMessage> progressMessages = [
    _ProgressMessage("¡Listo para facturar hoy sin complicaciones!", 0.0, 0.35),
    _ProgressMessage("Sincronizando información importante...", 0.35, 0.45),
    _ProgressMessage("Conectando con tus datos fiscales...", 0.45, 0.55),
    _ProgressMessage("Optimizando tu experiencia FactPlus...", 0.55, 0.75),
    _ProgressMessage("¡Gracias por tu paciencia!", 0.75, 1.0),
  ];

  // Mensajes para inicio normal: rotativos cada 3 seg
  final List<String> partialMessages = [
    "¡Bienvenido de nuevo!",
    "Listo para facturar sin complicaciones",
    "Tu negocio en la palma de tu mano",
    "Gracias por preferir FactPlus",
    "Sincronizando tus datos más recientes...",
  ];

  @override
  void initState() {
    super.initState();
    if (widget.mode == LoadingMode.full) {
      message = progressMessages[0].text;
    } else {
      message = partialMessages[0];
      _messageTimer = Timer.periodic(Duration(seconds: 3), (_) {
        setState(() {
          _messageIndex = (_messageIndex + 1) % partialMessages.length;
          message = partialMessages[_messageIndex];
        });
      });
    }

    widget.onLoad(_updateProgress).then((_) {
      if (mounted && !_completed) {
        _completed = true;
        if (widget.mode == LoadingMode.partial) {
          _messageTimer.cancel();
        }
        Navigator.of(context).pop(true);
      }
    }).catchError((e) {
      if (mounted) {
        if (widget.mode == LoadingMode.partial) {
          _messageTimer.cancel();
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error durante la sincronización: $e")),
        );
        Navigator.of(context).pop(false);
      }
    });
  }

  void _updateProgress(double progress) {
    if (!mounted) return;
    setState(() {
      _progress = progress.clamp(0.0, 1.0);
      if (widget.mode == LoadingMode.full) {
        // Cambia el mensaje según el % de progreso
        for (final m in progressMessages) {
          if (_progress >= m.min && _progress < m.max) {
            message = m.text;
            break;
          }
        }
      }
      // Para partial, solo rueda y mensaje rotativo
    });
  }

  @override
  void dispose() {
    if (widget.mode == LoadingMode.partial) {
      _messageTimer.cancel();
    }
    super.dispose();
  }

  Future<bool> _onWillPop() async {
    setState(() {
      message = "No cierres la app, estamos preparando todo...";
      _showBackWarning = true;
    });
    // Evita cerrar en ambos modos
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: Color(0xFF10075B),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/images/logo_blanco_naranja.png',
                width: 300,
                height: 150,
              ),
              SizedBox(height: 20),
              // Rueda indeterminada (gira siempre)
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.orange),
                value: null,
              ),
              SizedBox(height: 30),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32.0),
                child: Text(
                  message,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              if (_showBackWarning)
                Padding(
                  padding: const EdgeInsets.only(top: 16.0),
                  child: Text(
                    "No cierres la app, estamos preparando todo...",
                    style: TextStyle(color: Colors.orange, fontSize: 15),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProgressMessage {
  final String text;
  final double min;
  final double max;
  const _ProgressMessage(this.text, this.min, this.max);
}