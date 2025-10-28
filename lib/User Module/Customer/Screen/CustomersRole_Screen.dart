import 'package:drive_me_application_v02/Componets/MyButton.dart';
import 'package:drive_me_application_v02/Componets/MyText.dart';
import 'package:drive_me_application_v02/Componets/MyTextField.dart';
import 'package:drive_me_application_v02/Home%20Module/Screen/home_screen.dart';
import 'package:drive_me_application_v02/Login%20Module/Style/background_style.dart';
import 'package:drive_me_application_v02/User%20Module/Customer/Screen/view_model_customer.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CustomersRole extends StatefulWidget {
  const CustomersRole({super.key});

  @override
  State<CustomersRole> createState() => _CustomersRoleState();
}

class _CustomersRoleState extends State<CustomersRole> {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CustomerViewModel(),
      child: Consumer<CustomerViewModel>(
        builder: (context, vm, child) {
          return Scaffold(
            body: Stack(
              children: <Widget>[
                const Background(),
                Positioned(
                  top: -50,
                  left: 200,
                  child: Transform.rotate(
                    angle: 4.5,
                    child: const ContainerBackground(),
                  ),
                ),
                Positioned(
                  top: -150,
                  left: 80,
                  child: Transform.rotate(
                    angle: 8,
                    child: const ContainerBackground(),
                  ),
                ),
                Align(
                  child: SingleChildScrollView(
                    child: Center(
                      child: Column(
                        children: [
                          const SizedBox(height: 30),
                          const Logo(),
                          const SizedBox(height: 50),
                          ContainerBlur(
                            widthContainerBlur: 300,
                            heigthContainerBlur: 430,
                            child: Column(
                              children: [
                                const SizedBox(height: 20),
                                const MyText(
                                    texto: 'Información Personal: ',
                                    fontSizeText: 20),
                                const SizedBox(height: 20),

                                // Document
                                Row(
                                  children: [
                                    const SizedBox(width: 10),
                                    Image.asset('lib/Images/icon_document.png',
                                        width: 28,
                                        height: 28,
                                        color: Colors.white),
                                    Flexible(
                                      flex: 1,
                                      child: MyTextField(
                                        controller: vm.documentController,
                                        obscureText: false,
                                        hintText: 'Documento de identidad',
                                        keyboardType: TextInputType.number,
                                      ),
                                    ),
                                  ],
                                ),

                                // Full name
                                Row(
                                  children: [
                                    const SizedBox(width: 10),
                                    Image.asset('lib/Images/icon_name.png',
                                        width: 28,
                                        height: 28,
                                        color: Colors.white),
                                    Flexible(
                                      flex: 2,
                                      child: MyTextField(
                                        controller: vm.nameController,
                                        obscureText: false,
                                        hintText: 'Nombre Completo',
                                        keyboardType: TextInputType.text,
                                      ),
                                    ),
                                  ],
                                ),

                                // Phone
                                Row(
                                  children: [
                                    const SizedBox(width: 10),
                                    Image.asset('lib/Images/icon_phone.png',
                                        width: 28,
                                        height: 28,
                                        color: Colors.white),
                                    Flexible(
                                      flex: 2,
                                      child: MyTextField(
                                        controller: vm.phoneController,
                                        obscureText: false,
                                        hintText: 'Numero de telefono',
                                        keyboardType: TextInputType.phone,
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 20),

                                if (vm.errorMessage != null)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12.0),
                                    child: Text(vm.errorMessage!,
                                        style: const TextStyle(
                                            color: Colors.redAccent)),
                                  ),

                                const SizedBox(height: 8),

                                Center(
                                  child: vm.isLoading
                                      ? const CircularProgressIndicator()
                                      : MyButton(
                                          onTap: () async {
                                            final ok =
                                                await vm.createCustomer();
                                            if (!mounted) return;
                                            if (ok) {
                                              // clear fields handled in VM? if not, clear here
                                              vm.documentController.clear();
                                              vm.emailController.clear();
                                              vm.nameController.clear();
                                              vm.phoneController.clear();

                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(
                                                const SnackBar(
                                                    content:
                                                        Text('Cliente creado')),
                                              );

                                              Navigator.pushReplacement(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) =>
                                                      const HomeScreen(),
                                                ),
                                              );
                                            } else {
                                              // show error (vm.errorMessage already set)
                                              showDialog(
                                                context: context,
                                                builder: (_) => AlertDialog(
                                                  title: const Text('Error'),
                                                  content: Text(vm
                                                          .errorMessage ??
                                                      'Error creando cliente'),
                                                ),
                                              );
                                            }
                                          },
                                          text: 'Enviar',
                                        ),
                                ),
                                const SizedBox(height: 8),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              ],
            ),
          );
        },
      ),
    );
  }
}
