import 'package:flutter/material.dart';
import 'data/repositories/in_memory_advertising_repository.dart';
import 'presentation/pages/advertising_page.dart';

abstract final class AdvertisingModule {
  static final _repository = InMemoryAdvertisingRepository();

  static Widget buildPage({Key? key}) {
    return AdvertisingPage(
      key: key,
      repository: _repository,
    );
  }
}
