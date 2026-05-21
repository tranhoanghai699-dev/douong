import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../models/user.dart';

class AddressScreen extends StatelessWidget {
  const AddressScreen({super.key});

  void _showAddressForm(BuildContext context, [AddressModel? address]) {
    final authVM = Provider.of<AuthViewModel>(context, listen: false);
    final isEditing = address != null;

    final nameController = TextEditingController(text: address?.name ?? '');
    final phoneController = TextEditingController(
      text: address?.phone ?? authVM.currentUser?.phone ?? '',
    );
    final streetController = TextEditingController(text: address?.street ?? '');
    final wardController = TextEditingController(text: address?.ward ?? '');
    final districtController = TextEditingController(
      text: address?.district ?? '',
    );
    final cityController = TextEditingController(text: address?.city ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.9,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: Colors.black12)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isEditing ? 'Sửa địa chỉ' : 'Thêm địa chỉ mới',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              // Form
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    _buildTextField(
                      'Tên địa chỉ (nhà riêng, văn phòng)',
                      nameController,
                    ),
                    const SizedBox(height: 15),
                    _buildTextField('Số điện thoại', phoneController),
                    const SizedBox(height: 15),
                    _buildTextField('Đường', streetController),
                    const SizedBox(height: 15),
                    _buildTextField('Phường', wardController),
                    const SizedBox(height: 15),
                    _buildTextField('Quận/Huyện', districtController),
                    const SizedBox(height: 15),
                    _buildTextField('Thành phố', cityController),
                  ],
                ),
              ),
              // Actions
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: Colors.black12)),
                ),
                child: Row(
                  children: [
                    if (isEditing)
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.red),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () {
                            authVM.deleteAddress(address.id);
                            Navigator.pop(context);
                          },
                          child: const Text(
                            'Xóa',
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      ),
                    if (isEditing) const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF91513B),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 15),
                        ),
                        onPressed: () {
                          if (nameController.text.isEmpty ||
                              streetController.text.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Vui lòng điền đầy đủ thông tin'),
                              ),
                            );
                            return;
                          }

                          if (isEditing) {
                            address.name = nameController.text;
                            address.phone = phoneController.text;
                            address.street = streetController.text;
                            address.ward = wardController.text;
                            address.district = districtController.text;
                            address.city = cityController.text;
                            authVM.updateAddress(address);
                          } else {
                            authVM.addAddress(
                              AddressModel(
                                id: DateTime.now().toString(),
                                name: nameController.text,
                                phone: phoneController.text,
                                street: streetController.text,
                                ward: wardController.text,
                                district: districtController.text,
                                city: cityController.text,
                              ),
                            );
                          }
                          Navigator.pop(context);
                        },
                        child: Text(
                          isEditing ? 'Cập nhật' : 'Thêm địa chỉ',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                          ),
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
  }

  Widget _buildTextField(String label, TextEditingController controller) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF91513B), width: 2),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authVM = Provider.of<AuthViewModel>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Địa chỉ giao hàng',
          style: TextStyle(color: Colors.black),
        ),
        backgroundColor: Colors.white,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(15),
        itemCount: authVM.addresses.length,
        itemBuilder: (context, index) {
          final address = authVM.addresses[index];
          return InkWell(
            onTap: () => _showAddressForm(context, address),
            child: Container(
              margin: const EdgeInsets.only(bottom: 15),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(
                  color: address.isDefault
                      ? const Color(0xFF91513B)
                      : Colors.grey[300]!,
                  width: address.isDefault ? 2 : 1,
                ),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        address.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (address.isDefault)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF91513B),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'Mặc định',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${address.street}, ${address.ward}',
                    style: const TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${address.district}, ${address.city}',
                    style: const TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '📱 ${address.phone}',
                    style: const TextStyle(fontSize: 13),
                  ),
                  if (!address.isDefault)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: TextButton(
                        onPressed: () => authVM.setDefaultAddress(address.id),
                        child: const Text('Đặt làm mặc định'),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF91513B),
        onPressed: () => _showAddressForm(context),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
