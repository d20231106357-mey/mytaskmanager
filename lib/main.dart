import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'firebase_options.dart';
import 'screens/add_task_page.dart';
import 'screens/edit_task_page.dart';
import 'screens/login_page.dart';
import 'screens/register_page.dart';
import 'screens/task_list_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyTaskManagerApp());
}

class MyTaskManagerApp extends StatelessWidget {
  const MyTaskManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Task Manager',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routes: {
        LoginPage.routeName: (_) => const LoginPage(),
        RegisterPage.routeName: (_) => const RegisterPage(),
        TaskListPage.routeName: (_) => const TaskListPage(),
        AddTaskPage.routeName: (_) => const AddTaskPage(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == EditTaskPage.routeName) {
          final args = settings.arguments;
          if (args is EditTaskPageArguments) {
            return MaterialPageRoute(
              builder: (_) => EditTaskPage(task: args.task),
            );
          }
        }
        return MaterialPageRoute(builder: (_) => const LoginPage());
      },
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        WidgetsBinding.instance.addPostFrameCallback((_) {
          final route = snapshot.hasData
              ? TaskListPage.routeName
              : LoginPage.routeName;
          Navigator.of(context).pushReplacementNamed(route);
        });

        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      },
    );
  }
}
