import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import '../models/friend_model.dart';
import '../models/transaction_model.dart';

class FirestoreService {
  final FirebaseDatabase _db = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: 'https://cashflow-dec31-default-rtdb.asia-southeast1.firebasedatabase.app',
  );
  final String userId;

  FirestoreService(this.userId);

  DatabaseReference get _friendsRef => 
      _db.ref().child('users').child(userId).child('friends');

  DatabaseReference _transactionsRef(String friendId) => 
      _friendsRef.child(friendId).child('transactions');

  Stream<double> getWalletBalance() {
    return _db.ref().child('users').child(userId).child('walletBalance').onValue.map((event) {
      if (event.snapshot.value == null) return 0.0;
      return (event.snapshot.value as num).toDouble();
    });
  }

  Future<void> updateWalletBalance(double amountToAdd) async {
    final ref = _db.ref().child('users').child(userId).child('walletBalance');
    await ref.set(ServerValue.increment(amountToAdd));
  }

  Stream<List<FriendModel>> getFriends() {
    return _friendsRef.onValue.map((event) {
      if (event.snapshot.value == null) return [];
      
      final Map<dynamic, dynamic> data = event.snapshot.value as Map<dynamic, dynamic>;
      final List<FriendModel> friends = data.entries.map((e) {
        final Map<String, dynamic> map = Map<String, dynamic>.from(e.value as Map);
        return FriendModel.fromMap(map, e.key as String);
      }).toList();
      
      // Sort by descending created date
      friends.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return friends;
    });
  }

  Future<void> addFriend(FriendModel friend) async {
    await _friendsRef.child(friend.id).set(friend.toMap());
  }

  Future<void> deleteFriend(String friendId) async {
    await _friendsRef.child(friendId).remove();
  }

  Stream<List<TransactionModel>> getTransactions(String friendId) {
    return _transactionsRef(friendId).onValue.map((event) {
      if (event.snapshot.value == null) return [];
      
      final Map<dynamic, dynamic> data = event.snapshot.value as Map<dynamic, dynamic>;
      final List<TransactionModel> transactions = data.entries.map((e) {
        final Map<String, dynamic> map = Map<String, dynamic>.from(e.value as Map);
        return TransactionModel.fromMap(map, e.key as String);
      }).toList();
      
      // Sort by descending date
      transactions.sort((a, b) => b.date.compareTo(a.date));
      return transactions;
    });
  }

  Future<void> addTransaction(String friendId, TransactionModel transaction, double currentBalance, {bool deductFromWallet = false}) async {
    final isGiven = transaction.type == TransactionType.given;
    
    // In Realtime Database, we can update multiple paths simultaneously
    final Map<String, dynamic> updates = {};
    
    updates['users/$userId/friends/$friendId/transactions/${transaction.id}'] = transaction.toMap();
    
    // To increment values, we use ServerValue.increment
    updates['users/$userId/friends/$friendId/totalGiven'] = ServerValue.increment(isGiven ? transaction.amount : 0.0);
    updates['users/$userId/friends/$friendId/totalReturned'] = ServerValue.increment(!isGiven ? transaction.amount : 0.0);
    
    final finalBalance = currentBalance + (isGiven ? transaction.amount : -transaction.amount);
    updates['users/$userId/friends/$friendId/balance'] = finalBalance;

    if (isGiven) {
      // Use the transaction's specific due date, otherwise default to 5 days
      final expectedDate = transaction.dueDate ?? transaction.date.add(const Duration(days: 5));
      updates['users/$userId/friends/$friendId/expectedReturnDate'] = expectedDate.toIso8601String();
    } else if (finalBalance <= 0) {
      // Clear flag when debt is settled
      updates['users/$userId/friends/$friendId/expectedReturnDate'] = null;
    }

    if (deductFromWallet) {
      if (isGiven) {
        updates['users/$userId/walletBalance'] = ServerValue.increment(-transaction.amount);
      } else {
        updates['users/$userId/walletBalance'] = ServerValue.increment(transaction.amount);
      }
    }

    await _db.ref().update(updates);
  }

  Future<void> deleteTransaction(String friendId, TransactionModel transaction, double currentBalance) async {
    final isGiven = transaction.type == TransactionType.given;
    final Map<String, dynamic> updates = {};
    
    // Remove the transaction
    updates['users/$userId/friends/$friendId/transactions/${transaction.id}'] = null;
    
    // Revert the given/returned totals
    updates['users/$userId/friends/$friendId/totalGiven'] = ServerValue.increment(isGiven ? -transaction.amount : 0.0);
    updates['users/$userId/friends/$friendId/totalReturned'] = ServerValue.increment(!isGiven ? -transaction.amount : 0.0);
    
    // Revert balance
    final finalBalance = currentBalance - (isGiven ? transaction.amount : -transaction.amount);
    updates['users/$userId/friends/$friendId/balance'] = finalBalance;

    if (finalBalance <= 0) {
      updates['users/$userId/friends/$friendId/expectedReturnDate'] = null;
    }

    await _db.ref().update(updates);
  }

  Future<void> updateTransaction(String friendId, TransactionModel oldTx, TransactionModel newTx, double currentBalance) async {
    final Map<String, dynamic> updates = {};
    
    // Update the transaction data
    updates['users/$userId/friends/$friendId/transactions/${newTx.id}'] = newTx.toMap();
    
    // Calculate differences
    final oldIsGiven = oldTx.type == TransactionType.given;
    final newIsGiven = newTx.type == TransactionType.given;

    double givenDifference = 0;
    double returnedDifference = 0;
    double balanceDifference = 0;

    // Remove old impact
    if (oldIsGiven) {
      givenDifference -= oldTx.amount;
      balanceDifference -= oldTx.amount;
    } else {
      returnedDifference -= oldTx.amount;
      balanceDifference += oldTx.amount; // reversing the -amount impact
    }

    // Add new impact
    if (newIsGiven) {
      givenDifference += newTx.amount;
      balanceDifference += newTx.amount;
    } else {
      returnedDifference += newTx.amount;
      balanceDifference -= newTx.amount;
    }

    updates['users/$userId/friends/$friendId/totalGiven'] = ServerValue.increment(givenDifference);
    updates['users/$userId/friends/$friendId/totalReturned'] = ServerValue.increment(returnedDifference);
    
    final finalBalance = currentBalance + balanceDifference;
    updates['users/$userId/friends/$friendId/balance'] = finalBalance;

    if (newIsGiven) {
      final expectedDate = newTx.dueDate ?? newTx.date.add(const Duration(days: 5));
      updates['users/$userId/friends/$friendId/expectedReturnDate'] = expectedDate.toIso8601String();
    } else if (finalBalance <= 0) {
      updates['users/$userId/friends/$friendId/expectedReturnDate'] = null;
    }

    await _db.ref().update(updates);
  }
}
