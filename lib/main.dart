import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart' show User;
import 'package:provider/provider.dart';

import 'screens/seniors/seniors_list_screen.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'screens/auth/login_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(
    ChangeNotifierProvider(
      create: (_) => AuthProvider(),
      child: const PillPaalalaApp(),
    ),
  );
}

class PillPaalalaApp extends StatelessWidget {
  const PillPaalalaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PillPaalala',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0F766E)),
        useMaterial3: true,
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthProvider>();

    return StreamBuilder<User?>(
      stream: auth.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LoadingScreen();
        }

        if (snapshot.hasError) {
          return const Scaffold(
            body: Center(child: Text('Authentication error.')),
          );
        }

        final user = snapshot.data;

        if (user == null) {
          return const LoginScreen();
        }

        return UserHomeLoader(key: ValueKey(user.uid), uid: user.uid);
      },
    );
  }
}

class UserHomeLoader extends StatefulWidget {
  final String uid;

  const UserHomeLoader({super.key, required this.uid});

  @override
  State<UserHomeLoader> createState() => _UserHomeLoaderState();
}

class _UserHomeLoaderState extends State<UserHomeLoader> {
  late Future<dynamic> _profileFuture;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  void _loadProfile() {
    _profileFuture = context.read<AuthProvider>().getUserProfile(widget.uid);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _profileFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const LoadingScreen();
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Unable to load your profile.'),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () {
                        setState(_loadProfile);
                      },
                      child: const Text('Retry'),
                    ),
                    TextButton(
                      onPressed: () => context.read<AuthProvider>().logout(),
                      child: const Text('Log Out'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final profile = snapshot.data!;

        return Scaffold(
          appBar: AppBar(
            title: const Text('PillPaalala'),
            actions: [
              IconButton(
                tooltip: 'Log Out',
                icon: const Icon(Icons.logout),
                onPressed: () => context.read<AuthProvider>().logout(),
              ),
            ],
          ),
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.check_circle,
                  size: 75,
                  color: Color(0xFF0F766E),
                ),
                const SizedBox(height: 20),
                Text(
                  'Welcome, ${profile.displayName}!',
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  profile.accountType == 'senior'
                      ? 'Senior Home'
                      : 'Caregiver / Family Dashboard',
                ),
                const SizedBox(height: 20),
                const Text('Authentication successful!'),

                const SizedBox(height: 24),

                if (profile.accountType == 'standard')
                  FilledButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SeniorsListScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.people_outline),
                    label: const Text('My Seniors'),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class LoadingScreen extends StatelessWidget {
  const LoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
