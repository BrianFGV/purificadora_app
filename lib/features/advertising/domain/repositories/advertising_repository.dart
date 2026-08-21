import '../entities/advertising.dart';

abstract class AdvertisingRepository {
  Future<List<Advertising>> getAdvertisements();
  Future<Advertising> getAdvertisementById(String id);
  Future<Advertising> createAdvertisement(Advertising ad);
  Future<Advertising> updateAdvertisement(Advertising ad);
  Future<void> deleteAdvertisement(String id);
}
