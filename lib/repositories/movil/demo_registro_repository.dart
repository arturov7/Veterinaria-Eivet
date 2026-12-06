import '../../models/movil/registro.dart';
import 'registro_repository.dart';

class DemoRegistroRepository implements RegistroRepository {
  final List<Registro> _items = <Registro>[
    Registro(
      id: 'demo-1',
      titulo: 'Max',
      especie: 'Perro',
      raza: 'Labrador',
      sexo: 'Macho',
      fechaNacimiento: DateTime(2022, 5, 10),
      createdAt: DateTime.now(),
    ),
  ];

  @override
  Future<List<Registro>> fetchAll() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return List<Registro>.unmodifiable(_items);
  }
}
