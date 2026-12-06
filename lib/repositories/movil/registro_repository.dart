import '../../models/movil/registro.dart';

abstract class RegistroRepository {
  Future<List<Registro>> fetchAll();
}
