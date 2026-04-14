import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app/routes.dart';
import 'controllers/settings_controller.dart';
import 'controllers/snake_game_controller.dart';
import 'views/screens/game_screen.dart';
import 'views/screens/home_screen.dart';
import 'views/screens/settings_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BtSettingGameApp());
}

class BtSettingGameApp extends StatelessWidget {
  const BtSettingGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF0F766E); // teal chủ đạo (đổi toàn bộ màu mặc định)
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => SettingsController()..load(),
        ),
        ChangeNotifierProxyProvider<SettingsController, SnakeGameController>(
          create: (context) => SnakeGameController(
            settings: context.read<SettingsController>(),
          ),
          update: (context, settings, previous) =>
              previous ?? SnakeGameController(settings: settings),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'BT Setting Game',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: seed,
            brightness: Brightness.light,
          ),
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFFF6F7FB),
          appBarTheme: const AppBarTheme(
            centerTitle: true,
            elevation: 0,
            backgroundColor: Color(0xFFF6F7FB),
            foregroundColor: Color(0xFF0B1220),
          ),
          cardTheme: CardThemeData(
            elevation: 0,
            color: Colors.white,
            margin: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: Color(0xFFE6E8F0)),
            ),
          ),
          switchTheme: SwitchThemeData(
            trackColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return const Color(0xFF0F766E).withValues(alpha: 0.50);
              }
              return const Color(0xFF96A0B5).withValues(alpha: 0.35);
            }),
            thumbColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) return const Color(0xFF0F766E);
              return const Color(0xFF96A0B5);
            }),
          ),
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF0F766E),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              textStyle: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          outlinedButtonTheme: OutlinedButtonThemeData(
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF0F766E),
              side: const BorderSide(color: Color(0xFF0F766E), width: 1.2),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              textStyle: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          sliderTheme: SliderThemeData(
            activeTrackColor: const Color(0xFF0F766E),
            inactiveTrackColor: const Color(0xFF0F766E).withValues(alpha: 0.18),
            thumbColor: const Color(0xFF0F766E),
            overlayColor: const Color(0xFF0F766E).withValues(alpha: 0.12),
            trackHeight: 4,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
          ),
          checkboxTheme: CheckboxThemeData(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            fillColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) return const Color(0xFF0F766E);
              return Colors.transparent;
            }),
            side: const BorderSide(color: Color(0xFF96A0B5), width: 1.2),
          ),
        ),
        initialRoute: AppRoutes.home,
        routes: {
          AppRoutes.home: (_) => const HomeScreen(),
          AppRoutes.settings: (_) => const SettingsScreen(),
          AppRoutes.game: (_) => const GameScreen(),
        },
      ),
    );
  }
}
