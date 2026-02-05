import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/car_controller.dart';
import '../../controllers/booking_controller.dart';

class AdminDashboard extends StatelessWidget {
  final CarController _carController = Get.find<CarController>();
  final BookingController _bookingController = Get.put(BookingController());

  AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    _bookingController.fetchAllBookings();
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Admin Dashboard'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.directions_car), text: 'Cars'),
              Tab(icon: Icon(Icons.book), text: 'Bookings'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildCarList(),
            _buildBookingList(),
          ],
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
      itemCount: _carController.cars.length,
      itemBuilder: (context, index) {
        final car = _carController.cars[index];
        return ListTile(
          leading: Image.network(car.imageUrl, width: 50, fit: BoxFit.cover),
          title: Text('${car.brand} ${car.name}'),
          subtitle: Text('\$${car.pricePerDay}/day - ${car.availabilityStatus}'),
          trailing: IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: () => _carController.deleteCar(car.id),
          ),
        );
      },
    ));
  }

  Widget _buildBookingList() {
    return Obx(() {
      if (_bookingController.isLoading.value) return const Center(child: CircularProgressIndicator());
      if (_bookingController.allBookings.isEmpty) {
        return const Center(child: Text('No bookings found'));
      }
      return ListView.builder(
        itemCount: _bookingController.allBookings.length,
        itemBuilder: (context, index) {
          final booking = _bookingController.allBookings[index];
          return ListTile(
            title: Text(booking.car?.name ?? 'Deleted Car'),
            subtitle: Text('User: ${booking.user?.name} - Status: ${booking.status}'),
            trailing: PopupMenuButton<String>(
              onSelected: (val) => _bookingController.updateBookingStatus(booking.id, val),
              itemBuilder: (context) => [
                'confirmed', 'cancelled', 'completed'
              ].map((s) => PopupMenuItem(value: s, child: Text(s))).toList(),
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
