import 'package:facturador_app/app/shared/screens/internet_screen.dart';
import 'package:flutter/material.dart';

Future<void> showInternetErrorModal(BuildContext context) {
  return showGeneralDialog(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black.withValues(alpha: 0.4),
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (context, anim1, anim2) {
      return const InternetDisconnectedDialog();
    },
  );
}
