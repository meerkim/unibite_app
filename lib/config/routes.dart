import 'package:flutter/material.dart';
import 'package:unibite3/screens/splash/splash_screen.dart';
import 'package:unibite3/screens/auth/role_selection_screen.dart';
import 'package:unibite3/screens/auth/login_screen.dart';
import 'package:unibite3/screens/auth/register_screen.dart';
import 'package:unibite3/screens/customer/home_screen.dart';
import 'package:unibite3/screens/vendor/vendor_home_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String roleSelection = '/role-selection';
  static const String login = '/login';
  static const String register = '/register';
  static const String customerHome = '/customer-home';
  static const String vendorHome = '/vendor-home';
  static const String vendorDetail = '/vendor-detail';
  static const String cart = '/cart';
  static const String orderTracking = '/order-tracking';
  static const String chat = '/chat';

  static Map<String, WidgetBuilder> routes = {
    splash: (context) => const SplashScreen(),
    roleSelection: (context) => const RoleSelectionScreen(),
    login: (context) => const LoginScreen(),
    register: (context) => const RegisterScreen(),
    customerHome: (context) => const CustomerHomeScreen(),
    vendorHome: (context) => const VendorHomeScreen(),
  };
}
