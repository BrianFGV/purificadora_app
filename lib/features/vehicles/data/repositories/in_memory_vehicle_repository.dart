import '../../domain/entities/vehicle.dart';
import '../../domain/repositories/vehicle_repository.dart';

class InMemoryVehicleRepository implements VehicleRepository {
  final List<Vehicle> _items = [];

  InMemoryVehicleRepository({List<Vehicle>? initialItems}) {
    if (initialItems != null) {
      _items.addAll(initialItems);
    }
  }

  @override
  Future<List<Vehicle>> getVehicles() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return List.unmodifiable(_items);
  }

  @override
  Future<Vehicle> getVehicleById(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _items.firstWhere((v) => v.id == id);
  }

  @override
  Future<Vehicle> createVehicle(Vehicle vehicle) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final newItem = vehicle.copyWith(id: DateTime.now().millisecondsSinceEpoch.toString());
    _items.add(newItem);
    return newItem;
  }

  @override
  Future<Vehicle> updateVehicle(Vehicle vehicle) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final index = _items.indexWhere((v) => v.id == vehicle.id);
    if (index != -1) {
      _items[index] = vehicle;
      return vehicle;
    }
    throw Exception('Vehicle not found');
  }

  @override
  Future<void> deleteVehicle(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _items.removeWhere((v) => v.id == id);
  }
}
