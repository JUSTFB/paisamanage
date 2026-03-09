import 'package:flutter/material.dart';
import '../models/friend_model.dart';
import '../services/firestore_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:async';

class FriendProvider with ChangeNotifier {
  List<FriendModel> _friends = [];
  bool _isLoading = false;
  String? _error;
  FirestoreService? _firestoreService;
  StreamSubscription? _friendsSubscription;

  List<FriendModel> get friends => _friends;
  bool get isLoading => _isLoading;
  String? get error => _error;

  double get overallGiven => _friends.fold(0, (sum, item) => sum + item.totalGiven);
  double get overallReturned => _friends.fold(0, (sum, item) => sum + item.totalReturned);
  double get overallBalance => _friends.fold(0, (sum, item) => sum + item.balance);

  void update(User? user) {
    if (user != null) {
      _firestoreService = FirestoreService(user.uid);
      _loadFriends();
    } else {
      _firestoreService = null;
      _friends = [];
      _friendsSubscription?.cancel();
      _isLoading = false;
      _error = null;
      notifyListeners();
    }
  }

  void _loadFriends() {
    _isLoading = true;
    _error = null;
    notifyListeners();

    _friendsSubscription?.cancel();
    _friendsSubscription = _firestoreService?.getFriends().listen(
      (friendsList) {
        _friends = friendsList;
        _isLoading = false;
        _error = null;
        notifyListeners();
      },
      onError: (e) {
        debugPrint('Error loading friends: $e');
        _isLoading = false;
        _error = 'Could not load data. Check your internet connection.';
        notifyListeners();
      },
    );
  }

  void retry() {
    if (_firestoreService != null) {
      _loadFriends();
    }
  }

  Future<void> addFriend(FriendModel friend) async {
    if (_firestoreService != null) {
      await _firestoreService!.addFriend(friend);
    }
  }

  Future<void> deleteFriend(String friendId) async {
    if (_firestoreService != null) {
      await _firestoreService!.deleteFriend(friendId);
    }
  }

  @override
  void dispose() {
    _friendsSubscription?.cancel();
    super.dispose();
  }
}
