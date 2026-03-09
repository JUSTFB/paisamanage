import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:async';

class UserProvider with ChangeNotifier {
  double _walletBalance = 0.0;
  bool _isLoading = false;
  String? _error;
  FirestoreService? _firestoreService;
  StreamSubscription? _walletSubscription;

  double get walletBalance => _walletBalance;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void update(User? user) {
    if (user != null) {
      _firestoreService = FirestoreService(user.uid);
      _loadWalletBalance();
    } else {
      _firestoreService = null;
      _walletBalance = 0.0;
      _walletSubscription?.cancel();
      _isLoading = false;
      _error = null;
      notifyListeners();
    }
  }

  void _loadWalletBalance() {
    _isLoading = true;
    _error = null;
    notifyListeners();

    _walletSubscription?.cancel();
    _walletSubscription = _firestoreService?.getWalletBalance().listen(
      (balance) {
        _walletBalance = balance;
        _isLoading = false;
        _error = null;
        notifyListeners();
      },
      onError: (e) {
        debugPrint('Error loading wallet balance: $e');
        _isLoading = false;
        _error = 'Could not load wallet data.';
        notifyListeners();
      },
    );
  }

  Future<void> addMoneyToWallet(double amount) async {
    if (_firestoreService != null) {
      await _firestoreService!.updateWalletBalance(amount);
    }
  }

  @override
  void dispose() {
    _walletSubscription?.cancel();
    super.dispose();
  }
}
