import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../services/firestore_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:async';

class TransactionProvider with ChangeNotifier {
  List<TransactionModel> _transactions = [];
  bool _isLoading = false;
  String? _error;
  FirestoreService? _firestoreService;
  StreamSubscription? _transactionsSubscription;
  String? _currentFriendId;

  List<TransactionModel> get transactions => _transactions;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void update(User? user) {
    if (user != null) {
      _firestoreService = FirestoreService(user.uid);
      if (_currentFriendId != null) {
        loadTransactionsForFriend(_currentFriendId!);
      }
    } else {
      _firestoreService = null;
      _transactions = [];
      _transactionsSubscription?.cancel();
      _isLoading = false;
      _error = null;
      notifyListeners();
    }
  }

  void loadTransactionsForFriend(String friendId) {
    _currentFriendId = friendId;
    _isLoading = true;
    _error = null;
    notifyListeners();

    _transactionsSubscription?.cancel();
    _transactionsSubscription = _firestoreService?.getTransactions(friendId).listen(
      (txList) {
        _transactions = txList;
        _isLoading = false;
        _error = null;
        notifyListeners();
      },
      onError: (e) {
        debugPrint('Error loading transactions: $e');
        _isLoading = false;
        _error = 'Could not load transactions.';
        notifyListeners();
      },
    );
  }

  Future<void> addTransaction(String friendId, TransactionModel transaction, double currentBalance, {bool deductFromWallet = false}) async {
    if (_firestoreService != null) {
      await _firestoreService!.addTransaction(friendId, transaction, currentBalance, deductFromWallet: deductFromWallet);
    }
  }

  Future<void> deleteTransaction(String friendId, TransactionModel transaction, double currentBalance) async {
    if (_firestoreService != null) {
      await _firestoreService!.deleteTransaction(friendId, transaction, currentBalance);
    }
  }

  Future<void> updateTransaction(String friendId, TransactionModel oldTx, TransactionModel newTx, double currentBalance) async {
    if (_firestoreService != null) {
      await _firestoreService!.updateTransaction(friendId, oldTx, newTx, currentBalance);
    }
  }

  @override
  void dispose() {
    _transactionsSubscription?.cancel();
    super.dispose();
  }
}
