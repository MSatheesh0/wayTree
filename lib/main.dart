import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/app_state.dart';
import 'services/profile_repository.dart';
import 'services/auth_service.dart';
import 'screens/main_screen.dart';
import 'screens/simple_login_screen.dart'; // New simple login
// import 'screens/auth_entry_screen.dart'; // Old OTP-based auth (deactivated)
import 'utils/theme.dart';

void main() {
  runApp(const GoalNetApp());
}

class GoalNetApp extends StatelessWidget {
  const GoalNetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => AppState()),
        ChangeNotifierProvider(create: (context) => ProfileRepository()),
        Provider(create: (context) => AuthService()),
      ],
      child: MaterialApp(
        title: 'GoalNet',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const AuthCheckScreen(),
      ),
    );
  }
}

/// Initial screen that checks authentication status
/// Routes to AuthEntryScreen or MainScreen based on auth state
class AuthCheckScreen extends StatefulWidget {
  const AuthCheckScreen({super.key});

  @override
  State<AuthCheckScreen> createState() => _AuthCheckScreenState();
}

class _AuthCheckScreenState extends State<AuthCheckScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    final authService = Provider.of<AuthService>(context, listen: false);

    // Restore session from secure storage
    await authService.restoreSession();

    if (!mounted) return;

    if (authService.isAuthenticated) {
      // User is authenticated, go to main app
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const MainScreen()),
      );
    } else {
      // User is not authenticated, show simple login
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const SimpleLoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Show a loading screen while checking auth
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.auto_awesome,
              size: 80,
              color: AppTheme.primaryColor,
            ),
            const SizedBox(height: 24),
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
            ),
          ],
        ),
      ),
    );
  }
}
