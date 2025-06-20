import 'package:facturador_app/app/blocs/generic_state/data_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Definimos los genéricos:
// B: El tipo del BLoC (ej. CustomerListBloc)
// S: El tipo del Estado base (ej. DataState<CustomerModel>)
// T: El tipo del modelo de datos (ej. CustomerModel)
class EnhancedGenericBlocDataViewer<
  B extends Bloc<dynamic, S>,
  S extends DataState<T>,
  T
>
    extends StatelessWidget {
  // Parámetros existentes
  final Widget Function(BuildContext context, List<T> items) successBuilder;
  final Widget? loadingWidget;
  final Widget Function(BuildContext context, String message)? errorBuilder;

  // --- NUEVOS PARÁMETROS PARA MAYOR FLEXIBILIDAD ---

  /// Un widget que se mostrará encima de la lista en caso de éxito.
  /// Ideal para barras de búsqueda, filtros, etc.
  final Widget? headerWidget;

  /// Un FloatingActionButton específico para esta pantalla.
  final Widget? floatingActionButton;

  /// Una función para manejar el "pull-to-refresh".
  /// Debería disparar el evento de recarga en el BLoC.
  final Future<void> Function(BuildContext context)? onRefresh;

  const EnhancedGenericBlocDataViewer({
    super.key,
    required this.successBuilder,
    this.loadingWidget,
    this.errorBuilder,
    this.headerWidget,
    this.floatingActionButton,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    // Ahora el componente genérico devuelve un Scaffold completo
    // para poder manejar el FloatingActionButton.
    return Scaffold(
      body: Column(
        children: [
          if (headerWidget != null) headerWidget!,
          BlocBuilder<B, S>(
            builder: (context, state) {
              if (state is DataLoading<T> || state is DataInitial<T>) {
                return loadingWidget ??
                    const Center(child: CircularProgressIndicator());
              }

              if (state is DataError<T>) {
                return errorBuilder?.call(context, state.message) ??
                    Center(child: Text('Error: ${state.message}'));
              }

              if (state is DataLoaded<T>) {
                final listWidget = successBuilder(context, state.filteredItems);

                // Si nos proporcionan una función onRefresh, envolvemos la lista en un RefreshIndicator.
                final refreshableList =
                    onRefresh != null
                        ? RefreshIndicator(
                          onRefresh: () async => onRefresh!(context),
                          child: listWidget,
                        )
                        : listWidget;

                // Construimos la vista de éxito, incluyendo el header si existe.
                return Expanded(child: refreshableList);
              }

              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      floatingActionButton: floatingActionButton,
    );
  }
}
