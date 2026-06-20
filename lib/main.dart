import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:calender_io/blocs/calendar/calendar_bloc.dart';
import 'package:calender_io/blocs/theme/theme_bloc.dart';
import 'package:calender_io/blocs/profile/profile_bloc.dart';
import 'package:calender_io/repositories/event_repository.dart';
import 'package:calender_io/screens/home/home_screen.dart';
import 'package:calender_io/screens/onboarding/onboarding_screen.dart';
import 'package:calender_io/utils/app_theme.dart';
import 'package:calender_io/utils/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService().initialize();
  await _showTodaySummary();
  runApp(const CalenderApp());
}

Future<void> _showTodaySummary() async {
  try {
    final repo = EventRepository();
    final all = await repo.getEvents();
    final today = DateTime.now();
    final todayEvents = repo.getEventsForDay(all, today)
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
    await NotificationService().showDailySummary(todayEvents);
  } catch (_) {}
}

class CalenderApp extends StatelessWidget {
  const CalenderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ThemeBloc()..add(LoadTheme())),
        BlocProvider(
            create: (_) =>
                CalendarBloc(EventRepository())..add(LoadCalendar())),
        BlocProvider(create: (_) => ProfileBloc()..add(LoadProfile())),
      ],
      child: BlocBuilder<ThemeBloc, ThemeState>(
        builder: (ctx, themeState) {
          return MaterialApp(
            title: 'Calender.io',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeState.mode,
            debugShowCheckedModeBanner: false,
            initialRoute: '/onboarding',
            routes: {
              '/onboarding': (_) => const OnboardingScreen(),
              '/home': (_) => MultiBlocProvider(
                    providers: [
                      BlocProvider.value(
                          value: ctx.read<CalendarBloc>()),
                      BlocProvider.value(
                          value: ctx.read<ProfileBloc>()),
                    ],
                    child: const HomeScreen(),
                  ),
            },
          );
        },
      ),
    );
  }
}
