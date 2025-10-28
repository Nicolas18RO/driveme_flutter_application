// viewmodels/vehicle_selection_viewmodel.dart
import 'package:flutter/material.dart';
import 'vehicle_model.dart';

class VehicleSelectionViewModel extends ChangeNotifier {
  // Existing list of vehicles
  List<Vehicle> vehicles = [
    Vehicle(name: 'Taxi', iconPath: 'lib/Images/icon_taxi.png'),
    Vehicle(name: 'Camioneta', iconPath: 'lib/Images/icon_camioneta.png'),
    Vehicle(name: 'Furgón', iconPath: 'lib/Images/icon_furgon.png'),
  ];

  Vehicle? _selectedVehicle;
  Vehicle? get selectedVehicle => _selectedVehicle;
  final TextEditingController plateController = TextEditingController();
  final TextEditingController yearController = TextEditingController();
  // NEW: controller for vehicle model (e.g., "Corolla", "H-1", ...)
  final TextEditingController modelController = TextEditingController();
  final TextEditingController soatController = TextEditingController();
  final TextEditingController tecnicoController = TextEditingController();

  bool isLoading = false;
  String? errorMessage;

  String get vehiclePlate => plateController.text.toUpperCase();

  String get vehicleYear => yearController.text;

  String get vehicleSoat => soatController.text;
  String get vehicleTecnico => tecnicoController.text;

  // expose model text
  String get vehicleModel => modelController.text.trim();

  // simple validation for model
  bool get isModelValid => vehicleModel.isNotEmpty && vehicleModel.length >= 2;

  // Validation
  bool get isPlateValid {
    final plate = vehiclePlate;
    final regex = RegExp(r'^[A-Z0-9]{3,6}$'); // adjust to your plate rules
    return regex.hasMatch(plate) && plate.length == 6;
  }

  bool get isYearValid {
    final y = int.tryParse(vehicleYear);
    if (y == null) return false;
    final current = DateTime.now().year;
    return vehicleYear.length == 4 && y >= 1900 && y <= current;
  }

  // Basic date validation (placeholder — replace with strict parsing if needed)
  bool get isSoatValid => vehicleSoat.isNotEmpty;
  bool get isTecnicoValid => vehicleTecnico.isNotEmpty;

  // Combined guard for the View
  bool get canSave =>
      _selectedVehicle != null &&
      isPlateValid &&
      isYearValid &&
      isModelValid &&
      isSoatValid &&
      isTecnicoValid;

  void selectVehicle(Vehicle vehicle) {
    _selectedVehicle = vehicle;
    notifyListeners();
  }

  // Save vehicle info (MVVM: View calls this; ViewModel talks to repository/usecase)
  Future<bool> saveVehicle() async {
    if (!canSave) {
      errorMessage = 'Verifica todos los campos: tipo, placa, año, modelo y fechas';
      notifyListeners();
      return false;
    }

    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      // parse dates if needed...
      // TODO: call repository/use-case to persist vehicle with:
      // _selectedVehicle, vehiclePlate, vehicleYear, vehicleModel, vehicleSoat, vehicleTecnico
      await Future.delayed(const Duration(seconds: 1));

      debugPrint(
          '✅ Vehicle saved: ${_selectedVehicle!.name} - ${vehiclePlate} - ${vehicleYear} - model:${vehicleModel} - SOAT:${vehicleSoat} - TEC:${vehicleTecnico}');

      isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      isLoading = false;
      errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  @override
  void dispose() {
    plateController.dispose();
    yearController.dispose();
    modelController.dispose();
    soatController.dispose();
    tecnicoController.dispose();
    super.dispose();
  }
}
