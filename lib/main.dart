import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'cubit/set_log_cubit.dart';
import 'cubit/workout_cubit.dart';
import 'ui/screens/splash_screen.dart';
import 'ui/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }

  runApp(const HeavierApp());
}

class HeavierApp extends StatelessWidget {
  const HeavierApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<WorkoutCubit>(
          create: (_) => WorkoutCubit()..loadWorkouts(),
        ),
        BlocProvider<SetLogCubit>(
          create: (_) => SetLogCubit()..loadDashboardMetrics(),
        ),
      ],
      child: MaterialApp(
        title: 'HEAVIER',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const SplashScreen(),
      ),
    );
  }
}
