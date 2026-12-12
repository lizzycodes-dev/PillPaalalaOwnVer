import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart' show User;
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/cupertino.dart';

import 'l10n/app_localizations.dart';
import 'guest_language.dart';
import 'firebase_options.dart';

import 'models/app_user.dart';

import 'providers/auth_provider.dart' as app_auth;
import 'providers/membership_provider.dart';
import 'providers/sync_provider.dart';

import 'screens/auth/login_screen.dart';
import 'screens/navigation/main_navigation_screen.dart';

import 'screens/home/caregiver_home_screen.dart';
import 'screens/home/family_home_screen.dart';
import 'screens/home/senior_home_screen.dart';
import 'screens/home/standard_home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadGuestLanguage();

  try {
    debugPrint('[FIREBASE] Initializing Firebase...');

    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    if (Firebase.app().options.projectId != 'pillpaalala') {
      throw StateError('Incorrect Firebase project configuration.');
    }

    debugPrint('[FIREBASE] PRODUCTION MODE ACTIVE');
    debugPrint('[FIREBASE] Project: ${Firebase.app().options.projectId}');

    runApp(
      ChangeNotifierProvider(
        create: (_) => app_auth.AuthProvider(),
        child: const PillPaalalaApp(),
      ),
    );
  } catch (error, stackTrace) {
    debugPrint('[FIREBASE] Initialization failed: $error');
    debugPrintStack(stackTrace: stackTrace);

    runApp(
      MaterialApp(
        locale: guestLanguage.value,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          CebuanoMaterialDelegate(),
          CebuanoCupertinoDelegate(),
          ...AppLocalizations.localizationsDelegates,
        ],
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Builder(
                builder: (context) => Text(
                  AppLocalizations.of(context).authUi33,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ======================================================
// APPLICATION AND AUTHENTICATION SESSION
// ======================================================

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

    _authStream = context.read<app_auth.AuthProvider>().authStateChanges;
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _authStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return AppShell(
            key: const ValueKey('auth-error'),
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: Text(AppLocalizations.of(context).authUi27),
                ),
              ),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const AppShell(
            key: ValueKey('loading'),
            home: LoadingScreen(),
          );
        }

        final user = snapshot.data;

        if (user == null) {
          return const AppShell(
            key: ValueKey('signed-out'),
            home: LoginScreen(),
          );
        }

        return MultiProvider(
          key: ValueKey('session-${user.uid}'),
          providers: [
            ChangeNotifierProvider(
              create: (_) => MembershipProvider()..startListening(),
            ),
            ChangeNotifierProvider(
              create: (_) => SyncProvider()..startListening(user.uid),
            ),
          ],
          child: AppShell(
            key: ValueKey('app-${user.uid}'),
            uid: user.uid,
            home: UserHomeLoader(key: ValueKey(user.uid), uid: user.uid),
          ),
        );
      },
    );
  }
}

// ======================================================
// SHARED APPLICATION CONFIGURATION
// ======================================================

class AppShell extends StatefulWidget {
  final Widget home;
  final String? uid;

  const AppShell({super.key, required this.home, this.uid});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  Stream<DocumentSnapshot<Map<String, dynamic>>>? _settingsStream;

  @override
  void initState() {
    super.initState();
    _initializeSettingsStream();
  }

  @override
  void didUpdateWidget(covariant AppShell oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.uid != widget.uid) {
      _initializeSettingsStream();
    }
  }

  void _initializeSettingsStream() {
    final uid = widget.uid;

    _settingsStream = uid == null
        ? null
        : FirebaseFirestore.instance.collection('users').doc(uid).snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: guestLanguage,
      builder: (context, guestLocale, _) =>
          StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: _settingsStream,
            builder: (context, snapshot) {
              final data = snapshot.data?.data();

              final guest = guestLanguage.value.languageCode;
              final savedLanguage = widget.uid == null
                  ? guest
                  : data?['language'];

              final language = ['en', 'fil', 'ceb'].contains(savedLanguage)
                  ? savedLanguage as String
                  : 'en';

              final savedScale = data?['textScale'];

              final scale = savedScale is num
                  ? savedScale.toDouble().clamp(1.0, 1.5).toDouble()
                  : 1.0;

              return MaterialApp(
                title: 'PillPaalala',
                debugShowCheckedModeBanner: false,

                locale: Locale(language),

                localizationsDelegates: const [
                  CebuanoMaterialDelegate(),
                  CebuanoCupertinoDelegate(),
                  ...AppLocalizations.localizationsDelegates,
                ],

                supportedLocales: AppLocalizations.supportedLocales,

                theme: ThemeData(
                  colorScheme: ColorScheme.fromSeed(
                    seedColor: const Color(0xFF0F766E),
                  ),
                  useMaterial3: true,
                ),

                builder: (context, child) {
                  final mediaQuery = MediaQuery.of(context);

                  final systemScale = mediaQuery.textScaler.scale(16.0) / 16.0;

                  return MediaQuery(
                    data: mediaQuery.copyWith(
                      textScaler: TextScaler.linear(systemScale * scale),
                    ),
                    child: child ?? const SizedBox.shrink(),
                  );
                },

                home: widget.home,
              );
            },
          ),
    );
  }
}

