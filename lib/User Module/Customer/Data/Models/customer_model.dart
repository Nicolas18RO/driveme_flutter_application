import 'package:drive_me_application_v02/User%20Module/Customer/Domain/customer.dart';

class CustomerModel extends Customer {
  CustomerModel({
    required int id_customer,
    required String full_name_customer,
    required String phone_customer,
    required String document_customer,
    required String email_customer,
    int role = 2,
  }) : super(
          id_customer: id_customer,
          full_name_customer: full_name_customer,
          phone_customer: phone_customer,
          document_customer: document_customer,
          email_customer: email_customer,
          role: role,
        );

  // Factory constructor to create a CustomerModel from JSON
  factory CustomerModel.fromJson(Map<String, dynamic> json) {
    // Accept either "driver" or "customer" keys
    final document = json['document_driver'] ??
        json['document_customer'] ??
        json['document'] ??
        '';
    final fullName = json['full_name_driver'] ??
        json['full_name_customer'] ??
        json['full_name'] ??
        '';
    final email = json['email_driver'] ??
        json['email_customer'] ??
        json['email'] ??
        '';
    final phone = json['phone_driver'] ??
        json['phone_customer'] ??
        json['phone'] ??
        '';
    final role = json['role'] ?? 2;
    final id = json['id_customer'] ??
        json['id'] ??
        json['id_driver'] ??
        0;

    return CustomerModel(
      id_customer: id is int ? id : int.tryParse(id.toString()) ?? 0,
      document_customer: document.toString(),
      full_name_customer: fullName.toString(),
      email_customer: email.toString(),
      phone_customer: phone.toString(),
      role: role is int ? role : int.tryParse(role.toString()) ?? 2,
    );
  }

  // Method to convert a CustomerModel to JSON (match backend keys)
  Map<String, dynamic> toJson() {
    return {
      'role': role,
      // backend expects these keys:
      'document_customer': document_customer,
      'full_name_customer': full_name_customer,
      'email_customer': email_customer,
      'phone_customer': phone_customer,
      // keep driver_* for compatibility if you want:
      'document_driver': document_customer,
      'full_name_driver': full_name_customer,
      'email_driver': email_customer,
      'phone_driver': phone_customer,
      if (id_customer != 0) 'id_customer': id_customer,
    };
  }
}
