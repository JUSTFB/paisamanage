import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'providers/friend_provider.dart';
import 'providers/transaction_provider.dart';
import 'providers/user_provider.dart';
import 'services/auth_service.dart';
import 'services/notification_service.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
    
    // Initialize Local Notifications
    await NotificationService().init();
    
    runApp(const CashflowTrackerApp());
  } catch (e) {
    debugPrint('Firebase initialization failed: $e');
    runApp(MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                const Text(
                  'Failed to initialize app',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  e.toString(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      ),
    ));
  }
}

class CashflowTrackerApp extends StatelessWidget {
  const CashflowTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthService>(
          create: (_) => AuthService(),
        ),
        StreamProvider<User?>(
          create: (context) => context.read<AuthService>().authStateChanges,
          initialData: null,
        ),
        ChangeNotifierProxyProvider<User?, FriendProvider>(
          create: (_) => FriendProvider(),
          update: (_, user, friendProvider) {
            friendProvider!.update(user);
            return friendProvider;
          },
        ),
        ChangeNotifierProxyProvider<User?, TransactionProvider>(
          create: (_) => TransactionProvider(),
          update: (_, user, txProvider) {
            txProvider!.update(user);
            return txProvider;
          },
        ),
        ChangeNotifierProxyProvider<User?, UserProvider>(
          create: (_) => UserProvider(),
          update: (_, user, userProvider) {
            userProvider!.update(user);
            return userProvider;
          },
        ),
      ],
      child: MaterialApp(
        title: 'Cashflow',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        home: const AuthWrapper(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);
    
    return StreamBuilder<User?>(
      stream: authService.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.active) {
          if (snapshot.data == null) {
            return const LoginScreen();
          }
          
          // Request notification permissions after login if needed
          WidgetsBinding.instance.addPostFrameCallback((_) {
            NotificationService().requestPermissions();
          });
          
          return HomeScreen();
        }
        return const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      },
    );
  }
}
