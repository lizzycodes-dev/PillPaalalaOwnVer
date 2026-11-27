import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart' show User;
import 'package:provider/provider.dart';

import 'firebase_options.dart';

import 'models/app_user.dart';

import 'providers/auth_provider.dart';
import 'providers/membership_provider.dart';

import 'screens/auth/login_screen.dart';

import 'screens/home/caregiver_home_screen.dart';
import 'screens/home/family_home_screen.dart';
import 'screens/home/senior_home_screen.dart';
import 'screens/home/standard_home_screen.dart';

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

class PillPaalalaApp extends StatefulWidget {
  const PillPaalalaApp({super.key});

  @override
  State<PillPaalalaApp> createState() => _PillPaalalaAppState();
}

class _PillPaalalaAppState extends State<PillPaalalaApp> {
  late final Stream<User?> _authStream;

  @override
  void initState() {
    super.initState();

    _authStream = context.read<AuthProvider>().authStateChanges;
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _authStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const AppShell(
            key: ValueKey('auth-error'),
            home: Scaffold(body: Center(child: Text('Authentication error.'))),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const AppShell(
            key: ValueKey('loading'),
            home: LoadingScreen(),
          );
        }

        final user = snapshot.data;

        // Unauthenticated session.
        if (user == null) {
          return const AppShell(
            key: ValueKey('signed-out'),
            home: LoginScreen(),
          );
        }

        // Authenticated session.
        // Each user receives a separate provider
        // and navigation stack.
        return ChangeNotifierProvider(
          key: ValueKey('session-${user.uid}'),
          create: (_) => MembershipProvider()..startListening(),
          child: AppShell(
            key: ValueKey('app-${user.uid}'),
            home: UserHomeLoader(key: ValueKey(user.uid), uid: user.uid),
          ),
        );
      },
    );
  }
}

// Shared application configuration.
class AppShell extends StatelessWidget {
  final Widget home;

  const AppShell({super.key, required this.home});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PillPaalala',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0F766E)),
        useMaterial3: true,
      ),
      home: home,
    );
  }
}

// Loads the authenticated user's Firestore profile.
class UserHomeLoader extends StatefulWidget {
  final String uid;

  const UserHomeLoader({super.key, required this.uid});

  @override
  State<UserHomeLoader> createState() => _UserHomeLoaderState();
}

class _UserHomeLoaderState extends State<UserHomeLoader> {
  late Future<AppUser?> _profileFuture;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  void _loadProfile() {
    _profileFuture = _fetchProfile();
  }

  Future<AppUser?> _fetchProfile() async {
    final auth = context.read<AuthProvider>();

    // Registration may create the Firebase Auth
    // account before its Firestore profile exists.
    for (int attempt = 0; attempt < 5; attempt++) {
      if (!mounted) {
        return null;
      }

      final profile = await auth.getUserProfile(widget.uid);

      if (profile != null) {
        return profile;
      }

      if (attempt < 4) {
        await Future<void>.delayed(const Duration(milliseconds: 500));
      }
    }

    return null;
  }

  Future<void> _logout() async {
    try {
      await context.read<AuthProvider>().logout();
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to log out. Please try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AppUser?>(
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
                    const Icon(Icons.error_outline, size: 48),

                    const SizedBox(height: 16),

                    const Text(
                      'Unable to load your profile.',
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 16),

                    FilledButton(
                      onPressed: () {
                        setState(_loadProfile);
                      },
                      child: const Text('Retry'),
                    ),

                    TextButton(
                      onPressed: _logout,
                      child: const Text('Log Out'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return RoleBasedHome(profile: snapshot.data!);
      },
    );
  }
}

// Selects the correct home screen.
class RoleBasedHome extends StatelessWidget {
  final AppUser profile;

  const RoleBasedHome({super.key, required this.profile});

  Future<void> _logout(BuildContext context) async {
    final authProvider = context.read<AuthProvider>();

    try {
      await authProvider.logout();

      // The authentication stream automatically
      // disposes the previous user session.
    } catch (_) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to log out. Please try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    switch (profile.accountType) {
      case AppUser.caregiverType:
        return CaregiverHomeScreen(
          displayName: profile.displayName,
          onLogout: () => _logout(context),
        );

      case AppUser.familyType:
        return FamilyHomeScreen(
          displayName: profile.displayName,
          onLogout: () => _logout(context),
        );

      case AppUser.seniorType:
        return SeniorHomeScreen(
          displayName: profile.displayName,
          onLogout: () => _logout(context),
        );

      // Temporary compatibility for existing accounts.
      case AppUser.legacyStandardType:
        return StandardHomeScreen(
          displayName: profile.displayName,
          onLogout: () => _logout(context),
        );

      default:
        return Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.warning_amber_rounded, size: 48),

                  const SizedBox(height: 16),

                  const Text(
                    'Invalid account type.',
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 16),

                  FilledButton(
                    onPressed: () => _logout(context),
                    child: const Text('Log Out'),
                  ),
                ],
              ),
            ),
          ),
        );
    }
  }
}

// Shared loading screen.
class LoadingScreen extends StatelessWidget {
  const LoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
