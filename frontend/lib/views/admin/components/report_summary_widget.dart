import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../controllers/report_controller.dart';

class ReportSummaryWidget extends StatelessWidget {
  final ReportController _reportController = Get.put(ReportController());

  ReportSummaryWidget({super.key});

  @override
  Widget build(BuildContext context) {
    _reportController.fetchSummaryReport();

    return Obx(() {
      if (_reportController.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      final summary = _reportController.summary.value;
      if (summary == null) {
        return const Center(child: Text('Failed to load summary data'));
      }

      return RefreshIndicator(
        onRefresh: () => _reportController.fetchSummaryReport(),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildStatGrid(summary),
            const SizedBox(height: 24),
            _buildSectionTitle('Booking Status Breakdown'),
            const SizedBox(height: 12),
            _buildStatusList(summary),
            const SizedBox(height: 24),
            _buildSectionTitle('Top Performing Cars'),
            const SizedBox(height: 12),
            _buildTopCarsList(summary),
          ],
        ),
      );
    });
  }

  Widget _buildStatGrid(dynamic summary) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _buildStatCard('Total Revenue', '\$${summary.totalRevenue.toStringAsFixed(0)}', Icons.attach_money, Colors.green),
        _buildStatCard('Total Bookings', '${summary.totalBookings}', Icons.book, Colors.blue),
        _buildStatCard('Total Users', '${summary.totalUsers}', Icons.person, Colors.orange),
        _buildStatCard('Total Cars', '${summary.totalCars}', Icons.directions_car, Colors.purple),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text(title, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    );
  }

  Widget _buildStatusList(dynamic summary) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: summary.statusBreakdown.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final status = summary.statusBreakdown[index];
          return ListTile(
            title: Text(status.status.toUpperCase(), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
            trailing: Text('${status.count}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          );
        },
      ),
    );
  }

  Widget _buildTopCarsList(dynamic summary) {
    if (summary.topCars.isEmpty) {
      return const Center(child: Text('No car data available'));
    }
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: summary.topCars.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final car = summary.topCars[index];
          return ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.blue[100],
              child: Text('${index + 1}', style: const TextStyle(color: Colors.blue)),
            ),
            title: Text('${car.brand} ${car.name}', style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('Total Bookings: ${car.bookingCount}'),
          );
        },
      ),
    );
  }
}
