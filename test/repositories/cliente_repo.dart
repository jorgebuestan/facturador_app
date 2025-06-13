import 'package:facturador_app/controller/models/cliente_response.dart';
import 'package:facturador_app/controller/repositories/cliente_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../mocks.mocks.dart';

void main() {
  // Declaramos las variables que usaremos en las pruebas
  late MockApiClient mockApiClient;
  late ClienteRepository clienteRepository;

  // setUp se ejecuta ANTES de cada prueba individual.
  // Esto asegura que cada prueba comience con un estado limpio.
  setUp(() {
    // Creamos una nueva instancia del mock y del repositorio
    mockApiClient = MockApiClient();
    clienteRepository = ClienteRepository(apiClient: mockApiClient);
  });

  // `group` te permite agrupar pruebas relacionadas
  group('fetchAllClients', () {
    // --- Prueba de Éxito ---
    test(
      'debe retornar una lista de clientes si la llamada a la API es exitosa',
      () async {
        // 1. Arrange (Arreglar / Preparar)
        // Definimos una respuesta simulada que el mock debe retornar.
        final fakeApiResponse = {
          "message": [
            {
              "id": 1,
              "id_usuario": 3,
              "id_tipo_documento": 2,
              "documento": "9999999999999",
              "nombres": null,
              "apellidos": null,
              "razon_social": "Consumidor Final",
              "direccion": null,
              "telefono": null,
              "email": null,
              "estado": 1,
              "created_at": "2025-05-05T14:48:30.000000Z",
              "updated_at": "2025-05-05T14:48:30.000000Z",
            },
            {
              "id": 2,
              "id_usuario": 3,
              "id_tipo_documento": 1,
              "documento": "0922489968",
              "nombres": "Cliente1 Name",
              "apellidos": "Cliente1 Apellido",
              "razon_social": null,
              "direccion": "Direccion Cliente 1",
              "telefono": "Telf1",
              "email": "mail1@cliente.com",
              "estado": 1,
              "created_at": "2025-05-05T14:48:30.000000Z",
              "updated_at": "2025-05-05T14:48:30.000000Z",
            },
          ],
        };

        // Le "enseñamos" al mock:
        // CUANDO (`when`) se llame al método `post` con estos argumentos específicos...
        when(
          mockApiClient.post(
            endpoint: '/ObtenerClientes',
            data: {'ruc': '0922489968001'},
          ),
        ).thenAnswer(
          (_) async => fakeApiResponse,
        ); // ENTONCES (`thenAnswer`) responde con nuestra data falsa.

        // 2. Act (Actuar)
        // Llamamos a la función que queremos probar.
        final result = await clienteRepository.obtenerTodosClientes(
          ruc: '0922489968001',
        );

        // 3. Assert (Afirmar / Verificar)
        // Verificamos que el resultado es el que esperábamos.
        expect(
          result,
          isA<List<Cliente>>(),
        ); // Comprueba que el tipo es una lista
        expect(result.length, 2); // Comprueba que tiene 2 elementos
        expect(
          result[0].email,
          'mail1@cliente.com',
        ); // Comprueba un valor específico

        // Opcional pero recomendado: verifica que el método del mock fue llamado exactamente una vez.
        verify(
          mockApiClient.post(
            endpoint: '/ObtenerClientes',
            data: {'ruc': '0922489968001'},
          ),
        ).called(1);
      },
    );

    // --- Prueba de Falla ---
    test('debe lanzar una excepción si la llamada a la API falla', () async {
      // 1. Arrange
      // Ahora le enseñamos al mock que debe lanzar un error.
      when(
        mockApiClient.post(
          endpoint: '/ObtenerClientes',
          data: {'ruc': '0922489968001'},
        ),
      ).thenThrow(Exception('Error de red simulado'));

      // 2. Act & 3. Assert
      // Verificamos que llamar a la función resulta en una excepción.
      // Usamos `expect` con una función anónima.
      expect(
        () => clienteRepository.obtenerTodosClientes(ruc: '0922489968001'),
        throwsA(
          isA<Exception>(),
        ), // Afirma que lanza una Excepción de cualquier tipo
      );
    });

    // --- Prueba de Respuesta Vacía ---
    test(
      'debe retornar una lista vacía si la API no devuelve clientes',
      () async {
        // 1. Arrange
        final fakeEmptyResponse = {
          'message': null,
        }; // O podría ser {'clientes': []}

        when(
          mockApiClient.post(
            endpoint: '/ObtenerClientes',
            data: {'ruc': '12345678901'},
          ),
        ).thenAnswer((_) async => fakeEmptyResponse);

        // 2. Act
        final result = await clienteRepository.obtenerTodosClientes(
          ruc: '12345678901',
        );

        // 3. Assert
        expect(result, []); // Comprueba que la lista está vacía
      },
    );
  });
}
