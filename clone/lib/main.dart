import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/menu_viewmodel.dart';
import 'views/main_navigation.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Hiển thị ErrorWidget khi có exception trong widget tree thay vì màn trắng
  ErrorWidget.builder = (FlutterErrorDetails details) {
    final exception = details.exceptionAsString();
    return Material(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 56,
                color: Colors.redAccent,
              ),
              const SizedBox(height: 12),
              const Text(
                'Lỗi runtime',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(exception, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  };

  // Log lỗi Flutter framework vào console
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.dumpErrorToConsole(details);
  };

  // Chạy app bên trong runZonedGuarded để bắt lỗi async không bắt được
  runZonedGuarded(
    () async {
      if (!kIsWeb) {
        await Firebase.initializeApp();
      } else {
        debugPrint('Skipping Firebase.initializeApp() on web because FirebaseOptions are not configured.');
      }

      runApp(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => AuthViewModel()),
            ChangeNotifierProvider(create: (_) => MenuViewModel()),
          ],
          child: const BaviaCafeApp(),
        ),
      );
    },
    (error, stack) {
      debugPrint('Uncaught zone error: $error');
      debugPrint(stack.toString());
    },
  );
}

class BaviaCafeApp extends StatelessWidget {
  const BaviaCafeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bavia Cafe',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF91513B),
        useMaterial3: true,
      ),
      home: const MainNavigation(),
    );
  }
}

// InitErrorApp removed — Firebase initialization no longer performed
