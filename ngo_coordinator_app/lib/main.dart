import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';

import 'models/user_model.dart';
import 'services/app_state.dart';
import 'services/auth_service.dart';
import 'theme/app_theme.dart';
import 'core/app_routes.dart';
import 'services/sync_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp();
  } catch (_) {
    // Firebase will stay unavailable until platform config files are added.
  }

  await AuthService().init();
  await SyncService().init();
  await AppState().bootstrapBackend();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  runApp(const SmartResourceAllocationApp());
}

class SmartResourceAllocationApp extends StatefulWidget {
  const SmartResourceAllocationApp({super.key});

  @override
  State<SmartResourceAllocationApp> createState() =>
      _SmartResourceAllocationAppState();
}

class _SmartResourceAllocationAppState extends State<SmartResourceAllocationApp>
    with AppStateConsumer<SmartResourceAllocationApp> {
  @override
  Widget build(BuildContext context) {
    String initialRoute = AppRoutes.login;

    if (!AppState().hasSeenOnboarding) {
      initialRoute = AppRoutes.onboarding;
    } else if (AuthService().isLoggedIn) {
      initialRoute = AuthService().currentUser!.role == UserRole.admin
          ? AppRoutes.adminDashboard
          : AppRoutes.homeDashboard;
    }

    return MaterialApp(
      title: 'NGO Coordinator',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: AppState().darkModeEnabled ? ThemeMode.dark : ThemeMode.light,
      initialRoute: initialRoute,
      routes: AppRoutes.getRoutes(),
      builder: (context, child) {
        return ListenableBuilder(
          listenable: SyncService(),
          builder: (context, _) {
            final isOffline = SyncService().isOfflineMode;
            return Directionality(
              textDirection: TextDirection.ltr,
              child: Stack(
                children: [
                  if (child != null) Positioned.fill(child: child),
                  if (isOffline)
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: SafeArea(
                        bottom: false,
                        child: Material(
                          color: Colors.transparent,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            color: AppTheme.urgencyCritical,
                            padding: const EdgeInsets.symmetric(
                              vertical: 6,
                              horizontal: 16,
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.wifi_off,
                                  color: Colors.white,
                                  size: 14,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'You are offline. Changes will sync later.',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
