import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/storage/local_storage.dart';
import 'features/auth/repositories/auth_repository.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/auth/bloc/auth_event.dart';
import 'features/simulation/repositories/simulation_repository.dart';
import 'features/simulation/bloc/simulation_bloc.dart';
import 'features/provider/repositories/provider_repository.dart';
import 'features/provider/bloc/provider_bloc.dart';
import 'features/admin/repositories/admin_repository.dart';
import 'features/admin/bloc/admin_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Storage initialization
  await LocalStorage.init();

  runApp(const MobileLabApp());
}

class MobileLabApp extends StatelessWidget {
  const MobileLabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>(
          create: (context) => AuthRepository(),
        ),
        RepositoryProvider<SimulationRepository>(
          create: (context) => SimulationRepository(),
        ),
        RepositoryProvider<ProviderRepository>(
          create: (context) => ProviderRepository(),
        ),
        RepositoryProvider<AdminRepository>(
          create: (context) => AdminRepository(),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>(
            create: (context) => AuthBloc(
              authRepository: context.read<AuthRepository>(),
            )..add(AppStarted()),
          ),
          BlocProvider<SimulationBloc>(
            create: (context) => SimulationBloc(
              repository: context.read<SimulationRepository>(),
            ),
          ),
          BlocProvider<ProviderBloc>(
            create: (context) => ProviderBloc(
              repository: context.read<ProviderRepository>(),
            ),
          ),
          BlocProvider<AdminBloc>(
            create: (context) => AdminBloc(
              repository: context.read<AdminRepository>(),
            ),
          ),
        ],
        child: MaterialApp.router(
          title: 'DePIN Mobile Lab',
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.system,
          routerConfig: appRouter,
          debugShowCheckedModeBanner: false,
        ),
      ),
    );
  }
}

