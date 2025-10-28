import '../Repository/driver_repository.dart';
import '../driver.dart';

class CreateDriver {
  final DriverRepository repository;
  CreateDriver(this.repository);

  /// Calls repository to create a driver and returns the created Driver (with id).
  Future<Driver> call(Driver driver) async {
    return await repository.createDriver(driver);
  }
}
