import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../models/user.dart';

class VoucherScreen extends StatelessWidget {
  const VoucherScreen({super.key});

  String _getStatusText(VoucherModel voucher) {
    if (voucher.isUsed) return 'Đã sử dụng';
    if (voucher.expiryDate.isBefore(DateTime.now())) return 'Hết hạn';
    return 'Còn hiệu lực';
  }

  Color _getStatusColor(VoucherModel voucher) {
    if (voucher.isUsed) return Colors.grey;
    if (voucher.expiryDate.isBefore(DateTime.now())) return Colors.red;
    return const Color(0xFF91513B);
  }

  int _daysRemaining(DateTime expiryDate) {
    return expiryDate.difference(DateTime.now()).inDays;
  }

  @override
  Widget build(BuildContext context) {
    final authVM = Provider.of<AuthViewModel>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Voucher của tôi',
          style: TextStyle(color: Colors.black),
        ),
        backgroundColor: Colors.white,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: authVM.vouchers.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    '🎟️ Bạn chưa có voucher nào',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Đặt hàng để nhận voucher từ Bavia Cafe',
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(15),
              itemCount: authVM.vouchers.length,
              itemBuilder: (context, index) {
                final voucher = authVM.vouchers[index];
                final daysLeft = _daysRemaining(voucher.expiryDate);
                final isValid = !voucher.isUsed && daysLeft > 0;

                return Container(
                  margin: const EdgeInsets.only(bottom: 15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: isValid
                          ? const Color(0xFF91513B)
                          : Colors.grey[300]!,
                      width: 2,
                    ),
                    boxShadow: isValid
                        ? [
                            const BoxShadow(
                              color: Colors.black12,
                              blurRadius: 6,
                            ),
                          ]
                        : [],
                  ),
                  child: Column(
                    children: [
                      // Header voucher
                      Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: isValid
                              ? const Color(0xFF91513B)
                              : Colors.grey[300],
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(13),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Giảm ${voucher.discountAmount.toInt()}đ',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  'Đơn tối thiểu ${voucher.minOrderValue.toInt()}đ',
                                  style: TextStyle(
                                    color: isValid
                                        ? Colors.white70
                                        : Colors.black54,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    _getStatusText(voucher),
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: _getStatusColor(voucher),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      // Code section
                      Container(
                        padding: const EdgeInsets.all(15),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Mã voucher',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      voucher.code,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 2,
                                      ),
                                    ),
                                  ],
                                ),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: isValid
                                        ? const Color(0xFF91513B)
                                        : Colors.grey,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  onPressed: isValid
                                      ? () {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                'Sao chép: ${voucher.code}',
                                              ),
                                            ),
                                          );
                                        }
                                      : null,
                                  child: const Text(
                                    'Sao chép',
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 15),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  daysLeft > 0
                                      ? 'Hết hạn trong $daysLeft ngày'
                                      : 'Đã hết hạn',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: daysLeft > 0
                                        ? Colors.orange
                                        : Colors.red,
                                  ),
                                ),
                                if (isValid)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(
                                        0xFF91513B,
                                      ).withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: const Text(
                                      'Có thể dùng',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF91513B),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
