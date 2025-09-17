import 'package:drive_me_application_v02/Login%20Module/Model/user_model.dart';
import 'package:drive_me_application_v02/Login%20Module/Services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class RegisterViewModel extends ChangeNotifier {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;
  UserModel? user;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> signInWithGoogle() async {
    _setLoading(true);
    notifyListeners();
    try {
      UserCredential credential = await AuthService().singInWithGoogle();
      user =
          UserModel(uid: credential.user!.uid, email: credential.user!.email);
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    }
    _setLoading(false);
    notifyListeners();
  }

  Future<User?> registerWithEmail() async {
    _setLoading(true);
    _errorMessage = null;
    notifyListeners();
    try {
      if (passwordController.text != confirmPasswordController.text) {
        _errorMessage = 'Las contraseñas no coinciden!';
        _setLoading(false);
        notifyListeners();
        return null;
      }
      UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
              email: emailController.text.trim(),
              password: passwordController.text.trim());

      User? user = userCredential.user;
      if (user != null && !user.emailVerified) {
        await user.sendEmailVerification();
      }
      _setLoading(false);
      notifyListeners();
      return user;
    } on FirebaseAuthException catch (e) {
      _errorMessage = e.code;
      _setLoading(false);
      notifyListeners();
      return null;
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
