import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'env.dart';
import 'services/auth_service.dart';
import 'services/task_event_service.dart';
import 'services/chat_service.dart';
import 'services/contact_request_service.dart';
import 'shared/theme/app_theme.dart';
import 'screens/home/home_screen.dart';
import 'screens/login/login_screen.dart';
import 'screens/register/register_screen.dart';
import 'screens/forgot_password/forgot_password_screen.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'screens/tasks/tasks_screen.dart';
import 'screens/calendar/calendar_screen.dart';
import 'screens/chat/chat_screen.dart';
import 'screens/contact/contact_screen.dart';
import 'screens/contact_validation/contact_validation_screen.dart';
import 'shared/widgets/auth_guard.dart';

const FirebaseOptions firebaseOptions = FirebaseOptions(
  apiKey: Env.firebaseApiKey,
  authDomain: Env.firebaseAuthDomain,
  projectId: Env.firebaseProjectId,
  storageBucket: Env.firebaseStorageBucket,
  messagingSenderId: Env.firebaseMessagingSenderId,
  appId: Env.firebaseAppId,
);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('fr_FR');
  await Firebase.initializeApp(options: firebaseOptions);
  runApp(const LearnAtHomeApp());
}

class LearnAtHomeApp extends StatelessWidget {
  const LearnAtHomeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthService()),
        Provider(create: (_) => TaskService()),
        Provider(create: (_) => EventService()),
        Provider(create: (_) => ChatService()),
        Provider(create: (_) => ContactRequestService()),
      ],
      child: MaterialApp(
        title: 'LearnAtHome',
        theme: AppTheme.theme,
        debugShowCheckedModeBanner: false,
        initialRoute: '/',
        onGenerateRoute: _generateRoute,
      ),
    );
  }

  Route<dynamic> _generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/':
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      case '/connexion':
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case '/inscription':
        return MaterialPageRoute(builder: (_) => const RegisterScreen());
      case '/mot-de-passe-oublie':
        return MaterialPageRoute(builder: (_) => const ForgotPasswordScreen());
      case '/dashboard':
        return MaterialPageRoute(builder: (_) => const AuthGuard(child: DashboardScreen()));
      case '/taches':
        return MaterialPageRoute(builder: (_) => const AuthGuard(child: TasksScreen()));
      case '/calendrier':
        return MaterialPageRoute(builder: (_) => const AuthGuard(child: CalendarScreen()));
      case '/messagerie':
        return MaterialPageRoute(builder: (_) => const AuthGuard(child: ChatScreen()));
      case '/contact':
        return MaterialPageRoute(builder: (_) => const ContactScreen());
      case '/valider-contact':
        final args = settings.arguments as Map<String, dynamic>?;
        final token = args?['token'] as String? ??
            (kIsWeb ? Uri.base.queryParameters['token'] ?? '' : '');
        return MaterialPageRoute(
          builder: (_) => ContactValidationScreen(token: token),
        );
      default:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
    }
  }
}

