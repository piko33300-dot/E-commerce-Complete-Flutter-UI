import 'package:flutter/material.dart';
import 'package:shop/route/route_constants.dart';
import 'package:shop/route/router.dart' as router;
import 'package:shop/theme/app_theme.dart';
import 'package:shop/services/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shop/services/store_config_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseService.initialize();
  if (SupabaseService.isConfigured) {
    await StoreConfigService.load();
  }
  runApp(const MyApp());
}

// Thanks for using our template. You are using the free version of the template.
// 🔗 Full template: https://theflutterway.gumroad.com/l/fluttershop

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    final hasSupabaseSession =
        SupabaseService.isConfigured &&
        Supabase.instance.client.auth.currentSession != null;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: StoreConfigService.current.name,
      theme: AppTheme.lightTheme(context),
      // Dark theme is inclided in the Full template
      themeMode: ThemeMode.light,
      onGenerateRoute: router.generateRoute,
      initialRoute: hasSupabaseSession
          ? entryPointScreenRoute
          : StoreConfigService.current.onboardingEnabled
              ? onbordingScreenRoute
              : logInScreenRoute,
    );
  }
}
