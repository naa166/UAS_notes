import 'package:flutter/material.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'services/storage_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  static const double maxMobileWidth = 420;

  @override
  Widget build(BuildContext context) {
    final storageService = StorageService();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        return Scaffold(
          backgroundColor: Colors.grey.shade300,
          body: Center(
            child: Container(
              width: MediaQuery.of(context).size.width > maxMobileWidth
                  ? maxMobileWidth
                  : MediaQuery.of(context).size.width,
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 10,
                  ),
                ],
              ),
              child: child,
            ),
          ),
        );
      },
      home: FutureBuilder<String?>(
        future: storageService.getLoggedInUser(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (snapshot.hasData && snapshot.data != null) {
            return HomeScreen();
          }

          return LoginScreen();
        },
      ),
    );
  }
}

