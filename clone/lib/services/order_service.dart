import 'api_client.dart';

class OrderItem {
  final String id;
  final String orderId;
  final String? productId;
  final String name;
  final double price;
  final int quantity;
  final String? size;
  final String? ice;

  OrderItem({
    required this.id,
    required this.orderId,
    this.productId,
    required this.name,
    required this.price,
    required this.quantity,
    this.size,
    this.ice,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id'],
      orderId: json['order_id'],
      productId: json['product_id'],
      name: json['name'],
      price: (json['price'] as num).toDouble(),
      quantity: json['quantity'],
      size: json['size'],
      ice: json['ice'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_id': orderId,
      'product_id': productId,
      'name': name,
      'price': price,
      'quantity': quantity,
      'size': size,
      'ice': ice,
    };
  }
}

class Order {
  final String id;
  final String userPhone;
  final String? storeId;
  final String? addressId;
  final double totalPrice;
  final String status;
  final String? notes;
  final DateTime? orderDate;
  final List<OrderItem>? items;

  Order({
    required this.id,
    required this.userPhone,
    this.storeId,
    this.addressId,
    required this.totalPrice,
    required this.status,
    this.notes,
    this.orderDate,
    this.items,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'],
      userPhone: json['user_phone'],
      storeId: json['store_id'],
      addressId: json['address_id'],
      totalPrice: (json['total_price'] as num).toDouble(),
      status: json['status'],
      notes: json['notes'],
      orderDate: json['order_date'] != null
          ? DateTime.parse(json['order_date'])
          : null,
      items: (json['items'] as List?)
          ?.map((e) => OrderItem.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_phone': userPhone,
      'store_id': storeId,
      'address_id': addressId,
      'total_price': totalPrice,
      'status': status,
      'notes': notes,
      'items': items?.map((e) => e.toJson()).toList(),
    };
  }
}

class OrderService {
  // Get all orders for a user
  static Future<List<Order>> getUserOrders(String phone) async {
    try {
      final response = await ApiClient.get('/orders/user/$phone');
      List<Order> orders = [];
      for (var order in response) {
        orders.add(Order.fromJson(order));
      }
      return orders;
    } catch (e) {
      throw Exception('Failed to fetch user orders: $e');
    }
  }

  // Get order by ID
  static Future<Order> getOrderById(String orderId) async {
    try {
      final response = await ApiClient.get('/orders/$orderId');
      return Order.fromJson(response);
    } catch (e) {
      throw Exception('Failed to fetch order: $e');
    }
  }

  // Create order
  static Future<String> createOrder(Order order) async {
    try {
      final response = await ApiClient.post('/orders', order.toJson());
      return response['id'];
    } catch (e) {
      throw Exception('Failed to create order: $e');
    }
  }

  // Update order status
  static Future<Order> updateOrderStatus(String orderId, String status) async {
    try {
      final response = await ApiClient.put('/orders/$orderId', {
        'status': status,
      });
      return Order.fromJson(response);
    } catch (e) {
      throw Exception('Failed to update order status: $e');
    }
  }
}
