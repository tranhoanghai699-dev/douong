class UserModel {
  String name;
  String phone;
  String dob; // Ngày sinh DD/MM/YYYY
  String gender;
  double balance; // Số dư ví điện tử

  UserModel({
    required this.name,
    required this.phone,
    required this.dob,
    required this.gender,
    this.balance = 0.0,
  });
}

class VoucherModel {
  final String id;
  final String code;
  final double discountAmount;
  final double minOrderValue;
  final DateTime expiryDate;
  final bool isUsed;

  VoucherModel({
    required this.id,
    required this.code,
    required this.discountAmount,
    required this.minOrderValue,
    required this.expiryDate,
    this.isUsed = false,
  });
}

class AddressModel {
  final String id;
  String name;
  String phone;
  String street;
  String ward;
  String district;
  String city;
  bool isDefault;

  AddressModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.street,
    required this.ward,
    required this.district,
    required this.city,
    this.isDefault = false,
  });
}

class OrderItemModel {
  final String id;
  final String name;
  final double price;
  final int quantity;
  final String size;
  final String ice;

  OrderItemModel({
    required this.id,
    required this.name,
    required this.price,
    required this.quantity,
    required this.size,
    required this.ice,
  });

  double getTotalPrice() => price * quantity;
}

class OrderModel {
  final String id;
  final List<OrderItemModel> items;
  final double totalPrice;
  String status; // pending, confirmed, preparing, shipped, delivered, cancelled
  final DateTime orderDate;
  final AddressModel address;
  String? notes;

  OrderModel({
    required this.id,
    required this.items,
    required this.totalPrice,
    required this.status,
    required this.orderDate,
    required this.address,
    this.notes,
  });
}

class TransactionModel {
  final String id;
  final String userId;
  final double amount;
  final String type; // deposit, payment, refund
  final String status; // pending, completed, failed
  final DateTime createdAt;
  final String? description;
  final String? paymentMethod; // credit_card, debit_card, banking, wallet

  TransactionModel({
    required this.id,
    required this.userId,
    required this.amount,
    required this.type,
    required this.status,
    required this.createdAt,
    this.description,
    this.paymentMethod,
  });
}
