import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/di/injection.dart';
import 'features/visits/presentation/today_visits_screen.dart';
import 'features/visits/presentation/visits_bloc.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  configureDependencies();
  runApp(const FieldAgentApp());
}

class FieldAgentApp extends StatelessWidget {
  const FieldAgentApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Field notes',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF23734B)),
          scaffoldBackgroundColor: const Color(0xFFF7F8F5),
          appBarTheme: const AppBarTheme(backgroundColor: Color(0xFFF7F8F5)),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        home: BlocProvider<VisitsBloc>(
          create: (_) => getIt<VisitsBloc>(),
          child: const TodayVisitsScreen(),
        ),
      );
}
