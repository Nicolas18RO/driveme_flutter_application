import 'package:drive_me_application_v02/User%20Module/Driver/Data/DataSources/driver_remote_datasource.dart';
import 'package:drive_me_application_v02/User%20Module/Driver/Domain/Repository/driver_repository.dart';
import 'package:drive_me_application_v02/User%20Module/Driver/Domain/driver.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../Domain/Repository/driver_repository.dart';
import '../DataSources/driver_remote_datasources_impl.dart';
import '../Models/driver_model.dart';

class DriverRepositoryImpl implements DriverRepository {
  final DriverRemoteDataSourceImpl remoteDataSource;
  DriverRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<Driver>> getAllDrivers() async {
    final models = await remoteDataSource.getAllDrivers();
    return models;
  }

  @override
  Future<Driver> getDriverById(int id) async {
    return await remoteDataSource.getDriverById(id);
  }

  @override
  Future<Driver> createDriver(Driver driver) async {
    final model = DriverModel(
      id_drive: driver.id_drive,
      document_driver: driver.document_driver,
      full_name_driver: driver.full_name_driver,
      email_driver: driver.email_driver,
      phone_driver: driver.phone_driver,
      role: driver.role,
    );

    final createdModel = await remoteDataSource.createDriver(model);
    return createdModel; // DriverModel extends Driver
  }

  @override
  Future<void> updateDriver(Driver driver) async {
    await remoteDataSource.updateDriver(driver as DriverModel);
  }

  @override
  Future<void> deleteDriver(int id) async {
    await remoteDataSource.deleteDriver(id);
  }

  Future<int?> getCurrentDriverId() async {
    final prefs = await SharedPreferences.getInstance();
    final driverId = prefs.getInt('current_driver_id');
    return driverId;
  }
}
