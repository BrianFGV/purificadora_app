import '../../domain/entities/advertising.dart';
import '../../domain/repositories/advertising_repository.dart';

class InMemoryAdvertisingRepository implements AdvertisingRepository {
  final List<Advertising> _ads = [];

  InMemoryAdvertisingRepository({List<Advertising>? initialAds}) {
    if (initialAds != null) {
      _ads.addAll(initialAds);
    }
  }

  @override
  Future<List<Advertising>> getAdvertisements() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return List.unmodifiable(_ads);
  }

  @override
  Future<Advertising> getAdvertisementById(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _ads.firstWhere((ad) => ad.id == id);
  }

  @override
  Future<Advertising> createAdvertisement(Advertising ad) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final newAd = ad.copyWith(id: DateTime.now().millisecondsSinceEpoch.toString());
    _ads.add(newAd);
    return newAd;
  }

  @override
  Future<Advertising> updateAdvertisement(Advertising ad) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final index = _ads.indexWhere((a) => a.id == ad.id);
    if (index != -1) {
      _ads[index] = ad;
      return ad;
    }
    throw Exception('Advertisement not found');
  }

  @override
  Future<void> deleteAdvertisement(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _ads.removeWhere((a) => a.id == id);
  }
}
