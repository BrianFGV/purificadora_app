import 'package:flutter/material.dart';
import 'data/repositories/in_memory_vehicle_repository.dart';
import 'presentation/pages/vehicles_page.dart';

abstract final class VehiclesModule {
  static final _repository = InMemoryVehicleRepository();

  static Widget buildPage({Key? key}) {
    return VehiclesPage(
      key: key,
      repository: _repository,
    );
  }
}
