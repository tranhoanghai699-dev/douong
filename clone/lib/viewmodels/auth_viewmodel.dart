import 'dart:io';
import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/firebase_service.dart';
import '../services/payment_service.dart';

class AuthViewModel extends ChangeNotifier {
  UserModel? _currentUser;
  bool _isLoggedIn = false;
  List<VoucherModel> _vouchers = [];
  List<AddressModel> _addresses = [];
  List<OrderModel> _orders = [];
  List<TransactionModel> _transactions = [];
  PaymentService? _paymentService;

  UserModel? get currentUser => _currentUser;
  bool get isLoggedIn => _isLoggedIn;
  List<VoucherModel> get vouchers => _vouchers;
  List<AddressModel> get addresses => _addresses;
  List<OrderModel> get orders => _orders;
  List<TransactionModel> get transactions => _transactions;
  double get balance => _currentUser?.balance ?? 0.0;
  AddressModel? get defaultAddress {
    if (_addresses.isEmpty) return null;
    return _addresses.firstWhere(
      (a) => a.isDefault,
      orElse: () => _addresses.first,
    );
  }

  AuthViewModel() {
    // Không khởi tạo PaymentService ở đây để tránh Firebase error trên web
  }

  PaymentService get _getPaymentService {
    _paymentService ??= PaymentService();
    return _paymentService!;
  }

  void login(String phone) {
    _currentUser = UserModel(
      name: 'Trần Dev',
      phone: phone,
      dob: '01/12/2000',
      gender: 'Nam',
      balance: 150000, // Mock balance
    );
    _isLoggedIn = true;
    _loadMockData();
    notifyListeners();
  }

  void _loadMockData() {
    // Mock vouchers
    _vouchers = [
      VoucherModel(
        id: '1',
        code: 'SUMMER50',
        discountAmount: 50000,
        minOrderValue: 100000,
        expiryDate: DateTime.now().add(const Duration(days: 30)),
        isUsed: false,
      ),
      VoucherModel(
        id: '2',
        code: 'WELCOME20',
        discountAmount: 20000,
        minOrderValue: 50000,
        expiryDate: DateTime.now().add(const Duration(days: 15)),
        isUsed: true,
      ),
      VoucherModel(
        id: '3',
        code: 'FREESHIP',
        discountAmount: 30000,
        minOrderValue: 80000,
        expiryDate: DateTime.now().add(const Duration(days: 45)),
        isUsed: false,
      ),
    ];

    // Mock addresses
    _addresses = [
      AddressModel(
        id: '1',
        name: 'Nhà riêng',
        phone: _currentUser!.phone,
        street: '123 Đường Nguyễn Huệ',
        ward: 'Phường Bến Thành',
        district: 'Quận 1',
        city: 'Thành phố Hồ Chí Minh',
        isDefault: true,
      ),
      AddressModel(
        id: '2',
        name: 'Văn phòng',
        phone: _currentUser!.phone,
        street: '456 Đường Lê Lợi',
        ward: 'Phường Bến Thành',
        district: 'Quận 1',
        city: 'Thành phố Hồ Chí Minh',
        isDefault: false,
      ),
    ];

    // Mock orders
    _orders = [
      OrderModel(
        id: 'ORD001',
        items: [
          OrderItemModel(
            id: '1',
            name: 'Trà dâu tây bavia',
            price: 29000,
            quantity: 2,
            size: 'Tiêu chuẩn',
            ice: 'Đủ',
          ),
          OrderItemModel(
            id: '2',
            name: 'Cà phê muối Đắk Lắk',
            price: 22000,
            quantity: 1,
            size: 'Lớn',
            ice: 'Ít',
          ),
        ],
        totalPrice: 80000,
        status: 'delivered',
        orderDate: DateTime.now().subtract(const Duration(days: 5)),
        address: _addresses[0],
      ),
      OrderModel(
        id: 'ORD002',
        items: [
          OrderItemModel(
            id: '3',
            name: 'Sữa chua dâu béo',
            price: 25000,
            quantity: 3,
            size: 'Tiêu chuẩn',
            ice: 'Không',
          ),
        ],
        totalPrice: 75000,
        status: 'preparing',
        orderDate: DateTime.now().subtract(const Duration(hours: 2)),
        address: _addresses[0],
      ),
      OrderModel(
        id: 'ORD003',
        items: [
          OrderItemModel(
            id: '4',
            name: 'Trà hoa quả nhiệt đới',
            price: 18000,
            quantity: 2,
            size: 'Lớn',
            ice: 'Đủ',
          ),
        ],
        totalPrice: 36000,
        status: 'cancelled',
        orderDate: DateTime.now().subtract(const Duration(days: 10)),
        address: _addresses[1],
      ),
    ];

    // Mock transactions
    _transactions = [
      TransactionModel(
        id: 'TXN001',
        userId: _currentUser!.phone,
        amount: 100000,
        type: 'deposit',
        status: 'completed',
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
        description: 'Nạp tiền vào ví',
        paymentMethod: 'credit_card',
      ),
      TransactionModel(
        id: 'TXN002',
        userId: _currentUser!.phone,
        amount: 50000,
        type: 'payment',
        status: 'completed',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        description: 'Thanh toán đơn hàng ORD001',
        paymentMethod: 'wallet',
      ),
    ];
  }

