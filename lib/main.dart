import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'providers/auth_provider.dart';
import 'providers/reminder_provider.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'services/notification_service.dart';
import 'utils/platform_utils.dart' as platform;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Future<void>? _initializationFuture;
  String? _initializationError;
  bool _isReady = false;
  ReminderProvider? _reminderProvider;

  @override
  void initState() {
    super.initState();
    _initializationFuture = _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      if (!platform.isWeb) {
        tz.initializeTimeZones();
        try {
          tz.setLocalLocation(tz.getLocation('Asia/Shanghai'));
        } catch (e) {
          debugPrint('设置时区失败: $e');
        }
        
        try {
          await NotificationService().init();
          _setupNotificationCallback();
        } catch (e) {
          debugPrint('初始化通知服务失败: $e');
        }
      }

      setState(() {
        _isReady = true;
      });
    } catch (e) {
      setState(() {
        _initializationError = e.toString();
        _isReady = true;
      });
      debugPrint('应用初始化失败: $e');
    }
  }

  void _setupNotificationCallback() {
    NotificationService().onNotificationTriggered = (reminderId) {
      debugPrint('通知被触发，ID: $reminderId');
      _updateReminderTriggered(reminderId);
    };
  }

  void _updateReminderTriggered(int reminderId) {
    if (_reminderProvider != null) {
      _reminderProvider!.updateReminderLastTriggered(reminderId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _initializationFuture,
      builder: (context, snapshot) {
        return MultiProvider(
          providers: [
            ChangeNotifierProvider(
              create: (_) => AuthProvider(
                storageService: platform.createStorageService(),
              ),
            ),
            ChangeNotifierProxyProvider<AuthProvider, ReminderProvider>(
              create: (_) => ReminderProvider(
                storageService: platform.createStorageService(),
              ),
              update: (_, authProvider, previous) {
                if (previous != null) {
                  previous.setCurrentUser(authProvider.currentUser);
                  if (authProvider.isAuthenticated) {
                    previous.ensureDefaultCategories();
                    previous.ensureMockData();
                  }
                  _reminderProvider = previous;
                  return previous;
                }
                final newProvider = ReminderProvider(
                  storageService: platform.createStorageService(),
                );
                newProvider.setCurrentUser(authProvider.currentUser);
                if (authProvider.isAuthenticated) {
                  newProvider.ensureDefaultCategories();
                  newProvider.ensureMockData();
                }
                _reminderProvider = newProvider;
                return newProvider;
              },
            ),
          ],
          child: MaterialApp(
            title: '周期提醒助手',
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
              useMaterial3: true,
            ),
            home: _buildHome(snapshot),
            debugShowCheckedModeBanner: false,
          ),
        );
      },
    );
  }

  Widget _buildHome(AsyncSnapshot<void> snapshot) {
    if (_initializationError != null) {
      return _ErrorScreen(
        error: _initializationError!,
        onRetry: () {
          setState(() {
            _initializationError = null;
            _isReady = false;
            _initializationFuture = _initializeApp();
          });
        },
      );
    }

    if (!_isReady) {
      return const _LoadingScreen();
    }

    return Consumer2<AuthProvider, ReminderProvider>(
      builder: (context, authProvider, reminderProvider, child) {
        if (!authProvider.isInitialized) {
          if (authProvider.error != null) {
            return _ErrorScreen(
              error: authProvider.error!,
              onRetry: () {},
            );
          }
          return const _LoadingScreen();
        }

        if (!authProvider.isAuthenticated) {
          return LoginScreen();
        }

        if (!reminderProvider.isInitialized) {
          if (reminderProvider.initializationError != null) {
            return _ErrorScreen(
              error: reminderProvider.initializationError!,
              onRetry: () {
                reminderProvider.retryInitialization();
              },
            );
          }
          return _LoadingScreen();
        }
        
        WidgetsBinding.instance.addPostFrameCallback((_) {
          reminderProvider.checkAndUpdateTriggeredReminders();
        });
        
        return HomeScreen();
      },
    );
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(color: Colors.teal),
            const SizedBox(height: 24),
            Text(
              '正在加载...',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorScreen extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;

  const _ErrorScreen({
    required this.error,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.red[400],
              ),
              const SizedBox(height: 24),
              Text(
                '初始化失败',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red[200]!),
                ),
                child: Text(
                  error,
                  style: TextStyle(
                    color: Colors.red[700],
                    fontFamily: 'monospace',
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('重试'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
