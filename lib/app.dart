import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:unibite3/config/theme.dart';
import 'package:unibite3/config/routes.dart';
import 'package:unibite3/providers/auth_provider.dart';

class FoodPickupApp extends StatefulWidget {
  const FoodPickupApp({Key? key}) : super(key: key);

  @override
  State<FoodPickupApp> createState() => _FoodPickupAppState();
}

class _FoodPickupAppState extends State<FoodPickupApp> {
  @override
  void initState() {
    super.initState();

    // Initialize auth provider
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AuthProvider>(context, listen: false).initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Food Pickup',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: AppRoutes.splash,
      routes: AppRoutes.routes,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
          child: child!,
        );
      },
    );
  }
}
