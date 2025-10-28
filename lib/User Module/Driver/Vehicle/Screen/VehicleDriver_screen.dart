import 'package:drive_me_application_v02/Componets/MyButton.dart';
import 'package:drive_me_application_v02/Componets/MyText.dart';
import 'package:drive_me_application_v02/Componets/MyTextField.dart';
import 'package:drive_me_application_v02/Componets/myTextFieldDate.dart';
import 'package:drive_me_application_v02/Login%20Module/Style/background_style.dart';
import 'package:drive_me_application_v02/User%20Module/Driver/Vehicle/Services/uppercase.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pinput/pinput.dart';
import 'package:provider/provider.dart';

import '../Models/vehicle_view_model.dart';

class VehicleDriverScreen extends StatefulWidget {
  const VehicleDriverScreen({
    super.key,
  });

  @override
  State<VehicleDriverScreen> createState() => _VehicleDriverScreenState();
}

class _VehicleDriverScreenState extends State<VehicleDriverScreen> {
  final PinTheme defaultPinTheme = PinTheme(
    width: 35,
    height: 51,
    textStyle: const TextStyle(
        fontSize: 22, color: Color(0xFF39006F), fontWeight: FontWeight.bold),
    decoration: BoxDecoration(
      color: const Color(0xFFFAF4FF),
      border: Border.all(color: const Color(0xFFE8D0FF)),
      borderRadius: BorderRadius.circular(10),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => VehicleSelectionViewModel(),
      child: Consumer<VehicleSelectionViewModel>(
        builder: (context, vm, child) {
          return Scaffold(
            body: Stack(
              children: <Widget>[
                //Background
                const Background(),

                //ContainerBackground top-right
                Positioned(
                    top: -60,
                    right: 240,
                    child: Transform.rotate(
                      angle: 5,
                      child: const ContainerBackground(),
                    )),

                //ContainerBackground top-right
                Positioned(
                    top: -150,
                    right: 80,
                    child: Transform.rotate(
                      angle: 9,
                      child: const ContainerBackground(),
                    )),

                Align(
                  child: SingleChildScrollView(
                    child: Center(
                      child: Column(
                        children: [
                          const SizedBox(height: 30),
                          //const Logo(),
                          const SizedBox(height: 20),
                          const MyText(
                              texto: 'Información del Vehiculo: ',
                              fontSizeText: 20),
                          const SizedBox(height: 20),

                          // Card / blur container with vehicle selection
                          ContainerBlur(
                            widthContainerBlur:
                                MediaQuery.of(context).size.width * 0.85,
                            heigthContainerBlur:
                                MediaQuery.of(context).size.height * 0.85,
                            child: SingleChildScrollView(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 8),
                                child: Center(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(height: 8),
                                      // Vehicle Type Selection TEXT//
                                      const Center(
                                        child: MyText(
                                            texto: 'Tipo de Vehiculo:',
                                            fontSizeText: 12),
                                      ),
                                      const SizedBox(height: 12),

                                      // RadioListTile list for vehicle selection //
                                      SingleChildScrollView(
                                        scrollDirection: Axis.horizontal,
                                        child: Row(
                                          children: vm.vehicles.map((vehicle) {
                                            final bool isSelected =
                                                vm.selectedVehicle == vehicle;

                                            return GestureDetector(
                                              onTap: () =>
                                                  vm.selectVehicle(vehicle),
                                              child: Container(
                                                width: 70,
                                                margin:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 8),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 12,
                                                        horizontal: 8),
                                                decoration: BoxDecoration(
                                                  color: isSelected
                                                      ? Colors.orange
                                                      : Colors.white70,
                                                  borderRadius:
                                                      BorderRadius.circular(18),
                                                  border: Border.all(
                                                    color: isSelected
                                                        ? Colors.orange
                                                        : Colors.white,
                                                    width: 2,
                                                  ),
                                                ),
                                                child: Column(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Image.asset(
                                                      vehicle.iconPath,
                                                      width: 30,
                                                      height: 30,
                                                      color: isSelected
                                                          ? Colors.white
                                                          : Colors.black,
                                                    ),
                                                    const SizedBox(height: 8),
                                                    Text(
                                                      vehicle.name,
                                                      style: TextStyle(
                                                          color: isSelected
                                                              ? Colors.white
                                                              : Colors.black,
                                                          fontSize: 8,
                                                          fontWeight: isSelected
                                                              ? FontWeight.bold
                                                              : FontWeight
                                                                  .normal),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            );
                                          }).toList(),
                                        ),
                                      ),

                                      // Plate Vehicle TEXT//
                                      const SizedBox(height: 20),
                                      const Center(
                                        child: MyText(
                                            texto: 'Placa del Vehiculo:',
                                            fontSizeText: 12),
                                      ),
                                      const SizedBox(height: 8),

                                      // Pinput for Plate Vehicle //
                                      Center(
                                        child: Pinput(
                                          controller:
                                              vm.plateController, // bind to VM
                                          length: 6,
                                          keyboardType: TextInputType.text,
                                          inputFormatters: [
                                            FilteringTextInputFormatter.allow(
                                                RegExp('[A-Za-z0-9]')),
                                            UpperCaseTextFormatter(),
                                          ],
                                          defaultPinTheme: defaultPinTheme,
                                          onCompleted: (String value) {
                                            // optional: you can react immediately
                                            // vm.plateController.text = value; // not required
                                          },
                                        ),
                                      ),

                                      const SizedBox(height: 16),

                                      const Center(
                                        child: MyText(
                                            texto: 'Año del Vehiculo:',
                                            fontSizeText: 12),
                                      ),
                                      const SizedBox(height: 10),

                                      Center(
                                        child: Pinput(
                                          controller: vm.yearController,
                                          length: 4,
                                          keyboardType: TextInputType.number,
                                          inputFormatters: [
                                            FilteringTextInputFormatter
                                                .digitsOnly
                                          ],
                                          defaultPinTheme: defaultPinTheme,
                                        ),
                                      ),

                                      Row(
                                        children: [
                                          Image.asset(
                                              'lib/Images/icon_modelCar.png',
                                              width: 28,
                                              height: 28,
                                              color: Colors.white),
                                          Flexible(
                                            flex: 1,
                                            child: MyTextField(
                                              controller: vm.modelController,
                                              obscureText: false,
                                              hintText: '"Spark GT"',
                                              keyboardType: TextInputType.text,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const Center(
                                          child: MyText(
                                              texto: 'Modelo Vehiculo',
                                              fontSizeText: 11)),

                                      // SOAT date input - bind to VM
                                      Row(
                                        children: [
                                          Image.asset(
                                              'lib/Images/icon_calendar.png',
                                              width: 28,
                                              height: 28,
                                              color: Colors.white),
                                          Flexible(
                                            flex: 1,
                                            child: MyTextFieldDate(
                                              controller: vm.soatController,
                                              obscureText: false,
                                              hintText: 'Expiración SOAT',
                                              isDate: true,
                                            ),
                                          ),
                                        ],
                                      ),

                                      const Center(
                                        child: MyText(
                                            texto: 'Expiracion SOAT',
                                            fontSizeText: 11),
                                      ),
                                      Row(
                                        children: [
                                          Image.asset(
                                              'lib/Images/icon_calendar.png',
                                              width: 28,
                                              height: 28,
                                              color: Colors.white),
                                          Flexible(
                                            flex: 1,
                                            child: MyTextFieldDate(
                                              controller: vm.tecnicoController,
                                              obscureText: false,
                                              hintText:
                                                  'Expiración Tecnicomecánica',
                                              isDate: true,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const Center(
                                        child: MyText(
                                            texto: 'Expiracion Tecnicomecanica',
                                            fontSizeText: 11),
                                      ),

                                      // show VM error if any
                                      if (vm.errorMessage != null) ...[
                                        const SizedBox(height: 12),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8.0),
                                          child: Text(vm.errorMessage!,
                                              style: const TextStyle(
                                                  color: Colors.redAccent)),
                                        ),
                                      ],

                                      const SizedBox(height: 20),

                                      Center(
                                        child: vm.isLoading
                                            ? const CircularProgressIndicator()
                                            : MyButton(
                                                onTap: vm.canSave
                                                    ? () async {
                                                        final ok = await vm
                                                            .saveVehicle();
                                                        if (!mounted) return;
                                                        if (ok) {
                                                          ScaffoldMessenger.of(
                                                                  context)
                                                              .showSnackBar(
                                                            SnackBar(
                                                              content: Text(
                                                                'Guardado: ${vm.selectedVehicle!.name} - ${vm.vehiclePlate}',
                                                              ),
                                                            ),
                                                          );
                                                          // TODO: navegar o cerrar pantalla si es necesario
                                                        } else {
                                                          final msg =
                                                              vm.errorMessage ??
                                                                  'Error';
                                                          showDialog(
                                                            context: context,
                                                            builder: (_) =>
                                                                AlertDialog(
                                                              title: const Text(
                                                                  'Error'),
                                                              content:
                                                                  Text(msg),
                                                            ),
                                                          );
                                                        }
                                                      }
                                                    : () {
                                                        // If not savable, show a short validation message
                                                        final msg = vm
                                                                .errorMessage ??
                                                            'Complete los campos requeridos';
                                                        showDialog(
                                                          context: context,
                                                          builder: (_) =>
                                                              AlertDialog(
                                                            title: const Text(
                                                                'Atención'),
                                                            content: Text(msg),
                                                          ),
                                                        );
                                                      },
                                                text: 'Continuar',
                                              ),
                                      ),
                                      const SizedBox(height: 20),
                                    ],
                                  ),
                                ),
                              ),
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
