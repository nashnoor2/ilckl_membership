import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/constants/app_constants.dart';
import 'core/constants/supabase_constants.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/auth_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: SupabaseConstants.url,
    publishableKey: SupabaseConstants.anonKey,
  );

  final a11yController = AccessibilityController();
  await a11yController.load();

  runApp(MyApp(a11yController: a11yController));
}

class MyApp extends StatefulWidget {
  final AccessibilityController? a11yController;

  const MyApp({super.key, this.a11yController});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AccessibilityController _a11yController;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.a11yController == null;
    _a11yController = widget.a11yController ?? AccessibilityController();
  }

  @override
  void dispose() {
    if (_ownsController) {
      _a11yController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AccessibilityScope(
      controller: _a11yController,
      child: ListenableBuilder(
        listenable: _a11yController,
        builder: (context, _) {
          return MaterialApp(
            title: '${AppConstants.orgShortName} Membership Portal',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(highContrast: _a11yController.highContrast),
            builder: (context, child) {
              final mq = MediaQuery.of(context);
              final systemScale = mq.textScaler.scale(1.0);
              final effectiveScale =
                  (systemScale * _a11yController.textScale).clamp(0.85, 2.0);
              return MediaQuery(
                data: mq.copyWith(
                  textScaler: TextScaler.linear(effectiveScale),
                ),
                child: child ?? const SizedBox.shrink(),
              );
            },
            home: const AuthGate(),
          );
        },
      ),
    );
  }
}
