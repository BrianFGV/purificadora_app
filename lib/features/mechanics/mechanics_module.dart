import 'package:flutter/material.dart';
import 'data/repositories/in_memory_mechanic_repository.dart';
import 'presentation/pages/mechanics_page.dart';

abstract final class MechanicsModule {
  static final _repository = InMemoryMechanicRepository();

  static Widget buildPage({Key? key}) {
    return MechanicsPage(
      key: key,
      repository: _repository,
    );
  }
}
