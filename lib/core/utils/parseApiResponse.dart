List<T> parseApiResponse<T>(
  dynamic response,
  T Function(Map<String, dynamic>) fromJson,
) {
  if (response['message'] == null) {
    return [];
  }
  if (response['message'] is! List) {
    throw Exception('Esperaba una lista en la respuesta del API');
  }

  final List<dynamic> data = response['message'];
  return data.map((item) => fromJson(item as Map<String, dynamic>)).toList();
}
