import 'package:flutter/foundation.dart';

enum ViewState {
  idle,
  loading,
  success,
  error,
}

abstract class BaseViewModel extends ChangeNotifier {
  ViewState _state = ViewState.idle;
  String? _errorMessage;

  ViewState get state => _state;
  String? get errorMessage => _errorMessage;

  bool get isIdle => _state == ViewState.idle;
  bool get isLoading => _state == ViewState.loading;
  bool get isSuccess => _state == ViewState.success;
  bool get isError => _state == ViewState.error;

  void setState(ViewState newState, {String? errorMessage}) {
    _state = newState;
    _errorMessage = errorMessage;
    notifyListeners();
  }

  void setIdle() => setState(ViewState.idle);
  void setLoading() => setState(ViewState.loading);
  void setSuccess() => setState(ViewState.success);
  void setError(String message) => setState(ViewState.error, errorMessage: message);
}
