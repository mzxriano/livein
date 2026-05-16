import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// =============================================
// MODEL CLASSES
// =============================================
class Transaction {
  final String id;
  final String senderId; // Renter
  final String senderName;
  final String receiverId; // Landlord
  final String receiverName;
  final String propertyId;
  final String propertyTitle;
  final double amount;
  final String type; // 'rent', 'deposit', 'utilities', 'maintenance'
  final String description;
  final String status; // 'pending', 'completed', 'failed'
  final DateTime createdAt;
  final DateTime? completedAt;

  Transaction({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.receiverId,
    required this.receiverName,
    required this.propertyId,
    required this.propertyTitle,
    required this.amount,
    required this.type,
    required this.description,
    required this.status,
    required this.createdAt,
    this.completedAt,
  });

  factory Transaction.fromMap(Map<String, dynamic> data, String docId) {
    return Transaction(
      id: docId,
      senderId: data['sender_id'] ?? '',
      senderName: data['sender_name'] ?? '',
      receiverId: data['receiver_id'] ?? '',
      receiverName: data['receiver_name'] ?? '',
      propertyId: data['property_id'] ?? '',
      propertyTitle: data['property_title'] ?? '',
      amount: (data['amount'] ?? 0).toDouble(),
      type: data['type'] ?? 'rent',
      description: data['description'] ?? '',
      status: data['status'] ?? 'pending',
      createdAt: (data['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      completedAt: (data['completed_at'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'sender_id': senderId,
      'sender_name': senderName,
      'receiver_id': receiverId,
      'receiver_name': receiverName,
      'property_id': propertyId,
      'property_title': propertyTitle,
      'amount': amount,
      'type': type,
      'description': description,
      'status': status,
      'created_at': Timestamp.fromDate(createdAt),
      'completed_at': completedAt != null ? Timestamp.fromDate(completedAt!) : null,
    };
  }
}

class Withdrawal {
  final String id;
  final String landlordId;
  final String method;
  final double amount;
  final String status; // 'pending', 'completed', 'failed'
  final DateTime createdAt;

  Withdrawal({
    required this.id,
    required this.landlordId,
    required this.method,
    required this.amount,
    required this.status,
    required this.createdAt,
  });

  factory Withdrawal.fromMap(Map<String, dynamic> data, String docId) {
    return Withdrawal(
      id: docId,
      landlordId: data['landlord_id'] ?? '',
      method: data['method'] ?? 'Unknown',
      amount: (data['amount'] ?? 0).toDouble(),
      status: data['status'] ?? 'pending',
      createdAt: (data['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}

class WalletBalance {
  final String userId;
  final double balance;
  final double totalReceived;
  final double totalSpent;
  final DateTime lastUpdated;

  WalletBalance({
    required this.userId,
    required this.balance,
    required this.totalReceived,
    required this.totalSpent,
    required this.lastUpdated,
  });

  factory WalletBalance.fromMap(Map<String, dynamic> data) {
    return WalletBalance(
      userId: data['user_id'] ?? '',
      balance: (data['balance'] ?? 0).toDouble(),
      totalReceived: (data['total_received'] ?? 0).toDouble(),
      totalSpent: (data['total_spent'] ?? 0).toDouble(),
      lastUpdated: (data['last_updated'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'balance': balance,
      'total_received': totalReceived,
      'total_spent': totalSpent,
      'last_updated': Timestamp.fromDate(lastUpdated),
    };
  }
}

// =============================================
// PAYMENT SERVICE
// =============================================
class PaymentService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // Process a payment from renter to landlord
  static Future<Map<String, dynamic>> processPayment({
    required String propertyId,
    required String propertyTitle,
    required String receiverId, // Landlord ID
    required String receiverName,
    required double amount,
    required String type, // 'rent', 'deposit', 'utilities', 'maintenance'
    required String description,
  }) async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        return {'success': false, 'message': 'User not authenticated'};
      }

      // Get sender (renter) info
      final senderDoc = await _firestore.collection('users').doc(currentUser.uid).get();
      final senderName = senderDoc.data()?['full_name'] ?? 'Unknown';

      // Simulate payment processing delay
      await Future.delayed(const Duration(seconds: 2));

      // Create transaction record
      final transactionRef = await _firestore.collection('transactions').add({
        'sender_id': currentUser.uid,
        'sender_name': senderName,
        'receiver_id': receiverId,
        'receiver_name': receiverName,
        'property_id': propertyId,
        'property_title': propertyTitle,
        'amount': amount,
        'type': type,
        'description': description,
        'status': 'completed',
        'created_at': FieldValue.serverTimestamp(),
        'completed_at': FieldValue.serverTimestamp(),
      });

      // Update sender wallet (deduct amount)
      await _updateWalletBalance(currentUser.uid, -amount, 0, amount);

      // Update receiver wallet (add amount)
      await _updateWalletBalance(receiverId, amount, amount, 0);

      // Create earning record for landlord
      await _firestore.collection('earnings').add({
        'landlord_id': receiverId,
        'transaction_id': transactionRef.id,
        'property_id': propertyId,
        'property_title': propertyTitle,
        'renter_id': currentUser.uid,
        'renter_name': senderName,
        'amount': amount,
        'type': type,
        'status': 'received',
        'created_at': FieldValue.serverTimestamp(),
      });

      return {
        'success': true,
        'transaction_id': transactionRef.id,
        'message': 'Payment successful',
        'amount': amount,
        'timestamp': DateTime.now(),
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Payment failed: ${e.toString()}',
      };
    }
  }

  static Future<Map<String, dynamic>> recordBookingPayment({
    required String senderId,
    required String senderName,
    required String receiverId,
    required String receiverName,
    required String propertyId,
    required String propertyTitle,
    required double amount,
    required String type,
    required String description,
  }) async {
    try {
      if (receiverId.isEmpty) {
        return {'success': false, 'message': 'Missing landlord receiver'};
      }

      final transactionRef = await _firestore.collection('transactions').add({
        'sender_id': senderId,
        'sender_name': senderName,
        'receiver_id': receiverId,
        'receiver_name': receiverName,
        'property_id': propertyId,
        'property_title': propertyTitle,
        'amount': amount,
        'type': type,
        'description': description,
        'status': 'completed',
        'created_at': FieldValue.serverTimestamp(),
        'completed_at': FieldValue.serverTimestamp(),
      });

      if (senderId.isNotEmpty) {
        await _updateWalletBalance(senderId, -amount, 0, amount);
      }
      await _updateWalletBalance(receiverId, amount, amount, 0);

      await _firestore.collection('earnings').add({
        'landlord_id': receiverId,
        'transaction_id': transactionRef.id,
        'property_id': propertyId,
        'property_title': propertyTitle,
        'renter_id': senderId,
        'renter_name': senderName,
        'amount': amount,
        'type': type,
        'status': 'received',
        'created_at': FieldValue.serverTimestamp(),
      });

      return {
        'success': true,
        'transaction_id': transactionRef.id,
        'message': 'Booking payment recorded',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Booking payment failed: ${e.toString()}',
      };
    }
  }

  // Update wallet balance for a user
  static Future<void> _updateWalletBalance(
    String userId,
    double balanceChange,
    double receivedAmount,
    double spentAmount,
  ) async {
    try {
      final walletRef = _firestore.collection('wallets').doc(userId);
      final walletDoc = await walletRef.get();

      if (walletDoc.exists) {
        final data = walletDoc.data()!;
        final newBalance = (data['balance'] as num).toDouble() + balanceChange;
        final newTotalReceived =
          (data['total_received'] as num).toDouble() + receivedAmount;
        final newTotalSpent =
          (data['total_spent'] as num).toDouble() + spentAmount;

        await walletRef.update({
          'balance': newBalance,
          'total_received': newTotalReceived,
          'total_spent': newTotalSpent,
          'last_updated': FieldValue.serverTimestamp(),
        });
      } else {
        // Create new wallet if doesn't exist
        await walletRef.set({
          'user_id': userId,
          'balance': balanceChange > 0 ? balanceChange : 0,
          'total_received': receivedAmount,
          'total_spent': spentAmount,
          'last_updated': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      print('Error updating wallet: $e');
    }
  }

  // Get user's wallet balance
  static Future<WalletBalance?> getWalletBalance(String userId) async {
    try {
      final doc = await _firestore.collection('wallets').doc(userId).get();
      if (doc.exists) {
        return WalletBalance.fromMap(doc.data()!);
      }
      // Return default wallet if not found
      return WalletBalance(
        userId: userId,
        balance: 0,
        totalReceived: 0,
        totalSpent: 0,
        lastUpdated: DateTime.now(),
      );
    } catch (e) {
      print('Error fetching wallet balance: $e');
      return null;
    }
  }

  // Get transaction history for current user
  static Future<List<Transaction>> getTransactionHistory({
    String? userId,
    int limit = 20,
  }) async {
    try {
      final currentUser = _auth.currentUser;
      final uid = userId ?? currentUser?.uid;

      if (uid == null) return [];

      final snapshot = await _firestore
          .collection('transactions')
          .where('sender_id', isEqualTo: uid)
          .orderBy('created_at', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs
          .map((doc) => Transaction.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      print('Error fetching transaction history: $e');
      return [];
    }
  }

  // Get earnings for landlord
  static Future<List<Transaction>> getLandlordEarnings({
    String? landlordId,
    int limit = 20,
  }) async {
    try {
      final currentUser = _auth.currentUser;
      final uid = landlordId ?? currentUser?.uid;

      if (uid == null) return [];

      // Get all transactions where this user is the receiver
      final snapshot = await _firestore
          .collection('transactions')
          .where('receiver_id', isEqualTo: uid)
          .orderBy('created_at', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs
          .map((doc) => Transaction.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      print('Error fetching landlord earnings: $e');
      return [];
    }
  }

  static Future<List<Withdrawal>> getLandlordWithdrawals({
    String? landlordId,
    int limit = 20,
  }) async {
    try {
      final currentUser = _auth.currentUser;
      final uid = landlordId ?? currentUser?.uid;

      if (uid == null) return [];

      final snapshot = await _firestore
          .collection('withdrawals')
          .where('landlord_id', isEqualTo: uid)
          .orderBy('created_at', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs
          .map((doc) => Withdrawal.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      print('Error fetching landlord withdrawals: $e');
      return [];
    }
  }

  // Get total earnings summary
  static Future<Map<String, dynamic>> getEarningsSummary(String landlordId) async {
    try {
      final earnings = await getLandlordEarnings(landlordId: landlordId, limit: 1000);
      final withdrawals =
          await getLandlordWithdrawals(landlordId: landlordId, limit: 1000);

      double totalEarnings = 0;
      double rentEarnings = 0;
      double depositEarnings = 0;
      double utilitiesEarnings = 0;
      double maintenanceEarnings = 0;
      double otherEarnings = 0;

      for (final transaction in earnings) {
        totalEarnings += transaction.amount;
        if (transaction.type == 'rent') {
          rentEarnings += transaction.amount;
        } else if (transaction.type == 'deposit') {
          depositEarnings += transaction.amount;
        } else if (transaction.type == 'utilities') {
          utilitiesEarnings += transaction.amount;
        } else if (transaction.type == 'maintenance') {
          maintenanceEarnings += transaction.amount;
        } else {
          otherEarnings += transaction.amount;
        }
      }

      double totalWithdrawn = 0;
      for (final withdrawal in withdrawals) {
        totalWithdrawn += withdrawal.amount;
      }

      final wallet = await getWalletBalance(landlordId);
      final netRevenue = totalEarnings - totalWithdrawn;

      return {
        'total_earnings': totalEarnings,
        'rent_earnings': rentEarnings,
        'deposit_earnings': depositEarnings,
        'utilities_earnings': utilitiesEarnings,
        'maintenance_earnings': maintenanceEarnings,
        'other_earnings': otherEarnings,
        'available_balance': wallet?.balance ?? 0,
        'total_withdrawn': totalWithdrawn,
        'net_revenue': netRevenue,
        'transaction_count': earnings.length,
      };
    } catch (e) {
      print('Error calculating earnings summary: $e');
      return {
        'total_earnings': 0,
        'rent_earnings': 0,
        'deposit_earnings': 0,
        'utilities_earnings': 0,
        'maintenance_earnings': 0,
        'other_earnings': 0,
        'available_balance': 0,
        'total_withdrawn': 0,
        'net_revenue': 0,
        'transaction_count': 0,
      };
    }
  }

  static Future<Map<String, dynamic>> requestWithdrawal({
    required String landlordId,
    required String method,
    required double amount,
  }) async {
    try {
      final wallet = await getWalletBalance(landlordId);
      final currentBalance = wallet?.balance ?? 0;

      if (amount <= 0) {
        return {'success': false, 'message': 'Enter a valid amount'};
      }

      if (amount > currentBalance) {
        return {'success': false, 'message': 'Insufficient balance'};
      }

      final withdrawalRef = await _firestore.collection('withdrawals').add({
        'landlord_id': landlordId,
        'method': method,
        'amount': amount,
        'status': 'completed',
        'created_at': FieldValue.serverTimestamp(),
      });

      await _updateWalletBalance(landlordId, -amount, 0, amount);

      return {
        'success': true,
        'withdrawal_id': withdrawalRef.id,
        'message': 'Withdrawal completed',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Withdrawal failed: ${e.toString()}',
      };
    }
  }

  // Initialize wallet for new user
  static Future<void> initializeUserWallet(String userId, {double initialBalance = 0}) async {
    try {
      await _firestore.collection('wallets').doc(userId).set({
        'user_id': userId,
        'balance': initialBalance,
        'total_received': 0,
        'total_spent': 0,
        'last_updated': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error initializing wallet: $e');
    }
  }
}
