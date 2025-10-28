import '../driver.dart';

abstract class DriverRepository {
  Future<Driver> createDriver(Driver driver); // changed
  Future<List<Driver>> getAllDrivers();
  Future<Driver> getDriverById(int id);
  Future<void> updateDriver(Driver driver);
  Future<void> deleteDriver(int id);
}
