import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sizer/sizer.dart';
import 'config/app_router.dart';
import 'core/database/hive_service.dart';
import 'core/theme/app_theme.dart';
// Initialize link provider so event bus listener is active from startup
import 'features/links/provider/link_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait on mobile
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize Hive local database
  await HiveService.initHive();

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Boot the link provider so its event bus subscription is active
    ref.watch(linkProvider);

    return Sizer(
      builder: (context, orientation, screenType) {
        return MaterialApp.router(
          debugShowCheckedModeBanner: false,
          title: 'TrackMate',
          theme: AppTheme.dark,
          routerConfig: appRouter,
        );
      },
    );
  }
}
