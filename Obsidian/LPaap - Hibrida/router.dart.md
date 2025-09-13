Gestion de navegación

import 'package:flutter/material.dart';  
import 'package:go_router/go_router.dart';  
import 'package:mi_lpaap_hibrida/home_screen.dart'; // Quitado el hide HomeScreen  
import 'package:mi_lpaap_hibrida/login_screen.dart';  
import 'package:mi_lpaap_hibrida/option_screens.dart';  
  
final router = GoRouter(  
  initialLocation: '/login',  
  routes: [  
    GoRoute(  
      path: '/login',  
      pageBuilder: (context, state) => MaterialPage(  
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
      path: '/option2',  
      pageBuilder: (context, state) => MaterialPage<void>(  
        key: state.pageKey,  
        child: const Option2Screen(),  
      ),  
    ),  
    GoRoute(  
      path: '/option3',  
      pageBuilder: (context, state) => MaterialPage<void>(  
        key: state.pageKey,  
        child: const Option3Screen(),  
      ),  
    ),  
  ],  
  errorPageBuilder: (context, state) => MaterialPage<void>(  
    key: state.pageKey,  
    child: Scaffold(  
      appBar: AppBar(title: const Text('Error')),  
      body: Center(  
        child: Text('Ruta no encontrada: ${state.uri.toString()}'),  
      ),  
    ),  
  ),  
);