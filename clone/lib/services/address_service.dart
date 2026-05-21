import 'api_client.dart';

class Address {
  final String id;
  final String userPhone;
  final String name;
  final String phone;
  final String street;
  final String ward;
  final String district;
  final String city;
  final bool isDefault;

  Address({
    required this.id,
    required this.userPhone,
    required this.name,
    required this.phone,
    required this.street,
    required this.ward,
    required this.district,
    required this.city,
    required this.isDefault,
  });

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      id: json['id'],
      userPhone: json['user_phone'],
      name: json['name'],
      phone: json['phone'],
      street: json['street'],
      ward: json['ward'],
      district: json['district'],
      city: json['city'],
      isDefault: json['is_default'] == 1 || json['is_default'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_phone': userPhone,
      'name': name,
      'phone': phone,
      'street': street,
      'ward': ward,
      'district': district,
      'city': city,
      'is_default': isDefault,
    };
  }
}

class AddressService {
  // Get all addresses for a user
  static Future<List<Address>> getUserAddresses(String phone) async {
    try {
      final response = await ApiClient.get('/addresses/user/$phone');
      List<Address> addresses = [];
      for (var address in response) {
        addresses.add(Address.fromJson(address));
      }
      return addresses;
    } catch (e) {
      throw Exception('Failed to fetch user addresses: $e');
    }
  }

  // Get address by ID
  static Future<Address> getAddressById(String addressId) async {
    try {
      final response = await ApiClient.get('/addresses/$addressId');
      return Address.fromJson(response);
    } catch (e) {
      throw Exception('Failed to fetch address: $e');
    }
  }

  // Create address
  static Future<String> createAddress(Address address) async {
    try {
      final response = await ApiClient.post('/addresses', address.toJson());
      return response['id'];
    } catch (e) {
      throw Exception('Failed to create address: $e');
    }
  }

  // Update address
  static Future<Address> updateAddress(Address address) async {
    try {
      final response = await ApiClient.put(
        '/addresses/${address.id}',
        address.toJson(),
      );
      return Address.fromJson(response);
    } catch (e) {
      throw Exception('Failed to update address: $e');
    }
  }

  // Delete address
  static Future<void> deleteAddress(String addressId) async {
    try {
      await ApiClient.delete('/addresses/$addressId');
    } catch (e) {
      throw Exception('Failed to delete address: $e');
    }
  }
}
