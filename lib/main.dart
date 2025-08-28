import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'users/authentication/login_screen.dart';
import 'users/fragments/dashboard_of_fragments.dart';
import 'users/userPreferences/user_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Shop Now',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Color.fromARGB(255, 0, 79, 190),
        ),
        primarySwatch: Colors.indigo,
      ),
      darkTheme: ThemeData.dark(),
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child!,
      ),
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: RememberUserPrefs.readUserInfo(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        } else if (snapshot.hasData && snapshot.data != null) {
          return DashboardOfFragments();
        } else {
          return const LoginScreen();
        }
      },
    );
  }
}

// import 'package:clothes/users/authentication/login_screen.dart';
// import 'package:clothes/users/fragments/dashboard_of_fragments.dart';
// import 'package:clothes/users/userPreferences/user_preferences.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';

// void main() {
//   WidgetsFlutterBinding.ensureInitialized();
//   runApp(const MyApp());
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   // This widget is the root of your application.
//   @override
//   Widget build(BuildContext context) {
//     return GetMaterialApp(
//       themeMode: ThemeMode.system,
//       builder: (context, child) =>
//           Directionality(textDirection: TextDirection.rtl, child: child!),
//       title: 'Shop Now',
//       debugShowCheckedModeBanner: false,
//       theme: ThemeData(
//         colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueAccent),
//         primarySwatch: Colors.indigo,
//       ),
//       home: FutureBuilder(
//         future: RememberUserPrefs.readUserInfo(),
//         builder: (context, dataSnapShot) {
//           if (dataSnapShot.data == null) {
//             return LoginScreen();
//           } else {
//             return DashboardOfFragments();
//           }
//         },
//       ),
//     );
//   }
// }
