import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'theme/app_theme.dart';
import 'services/app_data_service.dart';
import 'screens/main_screen.dart';
import 'screens/auth/sign_in_screen.dart';
import 'screens/auth/reset_password_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  // Initialize Supabase with your project URL and publishable key
  await Supabase.initialize(
    url: 'https://bjkxyulhbndmloviprbi.supabase.co',
    anonKey: 'sb_publishable_W7v5alSOwtOq7_XWxLEROA_dok0k7EO',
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
          home: _dataService.isLoading
              ? const Scaffold(body: Center(child: CircularProgressIndicator()))
              : _dataService.isPasswordRecovery
                  ? ResetPasswordScreen(dataService: _dataService)
                  : _dataService.isAuthenticated
                  ? MainScreen(dataService: _dataService)
                  : SignInScreen(dataService: _dataService),
        );
      },
    );
  }
}
