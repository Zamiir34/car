import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'controllers/auth_controller.dart';
import 'views/auth/login_screen.dart';
import 'views/auth/register_screen.dart';
import 'views/home/home_screen.dart';
import 'views/home/car_detail_screen.dart';
import 'views/home/my_bookings_screen.dart';
import 'views/admin/admin_dashboard.dart';
import 'views/profile/profile_screen.dart';
import 'views/main_navigation.dart';

void main() {


  WidgetsFlutterBinding.ensureInitialized();
  Get.put(AuthController());
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Car Rental App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
        textTheme: GoogleFonts.outfitTextTheme(),
      ),
      initialRoute: '/login',
      getPages: [
        GetPage(name: '/login', page: () => LoginScreen()),
        GetPage(name: '/register', page: () => RegisterScreen()),
        GetPage(name: '/home', page: () => const MainNavigation(), transition: Transition.fadeIn),

        GetPage(name: '/car-details', page: () => const CarDetailScreen(), transition: Transition.rightToLeft),
        GetPage(name: '/my-bookings', page: () => MyBookingsScreen(), transition: Transition.downToUp),
        GetPage(name: '/admin', page: () => AdminDashboard(), transition: Transition.cupertino),
        GetPage(name: '/profile', page: () => const ProfileScreen(), transition: Transition.rightToLeft),
      ],

    );
  }
}
