import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drive_me_application_v02/Models/user_model.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'users';

  // Guardar o actualizar datos de usuario en Firestore
  Future<void> saveUser(UserModel user) async {
    await _firestore.collection(_collection).doc(user.uid).set(
          user.toMap(),
          SetOptions(merge: true),
        );
  }

  // Obtener perfil y rol del usuario
  Future<UserModel?> getUser(String uid) async {
    final doc = await _firestore.collection(_collection).doc(uid).get();
    if (doc.exists && doc.data() != null) {
      return UserModel.fromMap(doc.data()!, doc.id);
    }
    return null;
  }

  // Actualizar solo el rol del usuario si es necesario
  Future<void> updateUserRole(String uid, UserRole role) async {
    await _firestore.collection(_collection).doc(uid).update({
      'role': role.toValue(),
    });
  }
}
