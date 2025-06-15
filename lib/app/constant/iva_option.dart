class IvaOption {
  final int id;
  final String codigo;
  final String descripcion;
  final double valor;

  const IvaOption({
    required this.id,
    required this.codigo,
    required this.descripcion,
    required this.valor,
  });
}

class IvaData {
  static const List<IvaOption> options = [
    IvaOption(id: 1, codigo: '0', descripcion: '0%', valor: 0.00),
    IvaOption(id: 2, codigo: '2', descripcion: '12%', valor: 0.12),
    IvaOption(
      id: 3,
      codigo: '3',
      descripcion: '14%',
      valor: 0.14,
    ), // Ejemplo de tasas recientes
    IvaOption(id: 4, codigo: '4', descripcion: '15%', valor: 0.15),
    IvaOption(id: 5, codigo: '5', descripcion: '5%', valor: 0.05),
    IvaOption(
      id: 6,
      codigo: '6',
      descripcion: 'NO OBJETO DE IMPUESTO',
      valor: 0.00,
    ),
    IvaOption(id: 7, codigo: '7', descripcion: 'EXENTO DE IVA', valor: 0.00),
    IvaOption(
      id: 8,
      codigo: '8',
      descripcion: 'IVA DIFERENCIADO (8%)',
      valor: 0.08,
    ),
    IvaOption(id: 9, codigo: '10', descripcion: '13%', valor: 0.13),
  ];
}
