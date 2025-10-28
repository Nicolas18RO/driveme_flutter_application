// ignore_for_file: non_constant_identifier_names

class Customer {
  final int id_customer;
  final String full_name_customer;
  final String phone_customer;
  final String document_customer;
  final String email_customer;
  final int role;

  Customer({
    required this.id_customer,
    required this.full_name_customer,
    required this.phone_customer,
    required this.document_customer,
    required this.email_customer,
    this.role = 2,
  });
}
