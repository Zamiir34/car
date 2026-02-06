import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../models/booking_model.dart';
import '../../models/car_model.dart';
import '../../controllers/car_controller.dart';
import '../../controllers/booking_controller.dart';
import '../../controllers/user_management_controller.dart';

import 'components/report_summary_widget.dart';
import '../../controllers/report_controller.dart';
import '../components/app_drawer.dart';

class AdminDashboard extends StatelessWidget {

  final CarController _carController = Get.put(CarController());
  final BookingController _bookingController = Get.put(BookingController());
  final UserManagementController _userController = Get.put(UserManagementController());
  final ReportController _reportController = Get.put(ReportController());

  AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    _bookingController.fetchAllBookings();
    _userController.fetchAllUsers();
    _reportController.fetchSummaryReport();
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Admin Dashboard', style: TextStyle(fontWeight: FontWeight.bold)),
          elevation: 0,
          bottom: const TabBar(
            indicatorWeight: 3,
            tabs: [
              Tab(icon: Icon(Icons.directions_car), text: 'Cars'),
              Tab(icon: Icon(Icons.book), text: 'Bookings'),
              Tab(icon: Icon(Icons.people), text: 'Users'),
              Tab(icon: Icon(Icons.analytics), text: 'Reports'),
            ],
          ),
        ),
        drawer: const AppDrawer(),
        body: Container(

          color: Colors.grey[100],
          child: TabBarView(
            children: [
              _buildCarList(),
              _buildBookingList(),
              _buildUserList(),
              ReportSummaryWidget(),
            ],
          ),
        ),

        floatingActionButton: FloatingActionButton(
          onPressed: () => _showAddCarDialog(context),
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  Widget _buildCarList() {
    return Obx(() => ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: _carController.cars.length,
      itemBuilder: (context, index) {
        final car = _carController.cars[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Image.network(car.imageUrl, width: 60, height: 60, fit: BoxFit.cover, 
                errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported)),
            ),
            title: Text('${car.brand} ${car.name}', style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('\$${car.pricePerDay}/day - ${car.availabilityStatus}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.blue),
                  onPressed: () => _showEditCarDialog(context, car),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _carController.deleteCar(car.id),
                ),
              ],
            ),
          ),
        );
      },
    ));
  }

  void _showEditCarDialog(BuildContext context, CarModel car) {
    final nameCtrl = TextEditingController(text: car.name);
    final brandCtrl = TextEditingController(text: car.brand);
    final modelCtrl = TextEditingController(text: car.model);
    final priceCtrl = TextEditingController(text: car.pricePerDay.toString());
    final imageCtrl = TextEditingController(text: car.imageUrl);
    String status = car.availabilityStatus;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Update Car'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: brandCtrl, decoration: const InputDecoration(labelText: 'Brand')),
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name')),
                TextField(controller: modelCtrl, decoration: const InputDecoration(labelText: 'Model Year')),
                TextField(controller: priceCtrl, decoration: const InputDecoration(labelText: 'Price Per Day'), keyboardType: TextInputType.number),
                TextField(controller: imageCtrl, decoration: const InputDecoration(labelText: 'Image URL')),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: status,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: ['available', 'rented', 'maintenance']
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => status = val);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                bool success = await _carController.updateCar(car.id, {
                  'name': nameCtrl.text,
                  'brand': brandCtrl.text,
                  'model': modelCtrl.text,
                  'pricePerDay': double.parse(priceCtrl.text),
                  'imageUrl': imageCtrl.text,
                  'availabilityStatus': status,
                });
                if (success) Get.back();
              },
              child: const Text('Update'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingList() {
    return Obx(() {
      if (_bookingController.isLoading.value) return const Center(child: CircularProgressIndicator());
      if (_bookingController.allBookings.isEmpty) {
        return const Center(child: Text('No bookings found'));
      }
      return ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _bookingController.allBookings.length,
        itemBuilder: (context, index) {
          final booking = _bookingController.allBookings[index];
          final dateFormat = DateFormat('MMM dd, yyyy HH:mm');
          final rentalFormat = DateFormat('MMM dd');

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              booking.car?.name ?? 'Deleted Car',
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            Text(
                              'User: ${booking.user?.name ?? 'Unknown'} (${booking.user?.email ?? 'N/A'})',
                              style: TextStyle(color: Colors.grey[600], fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                      _buildStatusBadge(booking.status),
                    ],
                  ),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildInfoColumn('Booking Made', dateFormat.format(booking.createdAt)),
                      _buildInfoColumn('Total Price', '\$${booking.totalPrice.toStringAsFixed(2)}'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildInfoColumn('Rental Period', '${rentalFormat.format(booking.startDate)} - ${rentalFormat.format(booking.endDate)}'),
                      PopupMenuButton<String>(
                        onSelected: (val) => _bookingController.updateBookingStatus(booking.id, val),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.blue),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text('Update Status', style: TextStyle(color: Colors.blue, fontSize: 12)),
                        ),
                        itemBuilder: (context) => [
                          'pending', 'confirmed', 'cancelled', 'completed'
                        ].map((s) => PopupMenuItem(value: s, child: Text(s))).toList(),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      );
    });
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    switch (status) {
      case 'confirmed': color = Colors.green; break;
      case 'cancelled': color = Colors.red; break;
      case 'completed': color = Colors.blue; break;
      case 'pending': color = Colors.orange; break;
      default: color = Colors.grey;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildInfoColumn(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: Colors.grey[500], fontSize: 11)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
      ],
    );
  }

  Widget _buildUserList() {
    return Obx(() {
      if (_userController.isLoading.value) return const Center(child: CircularProgressIndicator());
      if (_userController.users.isEmpty) return const Center(child: Text('No users found'));

      return ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: _userController.users.length,
        itemBuilder: (context, index) {
          final user = _userController.users[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.blue.shade900,
                child: Text(user.name[0].toUpperCase(), style: const TextStyle(color: Colors.white)),
              ),
              title: Text(user.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('${user.email}\nRole: ${user.role.toUpperCase()}'),
              isThreeLine: true,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.edit, color: Colors.blue),
                    onSelected: (role) => _userController.updateUserRole(user.id, role),
                    itemBuilder: (context) => [
                      const PopupMenuItem(value: 'user', child: Text('Make User')),
                      const PopupMenuItem(value: 'admin', child: Text('Make Admin')),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      Get.dialog(
                        AlertDialog(
                          title: const Text('Delete User'),
                          content: Text('Are you sure you want to delete ${user.name}?'),
                          actions: [
                            TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
                            TextButton(
                              onPressed: () {
                                _userController.deleteUser(user.id);
                                Get.back();
                              },
                              child: const Text('Delete', style: TextStyle(color: Colors.red)),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      );
    });
  }

  void _showAddCarDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final brandCtrl = TextEditingController();
    final modelCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final imageCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Car'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: brandCtrl, decoration: const InputDecoration(labelText: 'Brand')),
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name')),
              TextField(controller: modelCtrl, decoration: const InputDecoration(labelText: 'Model Year')),
              TextField(controller: priceCtrl, decoration: const InputDecoration(labelText: 'Price Per Day'), keyboardType: TextInputType.number),
              TextField(controller: imageCtrl, decoration: const InputDecoration(labelText: 'Image URL')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              bool success = await _carController.addCar({
                'name': nameCtrl.text,
                'brand': brandCtrl.text,
                'model': modelCtrl.text,
                'pricePerDay': double.parse(priceCtrl.text),
                'imageUrl': imageCtrl.text,
              });
              if (success) Get.back();
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}
