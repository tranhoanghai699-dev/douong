import 'package:flutter/material.dart';

// Đảm bảo import đúng 3 file view này
import 'home_screen.dart';
import 'menu_screen.dart';
import 'profile_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;
  
  // Khởi tạo danh sách các màn hình tương ứng với các Tab
  final List<Widget> _screens = [
    const HomeScreen(),
    const MenuScreen(),
    const ProfileScreen(), // Đã nhận diện ngon lành sau khi fix class name
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Sử dụng IndexedStack để giữ nguyên trạng thái cuộn (scroll position) khi chuyển tab
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: Container(
        height: 70, // Khớp cứng 70px hệt như thiết kế bottom-nav trong các file HTML của ông
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFDDDDDD), width: 1)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround, // Căn đều các nút bấm chân trang
          children: [
            _buildNavItem(Icons.home_outlined, Icons.home, 'Trang chủ', 0),
            _buildNavItem(Icons.local_cafe_outlined, Icons.local_cafe, 'Menu', 1),
            _buildNavItem(Icons.qr_code_scanner, Icons.qr_code_scanner, 'Scan', -1), // Nút quét QR tĩnh
            _buildNavItem(Icons.person_outline, Icons.person, 'Tài khoản', 2),
          ],
        ),
      ),
    );
  }

  // Hàm helper build từng nút item ở Bottom Navigation
  Widget _buildNavItem(IconData icon, IconData activeIcon, String label, int index) {
    if (index == -1) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.grey),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      );
    }

    bool isActive = _currentIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _currentIndex = index;
        });
      },
      child: Container(
        color: Colors.transparent, // Mở rộng vùng click giúp bấm nhạy hơn
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isActive ? activeIcon : icon, 
              color: isActive ? const Color(0xFF91513B) : Colors.grey
            ),
            const SizedBox(height: 4),
            Text(
              label, 
              style: TextStyle(
                fontSize: 12, 
                color: isActive ? const Color(0xFF91513B) : Colors.grey, 
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal
              )
            ),
          ],
        ),
      ),
    );
  }
}