  void register(String name, String phone, String dob, String gender) {
    _currentUser = UserModel(
      name: name,
      phone: phone,
      dob: dob,
      gender: gender,
    );
    _isLoggedIn = true;
    _loadMockData();
    notifyListeners();
  }

  void updateProfile(String name, String dob) {
    if (_currentUser != null) {
      _currentUser!.name = name;
      _currentUser!.dob = dob;
      notifyListeners();
    }
  }

  void addAddress(AddressModel address) {
    _addresses.add(address);
    notifyListeners();
  }

  void updateAddress(AddressModel address) {
    final index = _addresses.indexWhere((a) => a.id == address.id);
    if (index >= 0) {
      _addresses[index] = address;
      notifyListeners();
    }
  }

  void deleteAddress(String addressId) {
    _addresses.removeWhere((a) => a.id == addressId);
    notifyListeners();
  }

  void setDefaultAddress(String addressId) {
    for (var address in _addresses) {
      address.isDefault = address.id == addressId;
    }
    notifyListeners();
  }

  void cancelOrder(String orderId) {
    final orderIndex = _orders.indexWhere((o) => o.id == orderId);
    if (orderIndex >= 0 && _orders[orderIndex].status != 'delivered') {
      _orders[orderIndex].status = 'cancelled';
      notifyListeners();
    }
  }

  void logout() {
    _currentUser = null;
    _isLoggedIn = false;
    _vouchers.clear();
    _addresses.clear();
    _transactions.clear();
    notifyListeners();
  }

  // Cộng tiền vào ví
  Future<void> depositMoney(double amount, String paymentMethod) async {
    if (_currentUser == null) return;
    try {
      await _getPaymentService.depositMoney(
        userId: _currentUser!.phone,
        amount: amount,
        paymentMethod: paymentMethod,
      );
      _currentUser!.balance += amount;

      // Thêm vào lịch sử giao dịch
      _transactions.insert(
        0,
        TransactionModel(
          id: 'TXN${DateTime.now().millisecondsSinceEpoch}',
          userId: _currentUser!.phone,
          amount: amount,
          type: 'deposit',
          status: 'completed',
          createdAt: DateTime.now(),
          description: 'Nạp tiền vào ví',
          paymentMethod: paymentMethod,
        ),
      );

      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  // Thanh toán từ ví
  Future<void> paymentFromWallet(double amount, String orderId) async {
    if (_currentUser == null) return;
    if (_currentUser!.balance < amount) {
      throw Exception('Số dư không đủ');
    }
    try {
      await _getPaymentService.paymentFromWallet(
        userId: _currentUser!.phone,
        amount: amount,
        orderId: orderId,
      );
      _currentUser!.balance -= amount;

      _transactions.insert(
        0,
        TransactionModel(
          id: 'TXN${DateTime.now().millisecondsSinceEpoch}',
          userId: _currentUser!.phone,
          amount: amount,
          type: 'payment',
          status: 'completed',
          createdAt: DateTime.now(),
          description: 'Thanh toán đơn hàng $orderId',
          paymentMethod: 'wallet',
        ),
      );

      notifyListeners();
    } catch (e) {
      rethrow;
    }
    notifyListeners();
  }

  // Upload profile image to Firebase Storage and save metadata to Firestore
  Future<void> uploadProfileImage(File file) async {
    if (_currentUser == null) return;
    try {
      final svc = FirebaseService();
      final url = await svc.uploadUserImage(file, _currentUser!.phone);
      await svc.saveImageMetadata(
        _currentUser!.phone,
        url,
        description: 'Profile image',
      );
      notifyListeners();
    } catch (e) {
      // handle error or rethrow
      rethrow;
    }
  }
}
