import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user.dart';

class PaymentService {
  FirebaseFirestore? _firestore;

  FirebaseFirestore get _getFirestore {
    _firestore ??= FirebaseFirestore.instance;
    return _firestore!;
  }

  // Lấy lịch sử giao dịch của người dùng
  Stream<List<TransactionModel>> getUserTransactions(String userId) {
    try {
      return _getFirestore
          .collection('users')
          .doc(userId)
          .collection('transactions')
          .orderBy('createdAt', descending: true)
          .snapshots()
          .map((snapshot) {
            return snapshot.docs.map((doc) {
              final data = doc.data();
              return TransactionModel(
                id: doc.id,
                userId: userId,
                amount: (data['amount'] as num).toDouble(),
                type: data['type'] ?? '',
                status: data['status'] ?? 'pending',
                createdAt: (data['createdAt'] as Timestamp).toDate(),
                description: data['description'],
                paymentMethod: data['paymentMethod'],
              );
            }).toList();
          });
    } catch (e) {
      return Stream.value([]);
    }
  }

  // Nạp tiền vào ví (thực tế sẽ gọi API thanh toán bên thứ ba)
  Future<String> depositMoney({
    required String userId,
    required double amount,
    required String paymentMethod, // credit_card, debit_card, banking
  }) async {
    try {
      final transactionId = _getFirestore.collection('transactions').doc().id;

      // Ghi lại giao dịch
      await _getFirestore
          .collection('users')
          .doc(userId)
          .collection('transactions')
          .doc(transactionId)
          .set({
            'amount': amount,
            'type': 'deposit',
            'status': 'completed',
            'paymentMethod': paymentMethod,
            'createdAt': FieldValue.serverTimestamp(),
            'description': 'Nạp tiền vào ví',
          });

      // Cập nhật số dư người dùng
      await _getFirestore.collection('users').doc(userId).update({
        'balance': FieldValue.increment(amount),
      });

      return transactionId;
    } catch (e) {
      throw Exception('Nạp tiền thất bại: ${e.toString()}');
    }
  }

  // Thanh toán từ ví (sử dụng số dư)
  Future<String> paymentFromWallet({
    required String userId,
    required double amount,
    required String orderId,
  }) async {
    try {
      // Kiểm tra số dư
      final userDoc = await _getFirestore.collection('users').doc(userId).get();
      final currentBalance =
          (userDoc.data()?['balance'] as num?)?.toDouble() ?? 0;

      if (currentBalance < amount) {
        throw Exception('Số dư không đủ');
      }

      final transactionId = _getFirestore.collection('transactions').doc().id;

      // Ghi lại giao dịch
      await _getFirestore
          .collection('users')
          .doc(userId)
          .collection('transactions')
          .doc(transactionId)
          .set({
            'amount': amount,
            'type': 'payment',
            'status': 'completed',
            'paymentMethod': 'wallet',
            'orderId': orderId,
            'createdAt': FieldValue.serverTimestamp(),
            'description': 'Thanh toán đơn hàng $orderId',
          });

      // Trừ số dư người dùng
      await _getFirestore.collection('users').doc(userId).update({
        'balance': FieldValue.increment(-amount),
      });

      return transactionId;
    } catch (e) {
      throw Exception('Thanh toán thất bại: ${e.toString()}');
    }
  }

  // Hoàn tiền (refund)
  Future<String> refundToWallet({
    required String userId,
    required double amount,
    required String orderId,
  }) async {
    try {
      final transactionId = _getFirestore.collection('transactions').doc().id;

      await _getFirestore
          .collection('users')
          .doc(userId)
          .collection('transactions')
          .doc(transactionId)
          .set({
            'amount': amount,
            'type': 'refund',
            'status': 'completed',
            'paymentMethod': 'wallet',
            'orderId': orderId,
            'createdAt': FieldValue.serverTimestamp(),
            'description': 'Hoàn tiền đơn hàng $orderId',
          });

      await _getFirestore.collection('users').doc(userId).update({
        'balance': FieldValue.increment(amount),
      });

      return transactionId;
    } catch (e) {
      throw Exception('Hoàn tiền thất bại: ${e.toString()}');
    }
  }

  // Lấy số dư hiện tại
  Future<double> getBalance(String userId) async {
    try {
      final userDoc = await _getFirestore.collection('users').doc(userId).get();
      return (userDoc.data()?['balance'] as num?)?.toDouble() ?? 0;
    } catch (e) {
      return 0;
    }
  }
}
