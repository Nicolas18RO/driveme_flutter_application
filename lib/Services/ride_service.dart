import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drive_me_application_v02/Models/ride_model.dart';

class RideService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'rides';

  // Crear una nueva solicitud de viaje en Firestore
  Future<String> createRide(RideModel ride) async {
    final docRef = await _firestore.collection(_collection).add(ride.toMap());
    return docRef.id;
  }

  // Escuchar un viaje en tiempo real (para ver cambios de estado y conductor)
  Stream<RideModel?> streamRide(String rideId) {
    return _firestore.collection(_collection).doc(rideId).snapshots().map((doc) {
      if (doc.exists && doc.data() != null) {
        return RideModel.fromMap(doc.data()!, doc.id);
      }
      return null;
    });
  }

  // Escuchar viajes disponibles para conductores (estado: requested)
  Stream<List<RideModel>> streamAvailableRides() {
    return _firestore
        .collection(_collection)
        .where('status', isEqualTo: 'requested')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => RideModel.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  // Aceptar viaje por parte de un conductor
  Future<void> acceptRide({
    required String rideId,
    required String driverId,
    required String driverEmail,
  }) async {
    await _firestore.collection(_collection).doc(rideId).update({
      'driverId': driverId,
      'driverEmail': driverEmail,
      'status': RideStatus.accepted.toValue(),
    });
  }

  // Actualizar el estado del viaje (ej: in_progress, completed)
  Future<void> updateRideStatus(String rideId, RideStatus status) async {
    await _firestore.collection(_collection).doc(rideId).update({
      'status': status.toValue(),
    });
  }

  // Cancelar viaje
  Future<void> cancelRide(String rideId) async {
    await _firestore.collection(_collection).doc(rideId).update({
      'status': RideStatus.cancelled.toValue(),
    });
  }
}
