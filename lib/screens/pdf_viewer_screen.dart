import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io';

class PdfViewerScreen extends StatelessWidget {
  final String filePath;

  const PdfViewerScreen({super.key, required this.filePath});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Vista previa del RIDE'),
        actions: [
          IconButton(
            icon: Icon(Icons.share),
            onPressed: () async {
              await Share.shareXFiles([XFile(filePath)], text: 'Te comparto el RIDE de la factura');
            },
          ),
        ],
      ),
      body: PDFView(
        filePath: filePath,
        autoSpacing: true,
        enableSwipe: true,
        swipeHorizontal: false,
        pageSnap: true,
        fitPolicy: FitPolicy.BOTH,
        nightMode: false,
      ),
    );
  }
}