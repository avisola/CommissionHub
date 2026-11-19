import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'theme/app_theme.dart';
import 'services/app_data_service.dart';
import 'screens/main_screen.dart';
import 'screens/auth/sign_in_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const CommissionHubApp());
}

class CommissionHubApp extends StatefulWidget {
  const CommissionHubApp({super.key});

  @override
  State<CommissionHubApp> createState() => _CommissionHubAppState();
}

class _CommissionHubAppState extends State<CommissionHubApp> {
  final AppDataService _dataService = AppDataService();

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _dataService,
      builder: (context, _) {
        return MaterialApp(
          title: 'CommissionHub',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          home: _dataService.isAuthenticated
              ? MainScreen(dataService: _dataService)
              : SignInScreen(dataService: _dataService),
        );
      },
    );
  }
}
