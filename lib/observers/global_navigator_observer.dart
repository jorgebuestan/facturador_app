import 'package:flutter/material.dart';
import '../services/sync_service.dart';

class GlobalNavigatorObserver extends NavigatorObserver {
  @override
  void didPush(Route route, Route? previousRoute) {
    super.didPush(route, previousRoute);
    print("📌 Página abierta: ${route.settings.name}");
    SyncService.actualizarTransacciones();
  }

  @override
  void didPop(Route route, Route? previousRoute) {
    super.didPop(route, previousRoute);
    print("🔙 Regresando a página: ${previousRoute?.settings.name}");
    SyncService.actualizarTransacciones();
  }
}
