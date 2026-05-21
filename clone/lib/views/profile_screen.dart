import 'dart:io';
import 'dart:ui'; // Thêm để dùng ImageFilter làm mờ

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../services/firebase_service.dart';
import 'login_screen.dart';
import 'voucher_screen.dart';
import 'address_screen.dart';
import 'order_history_screen.dart';
import 'deposit_screen.dart';
import 'transaction_history_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ImagePicker _picker = ImagePicker();
  FirebaseService? _svc;
  bool _isUploading = false;

  @override
  Widget build(BuildContext context) {
    final authVM = Provider.of<AuthViewModel>(context);

    // Nếu chưa đăng nhập thì hiển thị màn hình nhắc nhở
    if (!authVM.isLoggedIn) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Hồ sơ'),
          backgroundColor: Colors.white,
          elevation: 0.5,
        ),
        body: Stack(
          children: [
            Positioned.fill(
              child: Image.network(
                'https://images.pexels.com/photos/5877416/pexels-photo-5877416.jpeg?auto=compress&cs=tinysrgb&w=1200',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFFEF9A9A), Color(0xFFFFF59D)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  );
                },
              ),
            ),
            Positioned.fill(
              child: Container(color: Colors.black.withValues(alpha: 0.25)),
            ),
            Center(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 24),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      '👤 Bạn chưa đăng nhập',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF333333),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Đăng nhập để quản lý tài khoản, xem đơn hàng và nhận ưu đãi.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 15, color: Colors.grey[700]),
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF91513B),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const LoginScreen(),
                          ),
                        ),
                        child: const Text(
                          'Đăng nhập ngay',
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Column(
        children: [
          // SỬA TẠI ĐÂY: Header Profile tích hợp ảnh nền đồ uống làm mờ
          SizedBox(
            width: double.infinity,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(25),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Lớp 1: Ảnh nền đồ uống (Thay URL ảnh thật của quán ông vào đây)
                  Positioned.fill(
                    child: Image.network(
                      'https://images.unsplash.com/photo-1541167760496-1628856ab772?q=80&w=1000',
                      fit: BoxFit.cover,
                    ),
                  ),

                  // Lớp 2: Bộ lọc làm mờ + Phủ màu tối overlay giúp text luôn nổi bật
                  Positioned.fill(
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
                      child: Container(color: Colors.black.withValues(alpha: 0.45)),
                    ),
                  ),

                  // Lớp 3: Giữ nguyên 100% UI layout và logic avatar/text cũ của ông
                  Padding(
                    padding: const EdgeInsets.only(top: 60, bottom: 30),
                    child: Column(
                      children: [
                        GestureDetector(
                          onTap: () async {
                            // pick image and upload
                            final XFile? picked = await _picker.pickImage(
                              source: ImageSource.gallery,
                              imageQuality: 80,
                            );
                            if (picked == null) return;
                            setState(() => _isUploading = true);
                            try {
                              await authVM.uploadProfileImage(
                                File(picked.path),
                              );
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Upload thất bại'),
                                ),
                              );
                            } finally {
                              setState(() => _isUploading = false);
                            }
                          },
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              CircleAvatar(
                                radius: 40,
                                backgroundColor: Colors.white,
                                child: Builder(
                                  builder: (context) {
                                    // Tránh crash khi Firebase chưa cấu hình cho web: fallback Stream.empty()
                                    Stream<dynamic> imageStream =
                                        Stream.empty();
                                    try {
                                      // Tạo FirebaseService khi cần, tránh khởi tạo sẵn trên web
                                      _svc ??= FirebaseService();
                                      imageStream = _svc!.userImagesStream(
                                        authVM.currentUser!.phone,
                                      );
                                    } catch (e) {
                                      debugPrint('userImagesStream error: $e');
                                      imageStream = Stream.empty();
                                    }

                                    return StreamBuilder<dynamic>(
                                      stream: imageStream,
                                      builder: (context, snapshot) {
                                        try {
                                          if (snapshot.hasData &&
                                              // snapshot may not be a QuerySnapshot on web fallback
                                              snapshot.data!.docs != null &&
                                              snapshot.data!.docs.isNotEmpty) {
                                            final doc =
                                                snapshot.data!.docs.first;
                                            final url = doc['url'] as String?;
                                            if (url != null && url.isNotEmpty) {
                                              return CircleAvatar(
                                                radius: 38,
                                                backgroundImage: NetworkImage(
                                                  url,
                                                ),
                                              );
                                            }
                                          }
                                        } catch (e) {
                                          // ignore parsing errors from unexpected snapshot types
                                          debugPrint(
                                            'StreamBuilder snapshot parse error: $e',
                                          );
                                        }

                                        return Text(
                                          authVM.currentUser!.name.isNotEmpty
                                              ? authVM.currentUser!.name[0]
                                                    .toUpperCase()
                                              : 'U',
                                          style: const TextStyle(
                                            fontSize: 32,
                                            color: Color(0xFF91513B),
                                            fontWeight: FontWeight.bold,
                                          ),
                                        );
                                      },
                                    );
                                  },
                                ),
                              ),
                              if (_isUploading)
                                const CircularProgressIndicator(),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          authVM.currentUser!.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '🇻🇳 +84 ${authVM.currentUser!.phone}',
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Danh sách tùy chọn điều hướng (Giữ nguyên hoàn toàn)
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // Ví điện tử - Số dư
                _buildWalletCard(context, authVM),
                const SizedBox(height: 20),

                _buildMenuItem(
                  'Địa chỉ giao hàng',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AddressScreen()),
                  ),
                ),
                _buildMenuItem(
                  'Voucher của tôi',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const VoucherScreen()),
                  ),
                ),
                _buildMenuItem(
                  'Lịch sử đặt hàng',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const OrderHistoryScreen(),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // ĐÃ FIX LỖI TẠI ĐÂY: Thay backgroundColor bằng tileColor
                ListTile(
                  tileColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  title: const Center(
                    child: Text(
                      'Đăng xuất',
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  onTap: () => authVM.logout(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(String title, {required VoidCallback onTap}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        title: Text(title, style: const TextStyle(fontSize: 15)),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey, size: 18),
        onTap: onTap,
      ),
    );
  }

  // Ví điện tử - Hiển thị số dư và các tùy chọn (Giữ nguyên hoàn toàn)
  Widget _buildWalletCard(BuildContext context, AuthViewModel authVM) {
    final formatter = NumberFormat.currency(locale: 'vi_VN', symbol: '');
    final balanceText = formatter.format(authVM.balance).trim();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '💳 Ví Bavia',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const TransactionHistoryScreen(),
                  ),
                ),
                child: Text(
                  'Lịch sử',
                  style: TextStyle(
                    color: const Color(0xFF91513B),
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Số dư
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xFF91513B),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Số dư',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$balanceText VNĐ',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Icon(
                  Icons.account_balance_wallet,
                  color: Colors.white.withValues(alpha: 0.8),
                  size: 40,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Hai nút: Nạp tiền và Thanh toán
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const DepositScreen()),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF91513B),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_circle_outline, size: 18),
                      SizedBox(width: 8),
                      Text(
                        'Nạp tiền',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Tính năng sẽ sử dụng ở trang đặt hàng'),
                      ),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFF91513B)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.payment, size: 18, color: Color(0xFF91513B)),
                      SizedBox(width: 8),
                      Text(
                        'Thanh toán',
                        style: TextStyle(
                          color: Color(0xFF91513B),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
