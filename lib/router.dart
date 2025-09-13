import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mi_lpaap_hibrida/settings_screen.dart';
import 'login_screen.dart';
import 'home_screen.dart';
import 'option_screens.dart';
import 'formulario_evaluacion_screen.dart';
import 'profile_screen.dart';


final GoRouter router = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(
      path: '/login',
      pageBuilder: (context, state) => MaterialPage<void>(
        key: state.pageKey,
        child: GoogleStyleLoginScreen(),
      ),
    ),
    GoRoute(
      path: '/home',
      pageBuilder: (context, state) => MaterialPage<void>(
        key: state.pageKey,
        child: const HomeScreen(),
      ),
    ),

    GoRoute(
      path: '/option1',
      pageBuilder: (context, state) => MaterialPage<void>(
        key: state.pageKey,
        child: const Option1Screen(),
      ),
    ),

    GoRoute(
        path: '/formulario-evaluacion',
        builder: (context, state){
          final sistema = state.extra as String;
          return FormularioEvaluacionScreen(sistemaSeleccionado: sistema);
          },
    ),

    GoRoute(
      path: '/profile',  // Cambia '/option2' por '/profile'
      pageBuilder: (context, state) => MaterialPage<void>(
        key: state.pageKey,
        child: const ProfileScreen(),  // Usa ProfileScreen en lugar de Option2Screen
      ),
    ),
    GoRoute(
      path: '/settings',
      pageBuilder: (context, state) => MaterialPage<void>(
        key: state.pageKey,
        child: const SettingsScreen(),
      ),
    ),
  ],
);