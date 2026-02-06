import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../controllers/booking_controller.dart';
import '../components/app_drawer.dart';

class MyBookingsScreen extends StatelessWidget {

  final BookingController _bookingController = Get.put(BookingController());

  MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    _bookingController.fetchMyBookings();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Bookings'),
        elevation: 0,
      ),
      drawer: const AppDrawer(),
      body: Obx(() {

        if (_bookingController.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (_bookingController.myBookings.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.calendar_today_outlined, size: 80, color: Colors.grey.shade300),
                const SizedBox(height: 16),
                const Text('You have no bookings yet', style: TextStyle(color: Colors.grey)),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => Get.offAllNamed('/home'),
                  child: const Text('Book a Car'),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: _bookingController.myBookings.length,
          itemBuilder: (context, index) {
            final booking = _bookingController.myBookings[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              child: ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    booking.car?.imageUrl ?? '',
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => const Icon(Icons.car_rental),
                  ),
                ),
                title: Text(booking.car?.name ?? 'Car Details Unavailable'),
                subtitle: Text(
                  '${DateFormat('MMM dd').format(booking.startDate)} - ${DateFormat('MMM dd').format(booking.endDate)}\nStatus: ${booking.status.toUpperCase()}',
                  style: TextStyle(height: 1.5),
                ),
                trailing: Text(
                  '\$${booking.totalPrice.toStringAsFixed(0)}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                isThreeLine: true,
              ),
            );
          },
        );
      }),
    );
  }
}
