import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../Model/user_model.dart';
import '../Services/auth_service.dart';

class LoginViewModel extends ChangeNotifier {
  UserModel? user;
  String? errorMessage;
  bool isLoading = false;

  Future<void> signInWithEmail(String email, String password) async {
    isLoading = true;
    notifyListeners();
    try {
      UserCredential credential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: email, password: password);
      user =
          UserModel(uid: credential.user!.uid, email: credential.user!.email);
      errorMessage = null;
    } catch (e) {
      errorMessage = e.toString();
    }
    isLoading = false;
    notifyListeners();
  }

  Future<void> signInWithGoogle() async {
    isLoading = true;
    notifyListeners();
    try {
      UserCredential credential = await AuthService().singInWithGoogle();
      user =
          UserModel(uid: credential.user!.uid, email: credential.user!.email);
      errorMessage = null;
    } catch (e) {
      errorMessage = e.toString();
    }
    isLoading = false;
    notifyListeners();
  }
}
