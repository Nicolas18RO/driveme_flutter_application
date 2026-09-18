import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drive_me_application_v02/core/constants/app_constants.dart';
import 'package:drive_me_application_v02/data/models/contacto_model.dart';
import 'package:drive_me_application_v02/data/models/usuario_model.dart';
import 'package:drive_me_application_v02/data/models/viaje_model.dart';

class FirestoreDataSource {

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference get _users => _firestore.collection(AppConstants.usersCollection);
  CollectionReference get _rides => _firestore.collection(AppConstants.ridesCollection);

  // --- Usuarios ---
  Future<void> saveUser(UsuarioModel user) async {
    await _users.doc(user.uid).set(user.toMap(), SetOptions(merge: true));
  }

  Future<UsuarioModel?> getUser(String uid) async {
    final doc = await _users.doc(uid).get();
    if (doc.exists && doc.data() != null) {
      return UsuarioModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
    }
    return null;
  }

  Stream<UsuarioModel?> streamUser(String uid) {
    return _users.doc(uid).snapshots().map((doc) {
      if (doc.exists && doc.data() != null) {
        return UsuarioModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    });
  }

  Future<void> updateUserLocation(String uid, double lat, double lng) async {
    await _users.doc(uid).update({
      'currentLat': lat,
      'currentLng': lng,
    });
  }

  Future<void> updateUserOnlineStatus(String uid, bool isOnline) async {
    await _users.doc(uid).update({
      'isOnline': isOnline,
    });
  }

  Future<List<UsuarioModel>> getOnlineDrivers() async {
    final snapshot = await _users
        .where('rol', isEqualTo: AppConstants.roleConductor)
        .where('isOnline', isEqualTo: true)
        .get();

    return snapshot.docs
        .map((doc) => UsuarioModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  // --- Viajes ---
  Future<String> createRide(ViajeModel viaje) async {
    final docRef = await _rides.add(viaje.toMap());
    return docRef.id;
  }

  Stream<ViajeModel?> streamRide(String rideId) {
    return _rides.doc(rideId).snapshots().map((doc) {
      if (doc.exists && doc.data() != null) {
        return ViajeModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    });
  }

  Stream<List<ViajeModel>> streamAvailableRides() {
    return _rides
        .where('status', isEqualTo: AppConstants.statusRequested)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ViajeModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    });
  }

  Stream<List<ViajeModel>> streamRidesForDriver(String driverId) {
    return _rides
        .where('driverId', isEqualTo: driverId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ViajeModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    });
  }

  Future<void> updateRideStatus(String rideId, String status) async {
    await _rides.doc(rideId).update({
      'status': status,
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }

  Future<void> acceptRide({
    required String rideId,
    required String driverId,
    required String driverEmail,
    String? driverName,
  }) async {
    await _rides.doc(rideId).update({
      'driverId': driverId,
      'driverEmail': driverEmail,
      'driverName': driverName,
      'status': AppConstants.statusAccepted,
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }

  Future<void> updateCurrentNotifiedDriver(String rideId, String driverId) async {
    await _rides.doc(rideId).update({
      'currentNotifiedDriverId': driverId,
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }

  Future<List<ViajeModel>> getRidesByPassenger(String passengerId) async {
    final snapshot = await _rides
        .where('passengerId', isEqualTo: passengerId)
        .get();

    final list = snapshot.docs
        .map((doc) => ViajeModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();

    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Future<List<ViajeModel>> getRidesByDriver(String driverId) async {
    final snapshot = await _rides
        .where('driverId', isEqualTo: driverId)
        .get();

    final list = snapshot.docs
        .map((doc) => ViajeModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();

    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Future<void> rateRide(String rideId, Map<String, dynamic> ratingMap) async {
    await _rides.doc(rideId).update({
      'rating': ratingMap,
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }

  // --- Contactos de Confianza ---
  CollectionReference _contactos(String userId) =>
      _users.doc(userId).collection('contactos');

  Future<List<ContactoModel>> getContactos(String userId) async {
    final snapshot = await _contactos(userId).orderBy('fechaRegistro', descending: true).get();
    return snapshot.docs
        .map((d) => ContactoModel.fromMap(d.data() as Map<String, dynamic>, d.id))
        .toList();
  }

  Future<String> addContacto(String userId, ContactoModel contacto) async {
    final ref = await _contactos(userId).add(contacto.toMap());
    return ref.id;
  }

  Future<void> deleteContacto(String userId, String contactoId) async {
    await _contactos(userId).doc(contactoId).delete();
  }

  // --- Simulación de Conductor Demo en Firestore (Modo Piloto 1 Dispositivo) ---
  Future<void> simularAceptacionConductorDemo(String rideId) async {
    const String demoDriverId = 'conductor_demo_ubate';

    await _rides.doc(rideId).update({
      'driverId': demoDriverId,
      'driverName': 'Don Carlos Rodríguez (Taxi WDF-123)',
      'driverEmail': 'carlos.taxi@driveme.com',
      'status': AppConstants.statusAccepted,
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }
}

