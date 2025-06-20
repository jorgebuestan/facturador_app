import 'package:equatable/equatable.dart';

// El estado base, genérico sobre el tipo de dato que contendrá (ej. CustomerModel)
abstract class DataState<T> extends Equatable {
  const DataState();
  @override
  List<Object?> get props => [];
}

// Estado inicial
class DataInitial<T> extends DataState<T> {}

// Estado de carga
class DataLoading<T> extends DataState<T> {}

// Estado de error, contiene un mensaje
class DataError<T> extends DataState<T> {
  final String message;
  const DataError(this.message);
  @override
  List<Object?> get props => [message];
}

// Estado de éxito, contiene la lista de datos cargados
class DataLoaded<T> extends DataState<T> {
  final List<T> masterItems; // La lista original y completa
  final List<T> filteredItems; // La lista que se muestra en la UI
  final String? searchQuery;

  const DataLoaded({
    required this.masterItems,
    required this.filteredItems,
    this.searchQuery,
  });

  // copyWith para facilitar las actualizaciones de estado
  DataLoaded<T> copyWith({
    List<T>? masterItems,
    List<T>? filteredItems,
    String? searchQuery,
  }) {
    return DataLoaded<T>(
      masterItems: masterItems ?? this.masterItems,
      filteredItems: filteredItems ?? this.filteredItems,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object?> get props => [masterItems, filteredItems, searchQuery];
}

class DataSuccessAction<T> extends DataState<T> {
  final String message;
  const DataSuccessAction(this.message);

  @override
  List<Object?> get props => [message];
}
