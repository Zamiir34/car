class ReportSummary {
  final int totalBookings;
  final int totalCars;
  final int totalUsers;
  final double totalRevenue;
  final List<StatusCount> statusBreakdown;
  final List<TopCar> topCars;

  ReportSummary({
    required this.totalBookings,
    required this.totalCars,
    required this.totalUsers,
    required this.totalRevenue,
    required this.statusBreakdown,
    required this.topCars,
  });

  factory ReportSummary.fromJson(Map<String, dynamic> json) {
    return ReportSummary(
      totalBookings: json['totalBookings'] ?? 0,
      totalCars: json['totalCars'] ?? 0,
      totalUsers: json['totalUsers'] ?? 0,
      totalRevenue: (json['totalRevenue'] ?? 0).toDouble(),
      statusBreakdown: (json['statusBreakdown'] as List?)
              ?.map((i) => StatusCount.fromJson(i))
              .toList() ??
          [],
      topCars: (json['topCars'] as List?)
              ?.map((i) => TopCar.fromJson(i))
              .toList() ??
          [],
    );
  }
}

class StatusCount {
  final String status;
  final int count;

  StatusCount({required this.status, required this.count});

  factory StatusCount.fromJson(Map<String, dynamic> json) {
    return StatusCount(
      status: json['_id'] ?? 'unknown',
      count: json['count'] ?? 0,
    );
  }
}

class TopCar {
  final String id;
  final String name;
  final String brand;
  final int bookingCount;

  TopCar({
    required this.id,
    required this.name,
    required this.brand,
    required this.bookingCount,
  });

  factory TopCar.fromJson(Map<String, dynamic> json) {
    return TopCar(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      brand: json['brand'] ?? '',
      bookingCount: json['bookingCount'] ?? 0,
    );
  }
}
