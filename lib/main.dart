import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import 'screens/crew_screen.dart';
import 'screens/fuel_screen.dart';
import 'screens/move_screen.dart';
import 'screens/quick_start_overlay.dart';
import 'screens/today_screen.dart';
import 'state/crew_notifier.dart';
import 'theme/inchby_theme.dart';
import 'utils/baton_codec.dart';
import 'widgets/inchby_components.dart';
import 'widgets/inchby_logo.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: InchbyColors.background,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const ProviderScope(child: InchbyApp()));
}

class InchbyApp extends ConsumerStatefulWidget {
  const InchbyApp({super.key});

  @override
  ConsumerState<InchbyApp> createState() => _InchbyAppState();
}

class _InchbyAppState extends ConsumerState<InchbyApp> {
  @override
  void initState() {
    super.initState();
    // Auto-inspect ?baton=<payload> on web links for seamless Baton Handoff.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!kIsWeb) return;
      final token = Uri.base.queryParameters['baton'] ??
          Uri.base.queryParameters['data'];
      if (token != null && token.isNotEmpty) {
        final payload = BatonCodec.decode(token);
        if (payload != null) {
          ref.read(crewProvider.notifier).receiveBaton(payload);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final manrope = ThemeData.dark().textTheme;

    return MaterialApp(
      title: 'inchby. — Every rep moves you forward',
      debugShowCheckedModeBanner: false,
      theme: buildInchbyTheme(manrope),
      home: MobileViewportShell(
        child: SplashReveal(
          child: const _InchbyRoot(),
        ),
      ),
    );
  }
}

class _InchbyRoot extends ConsumerWidget {
  const _InchbyRoot();

  static const List<Widget> _tabs = [
    TodayScreen(),
    MoveScreen(),
    CrewScreen(),
    FuelScreen(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(crewProvider);

    if (!state.hasCompletedQuickStart) {
      return const Scaffold(
        backgroundColor: InchbyColors.background,
        body: QuickStartOverlay(),
      );
    }

    return Scaffold(
      backgroundColor: InchbyColors.background,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: InchbyColors.topAmbientGradient,
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            SafeArea(
              bottom: false,
              child: IndexedStack(
                index: state.activeTabIndex,
                children: _tabs,
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: InchbyGlassBottomBar(
                currentIndex: state.activeTabIndex,
                onSelected: (index) =>
                    ref.read(crewProvider.notifier).setTab(index),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
