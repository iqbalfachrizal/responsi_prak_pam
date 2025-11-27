import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/edit_profile_screen.dart';
import 'screens/favorite_screen.dart';
import 'screens/detail_screen.dart';
import 'services/favorite_db_service.dart';
import 'utils/shared_prefs_util.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // init database
  await FavoriteDbService.instance.init();

  // CEK LOGIN DI SINI
  final prefs = await SharedPreferences.getInstance();
  final isLogged = prefs.getBool(SharedPrefsUtil.kIsLogged) ?? false;

  runApp(MyApp(isLogged: isLogged));
}

class MyApp extends StatelessWidget {
  final bool isLogged;

  const MyApp({required this.isLogged});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: isLogged ? '/home' : '/login',
      routes: {
        '/login': (_) => LoginScreen(),
        '/home': (_) => HomeScreen(),
        '/edit_profile': (_) => EditProfileScreen(),
        '/favorites': (_) => FavoriteScreen(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/detail') {
          final args = settings.arguments as Map<String, dynamic>;
          return MaterialPageRoute(
            builder: (_) => DetailScreen(
              restaurantId: args['id'],
              restaurant: args['restaurant'],
            ),
          );
        }
        return null;
      },
    );
  }
}
