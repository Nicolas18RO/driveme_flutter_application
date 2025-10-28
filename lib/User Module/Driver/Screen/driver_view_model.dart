import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../Data/DataSources/driver_remote_datasources_impl.dart';
import '../Data/Repositories/driver_repositories_impl.dart';
import '../Domain/Use Cases/create_new_driver_usecase.dart';
import '../Data/Models/driver_model.dart';
import '../Domain/driver.dart';

class DriverViewModel extends ChangeNotifier {
  final TextEditingController documentController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  bool isLoading = false;
  String? errorMessage;

  String _firebaseEmail() =>
      FirebaseAuth.instance.currentUser?.email?.trim() ?? '';

  bool get canSubmit {
    final email = _firebaseEmail();
    return nameController.text.trim().isNotEmpty &&
        phoneController.text.trim().isNotEmpty &&
        (documentController.text.trim().isNotEmpty || email.isNotEmpty) &&
        !isLoading;
  }

  int? _currentDriverId; // NEW
  int? get currentDriverId => _currentDriverId;

  Future<bool> createDriver() async {
    errorMessage = null;
    if (!canSubmit) {
      errorMessage = 'Complete los campos requeridos';
      notifyListeners();
      return false;
    }

    final userEmail = _firebaseEmail();
    if (userEmail.isEmpty) {
      errorMessage = 'No hay sesión activa. Inicia sesión para continuar.';
      notifyListeners();
      return false;
    }

    isLoading = true;
    notifyListeners();

    try {
      final driver = Driver(
        id_drive: 0,
        document_driver: documentController.text.trim(),
        full_name_driver: nameController.text.trim(),
        email_driver: userEmail,
        phone_driver: phoneController.text.trim(),
        role: 1,
      );

      // replace the undefined createDriverUseCase usage with explicit creation
      final dataSource = DriverRemoteDataSourceImpl(client: http.Client());
      final repository = DriverRepositoryImpl(remoteDataSource: dataSource);
      final createDriverUseCase = CreateDriver(repository);

      final createdDriver = await createDriverUseCase(driver);

      // store id locally (guarded)
      _currentDriverId = createdDriver.id_drive;
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('current_driver_id', _currentDriverId!);
      } catch (e, st) {
        debugPrint('Warning: could not save current_driver_id to SharedPreferences: $e\n$st');
      }

      // success UI flow
      isLoading = false;
      notifyListeners();

      documentController.clear();
      nameController.clear();
      phoneController.clear();

      return true;
    } catch (e) {
      isLoading = false;
      errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // helper to load persisted id (call when initializing if needed)
  Future<void> loadSavedDriverId() async {
    final prefs = await SharedPreferences.getInstance();
    _currentDriverId = prefs.getInt('current_driver_id');
    notifyListeners();
  }

  @override
  void dispose() {
    documentController.dispose();
    nameController.dispose();
    phoneController.dispose();
    super.dispose();
  }
}
