import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'config/app_theme.dart';
import 'cubits/auth_cubit.dart';
import 'cubits/auth_state.dart';
import 'cubits/connectivity_cubit.dart';
import 'cubits/lamaran_cubit.dart';
import 'cubits/lamaran_state.dart';
import 'cubits/lowongan_cubit.dart';
import 'cubits/lowongan_state.dart';
import 'cubits/theme_cubit.dart';
import 'pages/login_page.dart';
import 'pages/main_page.dart';
import 'pages/splash_page.dart';
import 'services/api_service.dart';
import 'services/local_db.dart';
import 'utils/helpers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final db = LocalDb.instance;
  final savedTheme = await ThemeCubit.loadSavedTheme(db);
  final api = ApiService(db: db);

  runApp(JobFinderApp(api: api, db: db, initialTheme: savedTheme));
}

class JobFinderApp extends StatefulWidget {
  final ApiService api;
  final LocalDb db;
  final ThemeMode initialTheme;

  const JobFinderApp({
    super.key,
    required this.api,
    required this.db,
    required this.initialTheme,
  });

  @override
  State<JobFinderApp> createState() => _JobFinderAppState();
}

class _JobFinderAppState extends State<JobFinderApp> {
  late final ThemeCubit _themeCubit;
  late final ConnectivityCubit _connectivityCubit;
  late final AuthCubit _authCubit;
  late final LowonganCubit _lowonganCubit;
  late final LamaranCubit _lamaranCubit;

  @override
  void initState() {
    super.initState();
    _themeCubit = ThemeCubit(widget.db, widget.initialTheme);
    _connectivityCubit = ConnectivityCubit()..startMonitoring();
    _authCubit = AuthCubit(widget.api)..checkLogin();
    _lowonganCubit = LowonganCubit(widget.api, widget.db);
    _lamaranCubit = LamaranCubit(widget.api, widget.db);

    widget.api.onUnauthorized = () {
      _lamaranCubit.clearLocal();
      _authCubit.forceLogout();
    };
  }

  @override
  void dispose() {
    _themeCubit.close();
    _connectivityCubit.close();
    _authCubit.close();
    _lowonganCubit.close();
    _lamaranCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _themeCubit),
        BlocProvider.value(value: _connectivityCubit),
        BlocProvider.value(value: _authCubit),
        BlocProvider.value(value: _lowonganCubit),
        BlocProvider.value(value: _lamaranCubit),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<AuthCubit, AuthState>(
            listenWhen: (previous, current) =>
                current.message != null ||
                (previous.isLoggedIn && !current.isLoggedIn),
            listener: (context, state) {
              if (!state.isLoggedIn && !state.isChecking) {
                _lamaranCubit.clearLocal();
              }
              if (state.message != null) {
                showMessage(state.message!, isError: state.isError);
              }
            },
          ),
          BlocListener<LowonganCubit, LowonganState>(
            listenWhen: (previous, current) => current.message != null,
            listener: (context, state) {
              showMessage(state.message!, isError: state.isError);
            },
          ),
          BlocListener<LamaranCubit, LamaranState>(
            listenWhen: (previous, current) => current.message != null,
            listener: (context, state) {
              showMessage(state.message!, isError: state.isError);
            },
          ),
          BlocListener<ConnectivityCubit, bool>(
            listenWhen: (previous, current) => previous != current,
            listener: (context, isOnline) async {
              if (isOnline) {
                await _authCubit.checkLogin();
                await _lowonganCubit.syncLowongan(notify: true);
                if (_authCubit.state.isLoggedIn) {
                  await _lamaranCubit.syncLamaran();
                }
              } else {
                showMessage(
                  'Mode Offline – menampilkan data tersimpan',
                  isError: true,
                );
              }
            },
          ),
        ],
        child: BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, themeMode) {
            return MaterialApp(
              title: 'JobFinder – Portal Lowongan Kerja Kabupaten Bandung',
              debugShowCheckedModeBanner: false,
              scaffoldMessengerKey: messengerKey,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: themeMode,
              home: BlocBuilder<AuthCubit, AuthState>(
                builder: (context, authState) {
                  if (authState.isChecking) {
                    return const SplashPage();
                  }
                  if (authState.isLoggedIn) {
                    return const MainPage();
                  }
                  return const LoginPage();
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
