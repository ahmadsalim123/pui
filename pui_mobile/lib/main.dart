import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/login_screen.dart';
import 'screens/halaman_users.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  SharedPreferences prefs = await SharedPreferences.getInstance();
  bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
  User? currentUser = FirebaseAuth.instance.currentUser;

  runApp(MyApp(
    isLoggedIn: isLoggedIn && currentUser != null,
    user: currentUser,
  ));
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;
  final User? user;

  const MyApp({super.key, required this.isLoggedIn, this.user});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'user Dashboard',
      home: isLoggedIn ? DashboardUsers(user: user!) : const LoginScreen(),
    );
  }
}
