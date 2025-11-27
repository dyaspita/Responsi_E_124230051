import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import 'pages/login.dart';
import 'pages/register.dart';
import 'pages/home.dart';
import 'pages/detail.dart';
import 'pages/favorite.dart';

import 'services/pref_service.dart';

void main() async {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Responsi',
      debugShowCheckedModeBanner: false,
      home: const InitialRouteChecker(),
      
      routes: {
        '/login': (context) => const LoginPage(), 
        '/register': (context) => const Register(),
        '/home': (context) =>  HomePage(),
        '/favorites': (context) =>  FavoriteScreen(),
        '/detail': (context) {
          final restaurantId = ModalRoute.of(context)!.settings.arguments as String;
          return DetailScreen(restaurantId: restaurantId); 
        },
        
      },
    );
  }
}

class InitialRouteChecker extends StatelessWidget {
  const InitialRouteChecker({super.key});

  Future<String> _getInitialRoute() async {
    final prefs = await SharedPreferences.getInstance();
    final isLogged = prefs.getString(PrefsService.LOGGED_USER) != null; 
    return isLogged ? '/home' : '/login';
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: _getInitialRoute(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          final initialRoute = snapshot.data ?? '/login';
          WidgetsBinding.instance.addPostFrameCallback((_) {
              Navigator.of(context).pushReplacementNamed(initialRoute);
          });
          return Container(color: Colors.white);
        }
        return const Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        );
      },
    );
  }
}