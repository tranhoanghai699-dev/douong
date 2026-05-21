import 'package:http/http.dart' as http;

void main() async {
  print('🔍 Kiểm tra kết nối API...\n');

  // Test URLs
  final urls = [
    'http://localhost:3000/api/health',
    'http://10.0.2.2:3000/api/health',
    'http://127.0.0.1:3000/api/health',
  ];

  for (var url in urls) {
    print('📍 Testing: $url');
    try {
      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 5));
      print('✅ Status: ${response.statusCode}');
      print('📦 Response: ${response.body}\n');
    } catch (e) {
      print('❌ Error: $e\n');
    }
  }

  // Test products endpoint
  print('\n📦 Testing Products API...');
  try {
    final response = await http
        .get(Uri.parse('http://10.0.2.2:3000/api/products'))
        .timeout(const Duration(seconds: 5));
    print('✅ Status: ${response.statusCode}');
    print('📦 Products loaded: ${response.body.length} bytes\n');
  } catch (e) {
    print('❌ Error: $e');
  }
}
