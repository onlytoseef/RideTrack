import 'package:flutter/material.dart';
import 'package:ridetrack/core/app_routes.dart';
import 'package:ridetrack/themes/app_theme.dart';

class RideTrackApp extends StatelessWidget {
  const RideTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'RideTrack',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      initialRoute: AppRoutes.splash,
      onGenerateRoute: AppRoutes.onGenerateRoute,
    );
  }
}
