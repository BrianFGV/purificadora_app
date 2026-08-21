import '../entities/mechanic.dart';

abstract class MechanicRepository {
  Future<List<Mechanic>> getMechanics();
  Future<Mechanic> getMechanicById(String id);
  Future<Mechanic> createMechanic(Mechanic mechanic);
  Future<Mechanic> updateMechanic(Mechanic mechanic);
  Future<void> deleteMechanic(String id);
}
