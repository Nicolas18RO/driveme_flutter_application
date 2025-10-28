import '../../Domain/driver.dart';

class DriverModel extends Driver {
  DriverModel({
    required int id_drive,
    required String document_driver,
    required String full_name_driver,
    required String email_driver,
    required String phone_driver,
    int role = 1,
  }) : super(
          id_drive: id_drive,
          document_driver: document_driver,
          full_name_driver: full_name_driver,
          email_driver: email_driver,
          phone_driver: phone_driver,
          role: role,
        );

  // Factory constructor to create a DriverModel from JSON
  factory DriverModel.fromJson(Map<String, dynamic> json) {
    return DriverModel(
      id_drive: json['id_drive'] ?? json['id'] ?? 0,
      document_driver: json['document_driver'] ?? '',
      full_name_driver: json['full_name_driver'] ?? '',
      email_driver: json['email_driver'] ?? '',
      phone_driver: json['phone_driver'] ?? '',
      role: json['role'] ?? 1,
    );
  }

  // Method to convert a DriverModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'role': role,
      'document_driver': document_driver,
      'full_name_driver': full_name_driver,
      'email_driver': email_driver,
      'phone_driver': phone_driver,
      if (id_drive != 0) 'id_drive': id_drive,
    };
  }
}
