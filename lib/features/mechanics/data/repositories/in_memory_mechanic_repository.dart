import '../../domain/entities/mechanic.dart';
import '../../domain/repositories/mechanic_repository.dart';

class InMemoryMechanicRepository implements MechanicRepository {
  final List<Mechanic> _items = [];

  InMemoryMechanicRepository({List<Mechanic>? initialItems}) {
    if (initialItems != null) {
      _items.addAll(initialItems);
    }
  }

  @override
  Future<List<Mechanic>> getMechanics() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return List.unmodifiable(_items);
  }

  @override
  Future<Mechanic> getMechanicById(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _items.firstWhere((m) => m.id == id);
  }

  @override
  Future<Mechanic> createMechanic(Mechanic mechanic) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final newItem = mechanic.copyWith(id: DateTime.now().millisecondsSinceEpoch.toString());
    _items.add(newItem);
    return newItem;
  }

  @override
  Future<Mechanic> updateMechanic(Mechanic mechanic) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final index = _items.indexWhere((m) => m.id == mechanic.id);
    if (index != -1) {
      _items[index] = mechanic;
      return mechanic;
    }
    throw Exception('Mechanic not found');
  }

  @override
  Future<void> deleteMechanic(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _items.removeWhere((m) => m.id == id);
  }
}
