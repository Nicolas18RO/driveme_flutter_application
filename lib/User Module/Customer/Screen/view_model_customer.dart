import 'package:firebase_auth/firebase_auth.dart';
import 'dart:async';
import 'package:drive_me_application_v02/User%20Module/Customer/Data/DataSources/customer_remote_datasource_impl.dart';
import 'package:drive_me_application_v02/User%20Module/Customer/Data/Repositories/customer_repository_impl.dart';
import 'package:drive_me_application_v02/User%20Module/Customer/Domain/Use%20Cases/create_new_customer_use_case.dart';
import 'package:drive_me_application_v02/User%20Module/Customer/Domain/customer.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class CustomerViewModel extends ChangeNotifier {
  final TextEditingController documentController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  bool isLoading = false;
  String? errorMessage;

  // basic local validation — now considers Firebase current user email
  bool get canSubmit {
    final firebaseEmail = FirebaseAuth.instance.currentUser?.email;
    return nameController.text.trim().isNotEmpty &&
        phoneController.text.trim().isNotEmpty &&
        (documentController.text.trim().isNotEmpty ||
            (firebaseEmail != null && firebaseEmail.isNotEmpty)) &&
        !isLoading;
  }

  Future<bool> createCustomer() async {
    errorMessage = null;
    if (!canSubmit) {
      errorMessage = 'Complete los campos requeridos';
      notifyListeners();
      return false;
    }

    isLoading = true;
    notifyListeners();

    try {
      final firebaseEmail = FirebaseAuth.instance.currentUser?.email ?? '';

      debugPrint('Creating customer: name=${nameController.text}, '
          'phone=${phoneController.text}, doc=${documentController.text}, '
          'email=$firebaseEmail');

      final client = http.Client();
      final dataSource = CustomerRemoteDataSourceImpl(client: client);
      final repository = CustomerRepositoryImpl(remoteDataSource: dataSource);
      final useCase = CreateCustomer(repository);

      final customer = Customer(
        id_customer: 0,
        document_customer: documentController.text.trim(),
        email_customer: firebaseEmail, // use current Firebase email
        full_name_customer: nameController.text.trim(),
        phone_customer: phoneController.text.trim(),
        role: 2, // ensure role=2 is sent
      );

      await useCase(customer);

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
    documentController.dispose();
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    super.dispose();
  }
}
