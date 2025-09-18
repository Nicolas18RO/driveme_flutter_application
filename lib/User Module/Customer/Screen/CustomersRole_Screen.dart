import 'package:drive_me_application_v02/Componets/MyButton.dart';
import 'package:drive_me_application_v02/Componets/MyText.dart';
import 'package:drive_me_application_v02/Componets/MyTextField.dart';
import 'package:drive_me_application_v02/Home%20Module/Screen/home_screen.dart';
import 'package:drive_me_application_v02/Login%20Module/Style/background_style.dart';
import 'package:drive_me_application_v02/User%20Module/Customer/Data/DataSources/customer_remote_datasource_impl.dart';
import 'package:drive_me_application_v02/User%20Module/Customer/Data/Repositories/customer_repository_impl.dart';
import 'package:drive_me_application_v02/User%20Module/Customer/Domain/Use%20Cases/create_new_customer_use_case.dart';
import 'package:drive_me_application_v02/User%20Module/Customer/Domain/customer.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class CustomersRole extends StatefulWidget {
  const CustomersRole({
    super.key,
  });

  @override
  State<CustomersRole> createState() => _CustomersRoleState();
}

class _CustomersRoleState extends State<CustomersRole> {
  final TextEditingController documentCustomer = TextEditingController();
  final TextEditingController nameCustomer = TextEditingController();
  final TextEditingController phoneCustomer = TextEditingController();
  final TextEditingController emailCustomer = TextEditingController();
  @override
  void dispose() {
    documentCustomer.dispose();
    nameCustomer.dispose();
    phoneCustomer.dispose();
    emailCustomer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: <Widget>[
          //Background
          const Background(),

          //ContainerBackground top-right
          Positioned(
              top: -50,
              left: 200,
              child: Transform.rotate(
                angle: 4.5,
                child: const ContainerBackground(),
              )),

          //ContainerBackground top-right
          Positioned(
              top: -150,
              left: 80,
              child: Transform.rotate(
                angle: 8,
                child: const ContainerBackground(),
              )),

          Align(
            child: SingleChildScrollView(
              child: Center(
                child: Column(
                  children: [
                    //Logo
                    const SizedBox(height: 30),
                    const Logo(),
                    const SizedBox(height: 20),

                    const MyText(
                        texto: 'Información Personal Pasajero: ',
                        fontSizeText: 20),

                    const SizedBox(height: 20),
                    ContainerBlur(
                        widthContainerBlur: 300,
                        heigthContainerBlur: 430,
                        child: Column(
                          children: [
                            //TextFiel document Customer
                            Row(
                              children: [
                                const SizedBox(
                                  width: 10,
                                ),
                                const Icon(
                                  Icons.badge,
                                  size: 28,
                                  color: Colors.white,
                                ),
                                Flexible(
                                  flex: 1,
                                  child: MyTextField(
                                    controller: documentCustomer,
                                    obscureText: false,
                                    hintText: 'Documento de identidad',
                                    keyboardType: TextInputType.number,
                                  ),
                                ),
                              ],
                            ),

                            //TextFiel nameFull Customer
                            Row(
                              children: [
                                const SizedBox(
                                  width: 10,
                                ),
                                const Icon(
                                  Icons.person,
                                  size: 28,
                                  color: Colors.white,
                                ),
                                Flexible(
                                  flex: 2,
                                  child: MyTextField(
                                    controller: nameCustomer,
                                    obscureText: false,
                                    hintText: 'Nombre Completo',
                                    keyboardType: TextInputType.text,
                                  ),
                                ),
                              ],
                            ),

                            //TextField phone Customer
                            Row(
                              children: [
                                const SizedBox(
                                  width: 10,
                                ),
                                const Icon(
                                  Icons.phone,
                                  size: 28,
                                  color: Colors.white,
                                ),
                                Flexible(
                                  flex: 2,
                                  child: MyTextField(
                                    controller: phoneCustomer,
                                    obscureText: false,
                                    hintText: 'Numero de telefono',
                                    keyboardType: TextInputType.number,
                                  ),
                                ),
                              ],
                            ),

                            //TextField email Customer
                            // MyTextField(
                            //     controller: emailCustomer,
                            //     obscureText: false,
                            //     hintText: 'Correo Electronico'),

                            const SizedBox(
                              height: 20,
                            ),

                            MyButton(
                                onTap: () async {
                                  final String userEmail =
                                      FirebaseAuth.instance.currentUser!.email!;
                                  final customer = Customer(
                                    id_customer:
                                        0, // It's zero because is generated for the Backend
                                    document_customer: documentCustomer.text,
                                    email_customer: userEmail,
                                    full_name_customer: nameCustomer.text,
                                    phone_customer: phoneCustomer.text,
                                  );

                                  final client = http.Client();
                                  final dataSource =
                                      CustomerRemoteDataSourceImpl(
                                          client: client);
                                  final repository = CustomerRepositoryImpl(
                                      remoteDataSource: dataSource);

                                  final createCustomerUseCase =
                                      CreateCustomer(repository);

                                  try {
                                    await createCustomerUseCase(customer);
                                    // Clear the text fields
                                    documentCustomer.clear();
                                    emailCustomer.clear();
                                    nameCustomer.clear();
                                    phoneCustomer.clear();
                                    Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const HomeScreen(),
                                      ),
                                    );
                                  } catch (e) {
                                    // Mostrar error en la UI
                                    print('Error creating Customer: $e');
                                  }
                                },
                                text: 'Enviar')
                          ],
                        )),
                  ],
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}
