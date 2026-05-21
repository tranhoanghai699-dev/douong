import 'api_client.dart';

class User {
  final String phone;
  final String name;
  final String? dob;
  final String? gender;
  final String? avatarUrl;
  final String role;

  User({
    required this.phone,
    required this.name,
    this.dob,
    this.gender,
    this.avatarUrl,
    this.role = 'customer',
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      phone: json['phone'],
      name: json['name'],
      dob: json['dob'],
      gender: json['gender'],
      avatarUrl: json['avatar_url'],
      role: json['role'] ?? 'customer',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'phone': phone,
      'name': name,
      'dob': dob,
      'gender': gender,
      'avatar_url': avatarUrl,
      'role': role,
    };
  }
}

class UserService {
  // Get user by phone
  static Future<User> getUserByPhone(String phone) async {
    try {
      final response = await ApiClient.get('/users/$phone');
      return User.fromJson(response);
    } catch (e) {
      throw Exception('Failed to fetch user: $e');
    }
  }

  // Create or update user
  static Future<User> createOrUpdateUser(User user) async {
    try {
      final response = await ApiClient.post('/users', user.toJson());
      return User.fromJson(response);
    } catch (e) {
      throw Exception('Failed to create/update user: $e');
    }
  }

  // Update user profile
  static Future<User> updateUserProfile(
    String phone, {
    required String name,
    String? dob,
    String? gender,
    String? avatarUrl,
  }) async {
    try {
      final body = {
        'name': name,
        'dob': dob,
        'gender': gender,
        'avatar_url': avatarUrl,
      };
      final response = await ApiClient.put('/users/$phone', body);
      return User.fromJson(response);
    } catch (e) {
      throw Exception('Failed to update user profile: $e');
    }
  }
}
