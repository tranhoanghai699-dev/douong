import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/menu_viewmodel.dart';
import '../models/product.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  void _showProductDetails(BuildContext context, Product product) {
    final menuVM = Provider.of<MenuViewModel>(context, listen: false);
    menuVM.resetModalState();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Consumer<MenuViewModel>(
          builder: (context, vm, child) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.9,
              decoration: const BoxDecoration(
                color: Color(0xFFF8F9FA),
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: Column(
                children: [
                  // 🌟 Ảnh to full width
                  Stack(
                    children: [
                      Container(
                        height: 280,
                        width: double.infinity,
                        decoration: const BoxDecoration(
                          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                        ),
                        clipBehavior: Clip.hardEdge,
                        child: product.imageUrl.isNotEmpty
                            ? Image.network(product.imageUrl, fit: BoxFit.cover)
                            : Container(color: Colors.grey[300]),
                      ),
                      Positioned(
                        top: 20,
                        right: 20,
                        child: CircleAvatar(
                          backgroundColor: Colors.white,
                          child: IconButton(
                            icon: const Icon(Icons.close, color: Colors.black),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ),
                      )
                    ],
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                      children: [
                        Text(
                          product.name,
                          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          product.description,
                          style: const TextStyle(color: Color(0xFF666666), fontSize: 15, height: 1.4),
                        ),
                        const SizedBox(height: 25),
                        const Text('Đá', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 12,
                          children: ['Đủ', 'Không', 'Ít'].map((ice) {
                            final isSelected = vm.selectedIce == ice;
                            return ChoiceChip(
                              label: Text(ice),
                              selected: isSelected,
                              selectedColor: const Color(0xFF91513B),
                              labelStyle: TextStyle(
                                color: isSelected ? Colors.white : Colors.black87,
                                fontWeight: FontWeight.bold,
                              ),
                              onSelected: (_) => vm.setIce(ice),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 25),
                        const Text('Size', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 12,
                          children: ['Tiêu chuẩn', 'Lớn'].map((size) {
                            final isSelected = vm.selectedSize == size;
                            return ChoiceChip(
                              label: Text(size),
                              selected: isSelected,
                              selectedColor: const Color(0xFF91513B),
                              labelStyle: TextStyle(
                                color: isSelected ? Colors.white : Colors.black87,
                                fontWeight: FontWeight.bold,
                              ),
                              onSelected: (_) => vm.setSize(size),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  // 🌟 Bottom Action Bar
                  Container(
                    padding: const EdgeInsets.only(left: 24, right: 24, top: 20, bottom: 35),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, -5))
                      ],
                    ),
                    child: Row(
                      children: [
                        // Bộ đếm số lượng
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove, size: 20),
                                onPressed: () => vm.updateQuantity(-1),
                              ),
                              Text('${vm.quantity}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                              IconButton(
                                icon: const Icon(Icons.add, size: 20),
                                onPressed: () => vm.updateQuantity(1),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 20),
                        // Nút chốt đơn
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => Navigator.pop(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF91513B),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            ),
                            child: Text(
                              'ĐẶT - ${(product.newPrice * vm.quantity).toInt()} đ',
                              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final menuVM = Provider.of<MenuViewModel>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(50),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 5)],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.storefront, size: 18, color: Color(0xFF91513B)),
              SizedBox(width: 8),
              Text('Chọn cửa hàng', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Colors.black87)),
              SizedBox(width: 8),
              Icon(Icons.keyboard_arrow_down, color: Colors.grey),
            ],
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: menuVM.isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF91513B)))
          : menuVM.error != null
              ? Center(child: Text('Lỗi cmnr: ${menuVM.error}'))
              : Row(
                  children: [
                    // Sidebar
                    Container(
                      width: 90,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10)],
                      ),
                      child: ListView.builder(
                        itemCount: menuVM.categories.length,
                        itemBuilder: (context, index) {
                          final cat = menuVM.categories[index];
                          bool isSelected = menuVM.selectedCategoryId == cat.id;
                          return InkWell(
                            onTap: () => menuVM.selectCategory(cat.id),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              decoration: BoxDecoration(
                                color: isSelected ? const Color(0xFFFFF5F2) : Colors.transparent,
                                border: Border(
                                  left: BorderSide(
                                    color: isSelected ? const Color(0xFF91513B) : Colors.transparent,
                                    width: 4,
                                  ),
                                ),
                              ),
                              child: Column(
                                children: [
                                  Icon(Icons.coffee, color: isSelected ? const Color(0xFF91513B) : Colors.grey, size: 28),
                                  const SizedBox(height: 8),
                                  Text(
                                    cat.name,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isSelected ? const Color(0xFF91513B) : Colors.grey,
                                      fontWeight: isSelected ? FontWeight.w900 : FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    // Product List
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.all(20),
                        itemCount: menuVM.products.length,
                        itemBuilder: (context, index) {
                          final product = menuVM.products[index];
                          return InkWell(
                            onTap: () => _showProductDetails(context, product),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 20),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 5))],
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 100,
                                    height: 100,
                                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(15)),
                                    clipBehavior: Clip.hardEdge,
                                    child: product.imageUrl.isNotEmpty
                                        ? Image.network(product.imageUrl, fit: BoxFit.cover)
                                        : Container(color: Colors.grey[200]),
                                  ),
                                  const SizedBox(width: 15),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(product.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                                        const SizedBox(height: 4),
                                        Text(product.description, style: const TextStyle(fontSize: 13, color: Colors.grey), maxLines: 2, overflow: TextOverflow.ellipsis),
                                        const SizedBox(height: 12),
                                        Row(
                                          children: [
                                            Text('${product.newPrice.toInt()} đ', style: const TextStyle(fontSize: 16, color: Color(0xFF91513B), fontWeight: FontWeight.w900)),
                                            const SizedBox(width: 10),
                                            Text('${product.oldPrice.toInt()} đ', style: const TextStyle(fontSize: 13, color: Colors.grey, decoration: TextDecoration.lineThrough)),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
    );
  }
}