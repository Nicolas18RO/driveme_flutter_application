// ignore_for_file: non_constant_identifier_names

class Driver {
  final int id_drive;
  final String document_driver;
  final String full_name_driver;
  final String email_driver;
  final String phone_driver;
  final int role;

  Driver({
    required this.id_drive,
    required this.document_driver,
    required this.full_name_driver,
    required this.email_driver,
    required this.phone_driver,
    this.role = 1,
  });
}
