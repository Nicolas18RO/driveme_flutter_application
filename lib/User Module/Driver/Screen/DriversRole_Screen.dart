import 'package:drive_me_application_v02/Componets/MyButton.dart';
import 'package:drive_me_application_v02/Componets/MyText.dart';
import 'package:drive_me_application_v02/Componets/MyTextField.dart';
import 'package:drive_me_application_v02/Login%20Module/Style/background_style.dart';
import 'package:drive_me_application_v02/User%20Module/Driver/Vehicle/Screen/VehicleDriver_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'driver_view_model.dart';

class DriversRole extends StatefulWidget {
  const DriversRole({super.key});

  @override
  State<DriversRole> createState() => _DriversRoleState();
}

class _DriversRoleState extends State<DriversRole> {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => DriverViewModel(),
      child: Consumer<DriverViewModel>(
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
                    )),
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
                                      flex: 1,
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
                                      flex: 1,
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
                                            final ok = await vm.createDriver();
                                            if (!mounted) return;
                                            if (ok) {
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(
                                                const SnackBar(
                                                    content: Text(
                                                        'Conductor creado')),
                                              );
                                              Navigator.pushReplacement(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) =>
                                                      const VehicleDriverScreen(),
                                                ),
                                              );
                                            } else {
                                              showDialog(
                                                context: context,
                                                builder: (_) => AlertDialog(
                                                  title: const Text('Error'),
                                                  content: Text(vm
                                                          .errorMessage ??
                                                      'Error creando conductor'),
                                                ),
                                              );
                                            }
                                          },
                                          text: 'Siguiente',
                                        ),
                                )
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
