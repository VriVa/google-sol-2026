import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'models/user_model.dart';
import 'services/app_state.dart';
import 'services/auth_service.dart';
import 'theme/app_theme.dart';
import 'core/app_routes.dart';
import 'services/sync_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize local services (no Firebase)
  try {
    await AuthService().init();
  } catch (e) {
    print('[ERROR] AuthService init failed: $e');
  }

  try {
    await SyncService().init();
  } catch (e) {
    print('[ERROR] SyncService init failed: $e');
  }

  try {
    await AppState().bootstrapBackend();
  } catch (e) {
    print('[ERROR] AppState bootstrap failed: $e');
  }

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
    // Always start at login during build — after Firebase init completes,
    // the app will navigate based on auth state via listener logic
    String initialRoute = AppRoutes.login;

    print('[DEBUG] initialRoute=$initialRoute (always login during build)');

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
