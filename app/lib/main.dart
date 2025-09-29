import 'package:ruff/providers/UsersProvider%20.dart';
import 'package:ruff/controllers/auth_controller.dart';
import 'package:ruff/https/user_requests.dart';
import 'package:ruff/models/User.dart';

import 'package:ruff/views/HomePage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ruff/colors.dart';
import 'package:ruff/views/LoginPage.dart';

import 'package:provider/provider.dart';
import 'package:ruff/providers/DogOwner.dart';
import 'package:ruff/providers/DogProvider.dart';
import 'package:ruff/providers/UserProvider.dart';

import 'dart:async';
import 'dart:io';


class MyHttpOverrides extends HttpOverrides {
  @override
  // Override SSL Cert check - remove for prod or valid test cert
  HttpClient createHttpClient(SecurityContext? contex) {
    return super.createHttpClient(contex)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  HttpOverrides.global = MyHttpOverrides();

  final authController = AuthController();
  await authController.initialize();

  // Lock orientation
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => authController),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => UsersProvider()),
        ChangeNotifierProvider(create: (_) => DogProvider()),
        ChangeNotifierProvider(create: (_) => DogOwnerProvider()),
      ],
      child: MyApp(initialToken: authController.token),
    ),
  );
}

class MyApp extends StatefulWidget {
  final String? initialToken;

  const MyApp({super.key, required this.initialToken});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late Future<bool> isAuthenticated;

  @override
  void initState() {
    super.initState();
    isAuthenticated = _verifyToken();
  }

  Future<bool> _verifyToken() async {
    print(widget.initialToken);
    if (widget.initialToken != null) {
      User? user = await UserRequest.verify(widget.initialToken!);

      if (user != null) {
        // Post-frame callback ensures context is available
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Provider.of<UserProvider>(context, listen: false).setUser(user);
        });
        return true;
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RUFF',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: RuffColors.furnado),
        brightness: Brightness.light,
        useMaterial3: true,
        textTheme: ThemeData.light().textTheme.copyWith(
          headlineSmall: const TextStyle(
            fontFamily: 'Serif4',
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
          headlineLarge: const TextStyle(
            fontFamily: 'Serif4',
            fontSize: 46,
            fontWeight: FontWeight.w900,
            color: RuffColors.muddyPaws,
          ),
          bodyMedium: const TextStyle(fontFamily: 'DMSans', fontSize: 16),
        ),
      ),
      home: FutureBuilder<bool>(
        future: isAuthenticated,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const CircularProgressIndicator();
          } else if (snapshot.hasError) {
            return Text('Error: ${snapshot.error}');
          }
          // If we have data
          else if (snapshot.hasData) {
            if (snapshot.data == true) {
              return HomePage();
            } else {
              return LoginPage();
            }
          }
          // Default fallback
          else {
            return const SizedBox();
          }
        },
      ),
    );
  }
}
