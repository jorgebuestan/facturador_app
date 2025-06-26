import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

Future<String> guardarPdfDesdeBase64(String base64String) async {
  final bytes = base64Decode(base64String);
  final output = await getTemporaryDirectory();
  final filePath = '${output.path}/ride_factura.pdf';
  final file = File(filePath);
  await file.writeAsBytes(bytes);
  return filePath;
}
