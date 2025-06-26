import 'package:facturador_app/app/blocs/auth/auth_bloc_bloc.dart';
import 'package:facturador_app/app/shared/helpers/base64_pdf.dart';
import 'package:facturador_app/controller/models/facturas_response.dart';
import 'package:facturador_app/controller/repositories/factura_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:share_plus/share_plus.dart';

class VerRideFactura extends StatefulWidget {
  final FacturaListadoModel? factura;
  const VerRideFactura({super.key, this.factura});

  @override
  State<VerRideFactura> createState() => _VerRideFacturaState();
}

class _VerRideFacturaState extends State<VerRideFactura> {
  late final AuthBloc _authBloc;
  late final FacturaRepository _facturaRepository;

  // Guardamos la ruta del archivo y un posible error
  String? _pdfPath;
  String? _error;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _authBloc = context.read<AuthBloc>();
    _facturaRepository = context.read<FacturaRepository>();
    _pedirRideFactura();
  }

  Future<void> _pedirRideFactura() async {
    // Aseguramos que el widget siga montado antes de llamar a setState
    if (!mounted) return;

    try {
      final authState = _authBloc.state;
      // Usamos una cláusula de guarda para más seguridad
      if (authState is! AuthAuthenticated) {
        throw Exception('Usuario no autenticado');
      }
      final ruc = authState.user.user.ruc;
      final factura = widget.factura;
      if (factura == null) {
        throw Exception('Factura no encontrada');
      }

      final base64String = await _facturaRepository.obtenerRide(
        ruc: ruc,
        numeroEstablecimiento: factura.numeroEstablecimiento,
        numeroPuntoVenta: factura.numeroPuntoVenta,
        secuencia: factura.secuencia,
        tipoComprobante: 1,
      );

      final localPath = await guardarPdfDesdeBase64(base64String);

      setState(() {
        _pdfPath = localPath;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Error al obtener RIDE: $e';
          _isLoading = false;
        });
      }
    }
  }

  // --- 2. CREA LA FUNCIÓN PARACOMPARTIR ---
  Future<void> _compartirFactura() async {
    if (_pdfPath == null || _pdfPath!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('El archivo PDF no está disponible para compartir.'),
        ),
      );
      return;
    }

    try {
      final secuencia = widget.factura?.secuencia ?? '';
      final establecimiento = widget.factura?.numeroEstablecimiento ?? '';
      final puntoVenta = widget.factura?.numeroPuntoVenta ?? '';
      final xfile = XFile(_pdfPath!);
      await Share.shareXFiles(
        [xfile],
        text: 'Factura Electrónica',
        subject: 'Factura $establecimiento-$puntoVenta-$secuencia ',
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al compartir el archivo: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ver Factura'),
        backgroundColor: const Color(0xFF090452),
        foregroundColor: Colors.white,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        // --- 3. AÑADE LOS BOTONES DE ACCIÓN ---
        actions: [
          // Solo muestra los botones si el PDF ya se cargó
          if (!_isLoading && _pdfPath != null)
            IconButton(
              icon: const Icon(Icons.share),
              tooltip: 'Compartir / Guardar',
              onPressed: _compartirFactura,
            ),
        ],
      ),
      body: _buildBody(), // Usamos un método helper para limpiar el build
    );
  }

  // Método helper para construir el cuerpo de la pantalla
  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            _error!,
            style: const TextStyle(color: Colors.red),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    if (_pdfPath != null) {
      return PDFView(
        filePath: _pdfPath!,
        enableSwipe: true,
        swipeHorizontal: false,
        autoSpacing: true,
        pageFling: true,
        pageSnap: true,
        fitPolicy: FitPolicy.BOTH,
      );
    }
    return const Center(child: Text('No hay documento para mostrar.'));
  }

  // El dispose no necesita cambios
}