// ======================================================
// USER PROFILE LOADER
// ======================================================

class UserHomeLoader extends StatefulWidget {
  final String uid;

  const UserHomeLoader({super.key, required this.uid});

  @override
  State<UserHomeLoader> createState() => _UserHomeLoaderState();
}

class _UserHomeLoaderState extends State<UserHomeLoader> {
  late Future<AppUser?> _profileFuture;

  late final Stream<DocumentSnapshot<Map<String, dynamic>>> _profileStream;

  @override
  void initState() {
    super.initState();

    _profileStream = FirebaseFirestore.instance
        .collection('users')
        .doc(widget.uid)
        .snapshots();

    _loadProfile();
  }

  void _loadProfile() {
    _profileFuture = _fetchProfile();
  }

  Future<AppUser?> _fetchProfile() async {
    final auth = context.read<app_auth.AuthProvider>();

    for (int attempt = 0; attempt < 5; attempt++) {
      if (!mounted) return null;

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
      await context.read<app_auth.AuthProvider>().logout();
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).authUi28)),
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

                    Text(
                      AppLocalizations.of(context).authUi29,
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 16),

                    FilledButton(
                      onPressed: () {
                        setState(_loadProfile);
                      },
                      child: Text(AppLocalizations.of(context).authUi30),
                    ),

                    TextButton(
                      onPressed: _logout,
                      child: Text(AppLocalizations.of(context).authUi31),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final profile = snapshot.data!;

        return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: _profileStream,
          builder: (context, profileSnapshot) {
            final data = profileSnapshot.data?.data();

            final savedName = data?['displayName'];

            final displayName =
                savedName is String && savedName.trim().isNotEmpty
                ? savedName
                : profile.displayName;

            return MainNavigationScreen(
              home: RoleBasedHome(profile: profile, displayName: displayName),
            );
          },
        );
      },
    );
  }
}

// ======================================================
// ROLE-BASED HOME SCREEN
// ======================================================

class RoleBasedHome extends StatelessWidget {
  final AppUser profile;
  final String displayName;

  const RoleBasedHome({
    super.key,
    required this.profile,
    required this.displayName,
  });

  Future<void> _logout(BuildContext context) async {
    final authProvider = context.read<app_auth.AuthProvider>();

    try {
      await authProvider.logout();
    } catch (_) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).authUi28)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    switch (profile.accountType) {
      case 'caregiver':
        return CaregiverHomeScreen(
          displayName: displayName,
          onLogout: () => _logout(context),
        );

      case 'family':
        return FamilyHomeScreen(
          displayName: displayName,
          onLogout: () => _logout(context),
        );

      case 'senior':
        return SeniorHomeScreen(
          displayName: displayName,
          onLogout: () => _logout(context),
        );

      case 'standard':
        return StandardHomeScreen(
          displayName: displayName,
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
                  const Icon(Icons.error_outline, size: 48),

                  const SizedBox(height: 16),

                  Text(
                    AppLocalizations.of(context).authUi32,
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 16),

                  FilledButton(
                    onPressed: () => _logout(context),
                    child: Text(AppLocalizations.of(context).authUi31),
                  ),
                ],
              ),
            ),
          ),
        );
    }
  }
}

// ======================================================
// SHARED LOADING SCREEN
// ======================================================

class LoadingScreen extends StatelessWidget {
  const LoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}

class CebuanoMaterialDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const CebuanoMaterialDelegate();

  @override
  bool isSupported(Locale locale) {
    return locale.languageCode == 'ceb';
  }

  @override
  Future<MaterialLocalizations> load(Locale locale) {
    return GlobalMaterialLocalizations.delegate.load(const Locale('en'));
  }

  @override
  bool shouldReload(
    covariant LocalizationsDelegate<MaterialLocalizations> old,
  ) {
    return false;
  }
}

class CebuanoCupertinoDelegate
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const CebuanoCupertinoDelegate();

  @override
  bool isSupported(Locale locale) {
    return locale.languageCode == 'ceb';
  }

  @override
  Future<CupertinoLocalizations> load(Locale locale) {
    return GlobalCupertinoLocalizations.delegate.load(const Locale('en'));
  }

  @override
  bool shouldReload(
    covariant LocalizationsDelegate<CupertinoLocalizations> old,
  ) {
    return false;
  }
}
